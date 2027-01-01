-- eDak: the pages Schools, Staff, Blocks and offices, and Interventions (setup_* functions), the email of a person
-- changed with everything that is theirs, addresses over several lines read as one recipient, Edit website, and a copy of
-- the database every night.
--
-- An Administrator has every block. A DEO has the schools, the staff and the two offices of their own block; that is checked
-- here for each change, whatever the page sends. A DEO never sets a role, never makes somebody publish for an office, and
-- does not touch DIET, another DEO, or anybody who has a role.

set local lock_timeout = '10s';

/* ---------------- who may, and what they see ---------------- */

create function public._setup_me(out email text, out admin boolean, out block text)
language plpgsql stable security definer set search_path to 'public' as $$
#variable_conflict use_variable
begin
  email := public.current_user_email();
  admin := coalesce(public.is_admin(), false);
  block := '';
  if auth.uid() is not null and admin then return; end if;
  select public.canonical_block(s.block) into block from public.staff s
  where lower(trim(s.email)) = email and public.is_valid_email(s.email) and s.role = '' and s.group_name = 'DEOs' limit 1;
  if auth.uid() is null or coalesce(block, '') = '' then raise exception 'Only an Administrator, or the DEO of a block, can do this.'; end if;
end;
$$;

create function public._office_block(p_office text) returns text language sql stable set search_path to 'public' as $$
  select coalesce(case when p_office like 'SCHOOL:%' then (select s.block from public.school_list s where s.udise = public._office_udise(p_office))
    when p_office ~ '^(BPO|BEEO|DEO):' then split_part(p_office, ':', 2) end, '');
$$;
create function public._office_group(p_office text) returns text language sql stable set search_path to 'public' as $$
  select public._group_of(p_office, (select s.school_type from public.school_list s where s.udise = public._office_udise(p_office)));
$$;
create function public._setup_mail(p_email text) returns text language sql immutable set search_path to 'public' as $$
  select case when public.is_valid_email(p_email) then lower(trim(p_email)) else '' end;
$$;

-- The people as the pages show them: of these ids (null: all), of this block ('' : all). Who has neither a post nor a role has left.
create function public._setup_people(p_ids uuid[], p_block text) returns jsonb language sql stable set search_path to 'public' as $$
  with posts as (
    select x.person_id, jsonb_agg(jsonb_build_object('office', x.office, 'designation', coalesce(x.designation, ''), 'head', x.is_head, 'publish', x.may_publish,
        'from', coalesce(to_char(x.from_date, 'YYYY-MM-DD'), '')) order by x.is_main desc, x.created_at) as list,
      bool_or(case when s.udise is not null then s.block when x.office ~ '^(BPO|BEEO|DEO):' then split_part(x.office, ':', 2) end = p_block) as here
    from public.postings x left join public.school_list s on s.udise = public._office_udise(x.office)
    where x.to_date is null and (p_ids is null or x.person_id = any(p_ids)) group by x.person_id
  ), ivs as (
    select c.person_id, jsonb_agg(jsonb_build_array(i.name, c.office) order by lower(i.name)) as list
    from public.coordinators c join public.intervention_list i on i.id = c.intervention_id
    where p_ids is null or c.person_id = any(p_ids) group by c.person_id
  )
  select coalesce(jsonb_agg(jsonb_build_object('id', p.id, 'name', p.name, 'mobile', p.mobile, 'email', public._setup_mail(p.email), 'role', p.role, 'drive', '',
    'signs', p.in_staff_list and public._setup_mail(p.email) <> '', 'posts', coalesce(t.list, '[]'), 'interventions', coalesce(v.list, '[]')) order by p.added_at, p.id), '[]')
  from public.people p left join posts t on t.person_id = p.id left join ivs v on v.person_id = p.id
  where (p_ids is null or p.id = any(p_ids)) and case when p_block = '' then p.role <> '' or t.list is not null else coalesce(t.here, false) end;
$$;

create function public._setup_schools(p_udises text[], p_block text) returns jsonb language sql stable set search_path to 'public' as $$
  select coalesce(jsonb_agg(jsonb_build_object('udise', s.udise, 'name', s.name, 'type', coalesce(s.school_type, ''), 'block', coalesce(s.block, ''), 'cluster', coalesce(s.cluster_udise, ''),
    'pmshri', s.pm_shri, 'cbse', s.cbse, 'kgbv', s.kgbv, 'kgbvName', coalesce(s.kgbv_name, ''), 'email', coalesce(s.email, '')) order by lower(s.name), s.udise), '[]')
  from public.school_list s
  where s.status = 'Open' and coalesce(s.school_type, '') <> '' and (p_udises is null or s.udise = any(p_udises)) and (p_block = '' or s.block = p_block);
$$;

create function public.setup_get_data() returns jsonb language plpgsql stable security definer set search_path to 'public' as $$
declare me record;
begin
  select * into me from public._setup_me();
  return jsonb_build_object('admin', me.admin, 'block', me.block, 'roles', jsonb_build_array('Uploader', 'Publisher', 'Administrator'),
    'blocks', (select coalesce(jsonb_agg(jsonb_build_object('name', b.name, 'hq', coalesce(b.headquarters_udise, '')) order by b.name), '[]') from public.blocks b where me.admin or b.name = me.block),
    'schools', public._setup_schools(null, me.block), 'staff', public._setup_people(null, me.block),
    'interventions', (select coalesce(jsonb_agg(i.name order by lower(i.name)), '[]') from public.intervention_list i),
    'heads', jsonb_build_object('GSSS', 'Principal', 'GHS', 'Headmaster', 'GMS', 'Incharge', 'CGPS', 'Centre Head Teacher', 'GPS', 'Head Teacher'));
end;
$$;

-- The answer after a change: these people and schools as they are now. Who is not in it any more has left the list.
create function public._setup_answer(p_block text, p_message text, p_ids uuid[], p_udises text[] default '{}') returns jsonb
language sql stable set search_path to 'public' as $$
  select jsonb_build_object('message', p_message, 'ids', to_jsonb(p_ids), 'udises', to_jsonb(p_udises),
    'staff', public._setup_people(p_ids, p_block), 'schools', public._setup_schools(p_udises, p_block));
$$;

/* ---------------- checks ---------------- */

create function public._main_post(p_person uuid) returns public.postings language sql stable set search_path to 'public' as $$
  select x from public.postings x where x.person_id = p_person and x.to_date is null order by x.is_main desc, x.created_at limit 1;
$$;

-- The person, when the signed-in person may change them.
create function public._setup_person(p_id text, p_admin boolean, p_block text) returns public.people language plpgsql stable set search_path to 'public' as $$
declare v public.people; v_main public.postings;
begin
  select * into v from public.people where id::text = p_id;
  v_main := public._main_post(v.id);
  if v.id is null or (v.role = '' and v_main.id is null) then raise exception 'This person is not in the list any more. Refresh the page and try again.'; end if;
  if not p_admin then
    if v.role <> '' then raise exception '% has a role on the website. Only an Administrator can change this person.', v.name; end if;
    if v_main.office like 'DEO:%' then raise exception 'Only an Administrator can change a DEO.'; end if;
    if public._office_block(v_main.office) <> p_block then raise exception '% works in another block. Only an Administrator can change this person.', v.name; end if;
  end if;
  return v;
end;
$$;

create function public._setup_school(p_udise text, p_admin boolean, p_block text) returns public.school_list language plpgsql stable set search_path to 'public' as $$
declare v public.school_list;
begin
  select * into v from public.school_list where udise = p_udise and status = 'Open';
  if v.udise is null then raise exception 'This school is not in the list any more. Refresh the page and try again.'; end if;
  if not p_admin and v.block is distinct from p_block then raise exception '% is in % block. You enter data for % block.', v.name, v.block, p_block; end if;
  return v;
end;
$$;

-- The name of the office that the page sent, when the signed-in person may put somebody there.
create function public._setup_office(p_office text, p_admin boolean, p_block text) returns text language plpgsql stable set search_path to 'public' as $$
declare v_kind text := split_part(p_office, ':', 1); v_blk text := public._office_block(p_office); v_name text; s public.school_list;
begin
  if p_office = '' then
    if not p_admin then raise exception 'Choose the office.'; end if;
    return '';
  elsif p_office = 'DIET' then
    if not p_admin then raise exception 'Only an Administrator enters the staff of DIET.'; end if;
    return 'DIET Chamba';
  elsif v_kind = 'SCHOOL' then
    select * into s from public.school_list where udise = public._office_udise(p_office) and status = 'Open';
    if s.udise is null then raise exception 'This school is not in the list. Add the school first.'; end if;
    if p_office like 'SCHOOL:9%' and not s.kgbv then raise exception '% has no KGBV hostel. Mark it on the page of the school first.', s.name; end if;
    v_name := case when p_office like 'SCHOOL:9%' then coalesce(nullif(s.kgbv_name, ''), 'KGBV of ' || s.name) else s.name end;
  elsif v_kind in ('BPO', 'BEEO', 'DEO') and exists (select 1 from public.blocks where name = v_blk) then
    if v_kind = 'DEO' and not p_admin then raise exception 'Only an Administrator can add a DEO.'; end if;
    v_name := v_kind || ' office, ' || v_blk;
  else
    raise exception 'Choose the office from the list.';
  end if;
  if not p_admin and v_blk is distinct from p_block then raise exception '% is not in % block. You enter data for % block only.', v_name, p_block, p_block; end if;
  return v_name;
end;
$$;

-- Puts a person at an office as their main post, when the office has room for them. Returns the posting. Another office is a transfer.
create function public._setup_post(p_person uuid, p_office text, p_name text, p_designation text, p_publish boolean, p_by text) returns uuid
language plpgsql set search_path to 'public' as $$
declare v_main public.postings; v_group text := public._office_group(p_office); v_head boolean; v_who text;
begin
  if p_office <> '' and p_designation = '' then raise exception 'Enter the designation.'; end if;
  v_head := p_office <> '' and (p_publish or public.is_head_designation(v_group, p_designation)
    or (v_group = 'KGBV Wardens' and p_designation ~* '^((kgbv|hostel)\s+)*warden'));
  if v_head and p_office <> 'DIET' and p_office not like 'DEO:%' then
    select coalesce(nullif(p.name, ''), p.email) into v_who from public.postings x join public.people p on p.id = x.person_id
    where x.office = p_office and x.is_head and x.to_date is null and x.person_id <> p_person limit 1;
    if v_who is not null then
      raise exception '% is the % of % now. First transfer or remove %, or change that designation.', v_who, case when p_office like 'SCHOOL:9%' then 'Warden' else 'head' end, p_name, v_who;
    end if;
  end if;
  v_main := public._main_post(p_person);
  if v_main.id is not null and v_main.office <> p_office then
    delete from public.coordinators where person_id = p_person and office = v_main.office and office <> 'DIET';
    -- A place that was not known, or a mistake of today, is corrected; everything else is a transfer.
    if v_main.office <> '' and coalesce(v_main.from_date < current_date, true) and v_main.office !~ '^(GSSS|GHS|GMS|CGPS|GPS|KGBV Wardens):' then
      update public.postings set to_date = current_date, is_main = false where id = v_main.id;
      v_main := null;
    end if;
    if exists (select 1 from public.postings where person_id = p_person and to_date is null and office = p_office) then   -- the second charge becomes the post
      delete from public.postings where id = v_main.id;
      select * into v_main from public.postings where person_id = p_person and to_date is null and office = p_office limit 1;
    end if;
  end if;
  if v_main.id is null then insert into public.postings (person_id, office, is_main, added_by) values (p_person, p_office, true, p_by) returning * into v_main; end if;
  update public.postings set office = p_office, is_main = true, designation = p_designation, is_head = v_head, may_publish = p_publish and p_office <> '' where id = v_main.id;
  return v_main.id;
end;
$$;

-- The groups of the sign-in follow: the old ones go, so that nothing stays open by them.
create function public._setup_groups(p_old_email text, p_email text, p_old_group text, p_group text, p_role text) returns void language plpgsql set search_path to 'public' as $$
begin
  delete from public.user_groups ug using public.groups g, public.profiles f
  where g.id = ug.group_id and f.id = ug.user_id and lower(trim(f.email)) in (nullif(p_old_email, ''), nullif(p_email, ''))
    and ((g.name = p_old_group and (p_old_group <> p_group or p_old_email <> p_email)) or (lower(g.name) = 'admins' and (p_role <> 'Administrator' or lower(trim(f.email)) <> p_email)));
  if p_email <> '' then perform public._sync_user_groups_for_email(p_email, p_group, p_role); end if;
end;
$$;

/* ---------------- the email of a person, with what is theirs ---------------- */

create function public._change_person_email(p_actor text, p_from text, p_to text) returns void language plpgsql set search_path to 'public' as $$
declare v_row public.staff%rowtype; v_used text;
begin
  select * into v_row from public.staff where lower(trim(email)) = p_from order by added_at limit 1;
  if v_row.id is null then raise exception 'Account not found: %', p_from; end if;
  select coalesce(nullif(name, ''), 'somebody') into v_used from public.staff where lower(trim(email)) = p_to and id <> v_row.id limit 1;
  if v_used is not null then raise exception '% is already the email of % in the Staff list.', p_to, v_used; end if;
  update public.people set email = p_to where id = v_row.id;
  -- Their uploads, the letters given to them, letters that wait for the signed copy, saved letters and replies.
  update public.documents set uploaded_by_email = p_to where lower(trim(uploaded_by_email)) = p_from;
  update public.documents set coordinator_email = p_to where lower(trim(coordinator_email)) = p_from;
  update public.documents set private_set_by = p_to where lower(trim(private_set_by)) = p_from;
  update public.documents set office_staff_allowed = (select array_agg(case when lower(trim(x)) = p_from then p_to else x end order by n) from unnest(office_staff_allowed) with ordinality u(x, n))
  where exists (select 1 from unnest(office_staff_allowed) x where lower(trim(x)) = p_from);
  update public.letter_actions set assignee_email = p_to where lower(trim(assignee_email)) = p_from;
  update public.letter_actions set assigned_by = p_to where lower(trim(assigned_by)) = p_from;
  update public.letter_actions set history = replace(history::text, '"by": ' || to_jsonb(p_from)::text, '"by": ' || to_jsonb(p_to)::text)::jsonb
  where position('"by": ' || to_jsonb(p_from)::text in history::text) > 0;
  update public.letters_to_sign set writer = p_to where lower(trim(writer)) = p_from;
  update public.saved_letters set writer = p_to where lower(trim(writer)) = p_from;
  update public.letter_forms set writer = p_to where lower(trim(writer)) = p_from;
  perform public._setup_groups(p_from, p_to, v_row.group_name, v_row.group_name, v_row.role);
  perform public._audit(p_actor, 'change_email', p_to, p_from || ' -> ' || p_to);
end;
$$;

create or replace function public.admin_change_person_email(p_from text, p_to text) returns jsonb
language plpgsql security definer set search_path to 'public' as $$
declare v_actor text := public._require_admin(); v_from text := lower(trim(coalesce(p_from, ''))); v_to text := lower(trim(coalesce(p_to, '')));
begin
  if not public.is_valid_email(v_to) then raise exception 'Enter a valid email address.'; end if;
  if v_from = v_to then return jsonb_build_object('email', v_to, 'message', 'Email is unchanged.'); end if;
  perform public._change_person_email(v_actor, v_from, v_to);
  return jsonb_build_object('email', v_to, 'message', 'Email updated to ' || v_to || '. Their letters and documents moved with it.');
end;
$$;

/* ---------------- staff ---------------- */

-- Ends a posting. One that was made today goes, as it was a mistake or a step on the way. (A day begins earlier in India than here.)
create or replace function public._end_posting(p_id uuid) returns void language plpgsql set search_path to 'public' as $$
begin
  delete from public.postings where id = p_id and from_date >= current_date;
  if not found then update public.postings set to_date = current_date, is_main = false where id = p_id; end if;
end;
$$;

-- Adds a person, or changes one. The office counts for a new person only: somebody who is in the list moves with setup_transfer.
create function public.setup_save_staff(p jsonb) returns jsonb language plpgsql security definer set search_path to 'public' as $$
declare
  me record; s public.people; o public.people; v_main public.postings; v_id text := coalesce(p->>'id', '');
  v_name text := left(trim(coalesce(p->>'name', '')), 120); v_mail text := lower(trim(coalesce(p->>'email', ''))); v_mobile text := trim(coalesce(p->>'mobile', ''));
  v_post text := left(trim(coalesce(p->>'designation', '')), 150); v_role text; v_office text; v_place text; v_publish boolean; v_was text; v_group text := ''; v_new boolean;
begin
  select * into me from public._setup_me();
  perform pg_advisory_xact_lock(hashtext('setup'));
  v_role := case when me.admin then trim(coalesce(p->>'role', '')) else '' end;
  if v_name = '' then raise exception 'Enter the name.'; end if;
  if v_mail <> '' and not public.is_valid_email(v_mail) then raise exception 'Enter a valid email address, or leave it empty.'; end if;
  if v_mobile <> '' and public.mobile_key(v_mobile) = '' then raise exception 'The WhatsApp number must have 10 digits.'; end if;
  v_mobile := public.mobile_key(v_mobile);
  if v_mobile = '' and v_mail = '' then raise exception 'Enter the WhatsApp number or the email.'; end if;
  if v_role not in ('', 'Uploader', 'Publisher', 'Administrator') then raise exception 'Choose a role from the list.'; end if;
  if v_role <> '' and v_mail = '' then raise exception 'Somebody with a role needs an email to sign in.'; end if;

  if v_id <> '' then
    s := public._setup_person(v_id, me.admin, me.block);
    v_main := public._main_post(s.id);
    v_office := coalesce(v_main.office, '');
    v_group := public._office_group(v_office);
  else
    v_office := trim(coalesce(p->>'office', ''));
  end if;
  v_new := s.id is null;
  v_place := public._setup_office(v_office, me.admin, me.block);
  v_was := case when s.in_staff_list then public._setup_mail(s.email) else '' end;

  if v_mail <> '' and v_mail <> v_was then
    select * into o from public.people where in_staff_list and lower(trim(email)) = v_mail and id is distinct from s.id limit 1;
    if o.id is not null then raise exception '% is already the email of % in the list. Search for that person instead.', v_mail, coalesce(nullif(o.name, ''), 'somebody'); end if;
  end if;
  if v_new then
    select x.* into o from public.people x
    where public.name_key(v_name) <> '' and public.name_key(x.name) = public.name_key(v_name) and ((v_mobile <> '' and public.mobile_key(x.mobile) = v_mobile) or (v_mail <> '' and public._setup_mail(x.email) = v_mail)
      or exists (select 1 from public.postings h where h.person_id = x.id and h.office = v_office and v_office <> '' and h.is_head and h.to_date is null and not x.in_staff_list))
    order by x.in_staff_list desc, x.added_at limit 1;
    if o.id is not null then
      v_main := public._main_post(o.id);
      -- Somebody who left, a coordinator known by name only, or the head that the list of schools names, goes on with the same record.
      if o.role <> '' or o.in_staff_list or (coalesce(v_main.office, '') not in ('', v_office)) then
        raise exception '% is already in the list. Open that person and transfer them, or change their details.', o.name;
      end if;
      s := o;
    end if;
  end if;

  if v_role <> '' and v_office not in ('', 'DIET') then raise exception 'A role is for the staff of DIET. % works at %.', v_name, v_place; end if;
  if not v_new and s.role <> v_role then
    if v_was = me.email then raise exception 'You cannot change your own role.'; end if;
    if s.role = 'Administrator' and (select count(*) from public.people where in_staff_list and role = 'Administrator') < 2 then raise exception 'You cannot take the role from the last Administrator.'; end if;
  end if;
  v_publish := v_office <> '' and v_role = '' and case when me.admin then coalesce((p->>'publish')::boolean, false) else coalesce(v_main.may_publish, false) end;
  if v_publish and v_mail = '' then raise exception 'Somebody who publishes for an office needs an email to sign in.'; end if;
  if v_was <> '' and v_mail <> v_was then
    if v_mail = '' then raise exception 'Keep an email: % signs in with it. To end the access, remove the person from the list.', v_name; end if;
    if not me.admin and v_publish then raise exception '% publishes for %. Only an Administrator can change this email.', v_name, v_place; end if;
    perform public._change_person_email(me.email, v_was, v_mail);
  end if;

  if s.id is null then insert into public.people (name) values (v_name) returning * into s; end if;
  update public.people set name = v_name, mobile = v_mobile, role = v_role, email = nullif(v_mail, ''),
    added_at = case when v_mail <> '' and not in_staff_list then now() else added_at end,
    in_staff_list = v_mail <> '' and (in_staff_list or v_office <> '' or v_role <> '')
  where id = s.id;
  perform public._setup_post(s.id, v_office, v_place, v_post, v_publish, me.email);
  if v_role <> '' then   -- a role takes the place of a second charge
    perform public._end_posting(x.id) from public.postings x where x.person_id = s.id and x.to_date is null and not x.is_main;
  end if;
  if v_office not in ('', 'DIET') and jsonb_typeof(p->'interventions') = 'array' then
    delete from public.coordinators c using public.intervention_list i where i.id = c.intervention_id and c.person_id = s.id and c.office = v_office and not p->'interventions' ? i.name;
    insert into public.coordinators (intervention_id, office, person_id) select i.id, v_office, s.id from public.intervention_list i where p->'interventions' ? i.name on conflict do nothing;
  end if;
  if v_mail <> '' and v_office like 'SCHOOL:%' then   -- no longer waiting
    delete from public.teachers_to_add t where public.udise_key(t.udise_code) = public._office_udise(v_office) and public.name_key(t.name) <> '' and public.name_key(t.name) = public.name_key(v_name);
  end if;
  perform public._setup_groups(v_mail, v_mail, v_group, public._office_group(v_office), v_role);
  perform public._audit(me.email, case when v_new then 'add_staff_record' else 'change_staff_record' end, coalesce(nullif(v_mail, ''), v_name), concat_ws(' | ', v_name, v_place, v_post, nullif(v_role, '')));
  return public._setup_answer(me.block, v_name || case when v_new then ' was added' || case when v_place <> '' then ' to ' || v_place else '' end || '.' ||
      case when v_mail = '' then ' Without an email they cannot sign in yet.' when v_office <> '' or v_role <> '' then ' They can sign in now with ' || v_mail || '.' else '' end else ': saved.' end, array[s.id]);
end;
$$;

-- Moves a person to another office. The old posting stays in the history.
create function public.setup_transfer(p jsonb) returns jsonb language plpgsql security definer set search_path to 'public' as $$
declare me record; s public.people; v_main public.postings; v_office text := trim(coalesce(p->>'office', '')); v_post text := left(trim(coalesce(p->>'designation', '')), 150); v_place text; v_from date; v_id uuid; v_today date := (now() at time zone 'Asia/Kolkata')::date; v_old text;
begin
  select * into me from public._setup_me();
  perform pg_advisory_xact_lock(hashtext('setup'));
  begin v_from := coalesce(nullif(p->>'from', ''), v_today::text)::date; exception when others then raise exception 'Choose the date of the transfer.'; end;
  if v_from > v_today then raise exception 'The date of the transfer is still to come. The transfer counts from the moment you save it, so do this on that day.'; end if;
  s := public._setup_person(p->>'id', me.admin, me.block);
  v_main := public._main_post(s.id);
  v_place := public._setup_office(v_office, me.admin, me.block);
  if v_office = '' then raise exception 'Choose the new office.'; end if;
  if v_office = coalesce(v_main.office, '') then raise exception '% works at % already.', s.name, v_place; end if;
  if s.role <> '' and v_office <> 'DIET' then raise exception '% has the role %, which is for the staff of DIET. Take the role away first.', s.name, s.role; end if;
  if v_from < v_main.from_date then raise exception 'The date is before % came to the present office.', s.name; end if;
  v_old := public._office_group(coalesce(v_main.office, ''));
  v_id := public._setup_post(s.id, v_office, v_place, v_post, false, me.email);
  if v_id <> v_main.id then update public.postings set to_date = v_from where id = v_main.id; end if;
  update public.postings set from_date = v_from where id = v_id;
  perform public._end_posting(x.id) from public.postings x where x.person_id = s.id and x.to_date is null and x.id <> v_id;

  -- A contact with an email signs in from now on, as everybody of an office does.
  update public.people set in_staff_list = true where id = s.id and not in_staff_list and public._setup_mail(email) <> ''
    and not exists (select 1 from public.people y where y.in_staff_list and lower(trim(y.email)) = lower(trim(s.email)));
  select * into s from public.people where id = s.id;
  perform public._setup_groups(case when s.in_staff_list then public._setup_mail(s.email) else '' end, case when s.in_staff_list then public._setup_mail(s.email) else '' end, v_old, public._office_group(v_office), s.role);
  perform public._audit(me.email, 'transfer_staff', coalesce(nullif(public._setup_mail(s.email), ''), s.name), coalesce(v_main.office, '') || ' -> ' || v_office || ' | ' || v_post || ' | ' || v_from);
  return public._setup_answer(me.block, s.name || ' now works at ' || v_place || '.', array[s.id]);
end;
$$;

-- The head of a school is also the Block Project Officer of their block.
create function public._setup_charge(p_person uuid) returns text language plpgsql set search_path to 'public' as $$
declare s public.people; v_main public.postings := public._main_post(p_person); v_office text; v_who text;
begin
  select * into s from public.people where id = p_person;
  if exists (select 1 from public.postings where person_id = p_person and to_date is null and not is_main and office like 'BPO:%') then return public._office_block(v_main.office); end if;
  if not coalesce(v_main.is_head and v_main.office like 'SCHOOL:%' and v_main.office not like 'SCHOOL:9%', false) then raise exception '% is not the head of a school, so cannot have this second charge.', s.name; end if;
  if not s.in_staff_list or public._setup_mail(s.email) = '' then raise exception 'Add the email of % first. The Block Project Officer signs in to see the letters of the block.', s.name; end if;
  v_office := 'BPO:' || public._office_block(v_main.office);
  select p.name into v_who from public.postings x join public.people p on p.id = x.person_id where x.office = v_office and x.is_head and x.to_date is null limit 1;
  if v_who is not null then raise exception '% is the Block Project Officer of % now. End that first.', v_who, substr(v_office, 5); end if;
  insert into public.postings (person_id, office, designation, is_head) values (p_person, v_office, 'BPO', true);
  return substr(v_office, 5);
end;
$$;

create function public.setup_charge(p_id text, p_on boolean) returns jsonb language plpgsql security definer set search_path to 'public' as $$
declare me record; s public.people; v_blk text;
begin
  select * into me from public._setup_me();
  perform pg_advisory_xact_lock(hashtext('setup'));
  s := public._setup_person(p_id, me.admin, me.block);
  if p_on then v_blk := public._setup_charge(s.id);
  else
    select substr(office, 5) into v_blk from public.postings where person_id = s.id and to_date is null and not is_main and office like 'BPO:%';
    perform public._end_posting(x.id) from public.postings x where x.person_id = s.id and x.to_date is null and not x.is_main and x.office like 'BPO:%';
  end if;
  perform public._audit(me.email, case when p_on then 'block_charge_on' else 'block_charge_off' end, s.name, 'BPO:' || coalesce(v_blk, ''));
  return public._setup_answer(me.block, s.name || case when p_on then ' is now also' else ' is no longer' end || ' the Block Project Officer of ' || coalesce(v_blk, 'the block') || '.', array[s.id]);
end;
$$;

-- A person leaves the list: their access ends, their record stays for the history.
create function public.setup_remove_staff(p_id text) returns jsonb language plpgsql security definer set search_path to 'public' as $$
declare me record; s public.people; v_looks text[]; v_mail text; v_group text;
begin
  select * into me from public._setup_me();
  perform pg_advisory_xact_lock(hashtext('setup'));
  s := public._setup_person(p_id, me.admin, me.block);
  v_mail := case when s.in_staff_list then public._setup_mail(s.email) else '' end;
  v_group := public._office_group(coalesce((public._main_post(s.id)).office, ''));
  if v_mail <> '' and v_mail = me.email then raise exception 'You cannot remove yourself.'; end if;
  if s.role = 'Administrator' and (select count(*) from public.people where in_staff_list and role = 'Administrator') < 2 then raise exception 'You cannot remove the last Administrator.'; end if;
  select array_agg(i.name order by i.name) into v_looks from public.coordinators c join public.intervention_list i on i.id = c.intervention_id where c.person_id = s.id and c.office = 'DIET';
  if v_looks is not null then
    raise exception '% is the DIET coordinator of %. Choose another coordinator in Interventions first.', s.name, array_to_string(v_looks[1:3], ', ') || case when cardinality(v_looks) > 3 then ' and ' || (cardinality(v_looks) - 3) || ' more' else '' end;
  end if;
  delete from public.coordinators where person_id = s.id;
  delete from public.postings where person_id = s.id and to_date is null and office = '';
  perform public._end_posting(x.id) from public.postings x where x.person_id = s.id and x.to_date is null;
  update public.people set in_staff_list = false, role = '', drive_access = null where id = s.id;
  delete from public.people x where x.id = s.id and not exists (select 1 from public.postings y where y.person_id = x.id);
  perform public._setup_groups(v_mail, v_mail, v_group, '', '');
  perform public._audit(me.email, 'remove_staff_record', coalesce(nullif(v_mail, ''), s.name), coalesce(nullif(s.role, ''), v_group));
  return public._setup_answer(me.block, coalesce(nullif(s.name, ''), v_mail) || ' was removed from the list' || case when v_mail <> '' then ' and can no longer sign in' else '' end || '.', array[s.id]);
end;
$$;

/* ---------------- schools ---------------- */

-- Adds a school, or changes the one with the code p.was.
create function public.setup_save_school(p jsonb) returns jsonb language plpgsql security definer set search_path to 'public' as $$
declare
  me record; s public.school_list; c public.school_list; v_was text := coalesce(p->>'was', ''); v_name text := left(trim(coalesce(p->>'name', '')), 200); v_udise text := public.udise_key(p->>'udise');
  v_type text := trim(coalesce(p->>'type', '')); v_block text := public.canonical_block(p->>'block'); v_mail text := lower(trim(coalesce(p->>'email', ''))); v_cluster text; v_under int := 0;
  v_kgbv boolean := coalesce((p->>'kgbv')::boolean, false); v_hostel text; v_ids uuid[] := '{}'; v_old text; r record;
begin
  select * into me from public._setup_me();
  perform pg_advisory_xact_lock(hashtext('setup'));
  if v_name = '' then raise exception 'Enter the name of the school.'; end if;
  if v_udise = '' then raise exception 'The UDISE code must have 11 digits.'; end if;
  if v_type not in ('GSSS', 'GHS', 'GMS', 'CGPS', 'GPS') then raise exception 'Choose the school type.'; end if;
  if v_block is null then raise exception 'Choose the block.'; end if;
  if not me.admin and v_block <> me.block then raise exception 'You enter data for % block only.', me.block; end if;
  if v_mail <> '' and not public.is_valid_email(v_mail) then raise exception 'Enter a valid email for the school, or leave it empty.'; end if;
  v_cluster := case when v_type = 'GSSS' then null else nullif(public.udise_key(p->>'cluster'), '') end;
  if v_was <> '' then s := public._setup_school(v_was, me.admin, me.block); end if;

  select * into c from public.school_list where udise = v_udise;
  if c.udise is not null and c.udise is distinct from s.udise then
    if c.status = 'Open' then raise exception '% has the UDISE code % already.', c.name, v_udise; end if;
    if s.udise is not null then raise exception 'The UDISE code % was the code of %, which is closed.', v_udise, c.name; end if;
  end if;
  if v_cluster is not null then
    select * into c from public.school_list where udise = v_cluster and school_type = 'GSSS' and status = 'Open';
    if c.udise is null then raise exception 'The cluster school must be a GSSS in the list.'; end if;
    if c.block is distinct from v_block then raise exception '% is in % block, not in %. The cluster school is in the same block.', c.name, c.block, v_block; end if;
  end if;
  if s.udise is not null then
    select count(*) into v_under from public.school_list o where o.cluster_udise = s.udise and o.udise <> s.udise and o.status = 'Open';
    if v_under > 0 and (v_type <> 'GSSS' or v_block is distinct from s.block) then raise exception 'Other schools (%) have % as cluster school. Give them another cluster first.', v_under, s.name; end if;
    if v_block is distinct from s.block and exists (select 1 from public.blocks where headquarters_udise = s.udise) then raise exception '% is the headquarters school of % block. Choose another one in Blocks and offices first.', s.name, s.block; end if;
    v_hostel := public.hostel_key(s.udise);
    if not v_kgbv and exists (select 1 from public.postings where to_date is null and office = v_hostel) then raise exception 'The KGBV hostel still has a Warden or staff in the list. Transfer or remove them first.'; end if;
    select coalesce(array_agg(distinct x.person_id), '{}') into v_ids from public.postings x where x.to_date is null and x.office in ('SCHOOL:' || s.udise, v_hostel);
    if v_udise <> s.udise then
      -- Letters and registers are kept under the code, so it can change only before somebody signs in for this school.
      if exists (select 1 from public.people where id = any(v_ids) and in_staff_list) then
        raise exception 'The letters and registers of % are kept under its UDISE code, and somebody signs in for this school already. The code cannot be changed any more.', s.name;
      end if;
      update public.school_list set udise = v_udise where udise = s.udise;
      update public.postings set office = case when office = v_hostel then public.hostel_key(v_udise) else 'SCHOOL:' || v_udise end where office in ('SCHOOL:' || s.udise, v_hostel);
      update public.coordinators set office = case when office = v_hostel then public.hostel_key(v_udise) else 'SCHOOL:' || v_udise end where office in ('SCHOOL:' || s.udise, v_hostel);
    end if;
  end if;
  v_old := coalesce(s.school_type, '');
  insert into public.school_list as t (udise, name, school_type, block, cluster_udise, cluster_name, pm_shri, cbse, kgbv, kgbv_name, email)
  values (v_udise, v_name, v_type, v_block, v_cluster, case when v_cluster is not null then c.name end, coalesce((p->>'pmshri')::boolean, false), coalesce((p->>'cbse')::boolean, false), v_kgbv,
    case when v_kgbv then nullif(left(trim(coalesce(p->>'kgbvName', '')), 120), '') end, nullif(v_mail, ''))
  on conflict (udise) do update set name = excluded.name, school_type = excluded.school_type, block = excluded.block, cluster_udise = excluded.cluster_udise,
    cluster_name = case when excluded.cluster_udise is not distinct from t.cluster_udise and excluded.school_type = t.school_type then t.cluster_name else excluded.cluster_name end,
    pm_shri = excluded.pm_shri, cbse = excluded.cbse, kgbv = excluded.kgbv, kgbv_name = excluded.kgbv_name, email = excluded.email, status = 'Open';
  if v_old <> '' and v_old <> v_type then   -- its staff open what is ticked for the new type
    for r in select public._setup_mail(q.email) as mail from public.people q where q.id = any(v_ids) and q.in_staff_list and q.role = '' and (public._main_post(q.id)).office = 'SCHOOL:' || v_udise loop
      perform public._setup_groups(r.mail, r.mail, v_old, v_type, '');
    end loop;
  end if;
  perform public._audit(me.email, case when s.udise is null then 'add_school' else 'change_school' end, v_udise, concat_ws(' | ', v_name, v_type, v_block));
  return public._setup_answer(me.block, v_name || case when s.udise is null then ' was added.' else ': saved.' end, v_ids, array[v_udise]) || jsonb_build_object('reload', s.udise is not null and s.udise <> v_udise);
end;
$$;

-- A school that closed, or was added by mistake, leaves the lists. Its letters and registers stay.
create function public.setup_remove_school(p_udise text) returns jsonb language plpgsql security definer set search_path to 'public' as $$
declare me record; s public.school_list; n int; v_blk text; v_offices text[];
begin
  select * into me from public._setup_me();
  perform pg_advisory_xact_lock(hashtext('setup'));
  s := public._setup_school(p_udise, me.admin, me.block);
  v_offices := array['SCHOOL:' || s.udise, public.hostel_key(s.udise)];
  select count(*) into n from public.postings where to_date is null and office = any(v_offices);
  if n > 0 then raise exception 'People (%) work at %. Transfer or remove them first.', n, s.name; end if;
  select count(*) into n from public.school_list where cluster_udise = s.udise and udise <> s.udise and status = 'Open';
  if n > 0 then raise exception 'Other schools (%) have % as cluster school. Give them another cluster first.', n, s.name; end if;
  select name into v_blk from public.blocks where headquarters_udise = s.udise;
  if v_blk is not null then raise exception '% is the headquarters school of % block. Choose another one in Blocks and offices first.', s.name, v_blk; end if;
  if exists (select 1 from public.postings where office = any(v_offices)) or exists (select 1 from public.documents where office = any(v_offices))
    or exists (select 1 from public.letter_deliveries where offices && v_offices) then update public.school_list set status = 'Closed' where udise = s.udise;
  else delete from public.school_list where udise = s.udise; end if;
  perform public._audit(me.email, 'remove_school', s.udise, s.name);
  return public._setup_answer(me.block, s.name || ' was removed from the list. Its letters stay.', '{}', array[s.udise]);
end;
$$;

-- The headquarters school of a block. p_bpo: its head is also the Block Project Officer.
create function public.setup_save_block(p_block text, p_udise text, p_bpo boolean) returns jsonb language plpgsql security definer set search_path to 'public' as $$
declare me record; s public.school_list; v_blk text := public.canonical_block(p_block); v_head uuid; v_ids uuid[] := '{}';
begin
  select * into me from public._setup_me();
  perform pg_advisory_xact_lock(hashtext('setup'));
  if v_blk is null then raise exception 'There is no block called "%".', p_block; end if;
  if not me.admin and v_blk <> me.block then raise exception 'You enter data for % block only.', me.block; end if;
  if coalesce(p_udise, '') <> '' then
    s := public._setup_school(p_udise, me.admin, me.block);
    if s.block is distinct from v_blk then raise exception '% is in % block, not in %.', s.name, s.block, v_blk; end if;
  end if;
  if coalesce(p_bpo, false) then
    if s.udise is null then raise exception 'Choose the headquarters school first.'; end if;
    select x.person_id into v_head from public.postings x where x.office = 'SCHOOL:' || s.udise and x.is_head and x.is_main and x.to_date is null limit 1;
    if v_head is null then raise exception '% has no head in the list yet. Add the head first.', s.name; end if;
    perform public._setup_charge(v_head);
    v_ids := array[v_head];
  end if;
  update public.blocks set headquarters_udise = s.udise where name = v_blk;
  perform public._audit(me.email, 'save_block', v_blk, coalesce(s.udise, ''));
  return public._setup_answer(me.block, v_blk || ': saved.', v_ids) || jsonb_build_object('block', jsonb_build_object('name', v_blk, 'hq', coalesce(s.udise, '')));
end;
$$;

/* ---------------- one recipient over several lines ---------------- */

-- One recipient on each line of "To" and "Copy to"; an address that goes over several lines (they end with a comma) is one.
-- The AI ends every line with a comma, also between two recipients: a number, "The ..." or "All ..." begins the next one.
create function public._recipient_lines(p_text text) returns setof text language plpgsql immutable set search_path to 'public' as $$
declare
  v_out text[] := '{}'; v_line text; v_next boolean; v_was text; v_open boolean := false; n int := 0;
begin
  for v_line in select x from regexp_split_to_table(coalesce(p_text, ''), '[\n;]') x loop
    v_next := trim(v_line) ~ '^\d+[.)]\s';
    v_line := trim(regexp_replace(trim(v_line, E' \t\r'), '^\d+[.)]\s+', ''));
    if v_line = '' then continue; end if;
    v_was := coalesce(v_out[n], '');
    if v_next or (v_line ~* '^(the|all|heads of)\s' and v_was !~ '\([^)]*$'
      and v_was !~* '^(the |all )*(principals?|heads?|head\s?(masters?|mistress(es)?|teachers?)|centre head teachers?|incharges?|wardens?),$') then v_open := false; end if;
    if v_open then v_out[n] := v_out[n] || ' ' || v_line; else n := n + 1; v_out[n] := v_line; end if;
    v_open := v_line ~ ',$';
  end loop;
  return query select y from (select regexp_replace(regexp_replace(x, '\s+for\s+(n/a|necessary action)(\s+please)?[\s.,]*$', '', 'i'), '[\s,.]+$', '') as y from unnest(v_out) x) q where y <> '';
end;
$$;

-- Two functions read their lines with it, and a school that comes back with an upload is open again.
do $$
declare r record; v_def text; v_new text;
begin
  for r in select * from (values
    ('letter_upload_signed', $q$regexp_split_to_table(coalesce(v_to->>'to', '') || E'\n' || coalesce(v_to->>'copyTo', ''), '[;\n]+') l$q$,
      $q$(select public._recipient_lines(v_to->>'to') union all select public._recipient_lines(v_to->>'copyTo')) q(l)$q$),
    ('letter_forward_to', $q$regexp_split_to_table(t, '[;\n]+') x$q$, $q$public._recipient_lines(t) x$q$),
    ('_schools_write', 'kgbv = excluded.kgbv, email = excluded.email', $q$kgbv = excluded.kgbv, email = excluded.email, status = 'Open'$q$)) v(f, a, b) loop
    v_def := pg_get_functiondef(('public.' || r.f)::regproc);
    v_new := replace(v_def, r.a, r.b);
    if v_new = v_def then raise exception 'Stopped, nothing was changed: % is not as expected', r.f; end if;
    execute v_new;
  end loop;
  -- Closed schools are in no list.
  v_def := rtrim(trim(pg_get_viewdef('public.schools'::regclass, true)), ';');
  execute 'create or replace view public.schools with (security_invoker = true) as ' || v_def || ' where s.status = ''Open''';
end;
$$;

/* ---------------- Edit website ---------------- */

create table public.site_versions (
  n integer primary key,
  saved_at timestamptz not null default now(),
  saved_by text not null default '',
  site jsonb not null
);
comment on table public.site_versions is 'The public website as it was saved, newest 30. What visitors see is in site_config';
alter table public.site_versions enable row level security;
revoke all on public.site_versions from public, anon, authenticated, service_role;
insert into public.site_versions (n, saved_at, saved_by, site) select version, updated_at, coalesce(updated_by, ''), site from public.site_config where id = 1;

create function public._site_list() returns jsonb language sql stable set search_path to 'public' as $$
  select coalesce(jsonb_agg(jsonb_build_object('n', n, 'at', floor(extract(epoch from saved_at) * 1000), 'by', saved_by) order by n desc), '[]') from public.site_versions;
$$;
create function public.site_get(p_n integer default null) returns jsonb language plpgsql stable security definer set search_path to 'public' as $$
declare v public.site_versions;
begin
  perform public._require_admin();
  if p_n is not null then
    select * into v from public.site_versions where n = p_n;
    if v.n is null then raise exception 'This earlier version is no longer kept.'; end if;
    return jsonb_build_object('n', v.n, 'site', v.site);
  end if;
  select * into v from public.site_versions order by n desc limit 1;
  return jsonb_build_object('n', coalesce(v.n, 0), 'site', v.site, 'versions', public._site_list());
end;
$$;
-- p_base: the version the person started from. The page has cleaned the text; what could run on a visitor's device is refused here too.
create function public.site_save(p_base integer, p_site jsonb) returns jsonb language plpgsql security definer set search_path to 'public' as $$
declare v_me text := public._require_admin(); v_last public.site_versions; v_n integer; v_by text;
begin
  perform pg_advisory_xact_lock(hashtext('site'));
  if jsonb_typeof(p_site->'menus') is distinct from 'array' or coalesce(p_site->'hero'->>'title', '') = '' or length(p_site::text) > 400000 then raise exception 'The website could not be read. Please reload the page and try again.'; end if;
  if p_site::text ~* '<\s*(script|style|iframe|object|embed|svg|math|form|link|meta|base)|<[^>]*\son\w+\s*=|javascript:' then raise exception 'The text holds something that is not allowed on the website.'; end if;
  select * into v_last from public.site_versions order by n desc limit 1;
  if coalesce(v_last.n, 0) <> coalesce(p_base, 0) then
    raise exception 'The website was saved somewhere else (by %) while you were editing, so your changes were not saved. Copy the text you wrote, press "Cancel changes" to open the new version, and make your changes again.', v_last.saved_by;
  end if;
  v_n := coalesce(v_last.n, 0) + 1;
  select coalesce(nullif(trim(name), ''), v_me) into v_by from public.staff where lower(trim(email)) = v_me limit 1;
  insert into public.site_versions (n, saved_by, site) values (v_n, coalesce(v_by, v_me), p_site);
  insert into public.site_config (id, version, site, updated_at, updated_by) values (1, v_n, p_site, now(), v_me)
  on conflict (id) do update set version = excluded.version, site = excluded.site, updated_at = now(), updated_by = excluded.updated_by;
  delete from public.site_versions where n <= v_n - 30;
  perform public._audit(v_me, 'edit_website', 'version ' || v_n, '');
  return jsonb_build_object('n', v_n, 'site', p_site, 'versions', public._site_list(), 'message', 'Saved. The public website now shows your changes.');
end;
$$;
create function public.site_photo_save(p_data text) returns jsonb language plpgsql security definer set search_path to 'public' as $$
declare v_me text := public._require_admin(); v_id text := replace(gen_random_uuid()::text, '-', '');
begin
  if length(coalesce(p_data, '')) > 1600000 then raise exception 'This photo is too large. Please choose a smaller one.'; end if;
  if coalesce(p_data, '') !~ '^/9j/[A-Za-z0-9+/]+=*$' then raise exception 'This photo could not be read. Please choose a JPG or PNG photo.'; end if;
  insert into public.site_photos (id, data_base64, mime_type, uploaded_by) values (v_id, p_data, 'image/jpeg', v_me);
  return jsonb_build_object('id', v_id);
end;
$$;

/* ---------------- a copy of the whole database, every night, kept in Cloudflare ---------------- */

create table public.backup_state (
  id integer primary key default 1 check (id = 1),
  token text not null default replace(gen_random_uuid()::text || gen_random_uuid()::text, '-', ''),
  last_at timestamptz, last_file text, last_bytes bigint
);
alter table public.backup_state enable row level security;
revoke all on public.backup_state from public, anon, authenticated, service_role;
insert into public.backup_state (id) values (1);

-- Every table of the website as JSON, for the Edge Function "backup" only. It is asked for by the nightly job, which knows the token, or by an Administrator.
create function public.backup_data(p_token text, p_email text) returns jsonb language plpgsql stable security definer set search_path to 'public' as $$
declare t text; v_rows jsonb; v_out jsonb := '{}';
begin
  if not (exists (select 1 from public.backup_state where token = p_token)
    or exists (select 1 from public.staff where lower(trim(email)) = lower(trim(p_email)) and public.is_valid_email(email) and role = 'Administrator')) then
    raise exception 'Not allowed.';
  end if;
  for t in select c.relname from pg_class c where c.relnamespace = 'public'::regnamespace and c.relkind = 'r' and c.relname <> 'backup_state' order by 1 loop
    execute format('select coalesce(jsonb_agg(to_jsonb(x)), ''[]'') from public.%I x', t) into v_rows;
    v_out := v_out || jsonb_build_object(t, v_rows);
  end loop;
  return v_out;
end;
$$;
create function public.backup_done(p_file text, p_bytes bigint) returns void language sql security definer set search_path to 'public' as $$
  update public.backup_state set last_at = now(), last_file = p_file, last_bytes = p_bytes where id = 1;
$$;
create function public.backup_last() returns jsonb language plpgsql stable security definer set search_path to 'public' as $$
begin
  perform public._require_admin();
  return (select jsonb_build_object('at', last_at, 'file', last_file, 'bytes', last_bytes) from public.backup_state where id = 1);
end;
$$;

do $$
begin
  create extension if not exists pg_cron;
  create extension if not exists pg_net;
  -- 2:00 in the night in India.
  perform cron.schedule('edak-backup', '30 20 * * *', $job$select net.http_post(url := 'https://fwkukunbbymydgmdwebe.supabase.co/functions/v1/backup', body := '{}'::jsonb,
    headers := jsonb_build_object('Content-Type', 'application/json', 'x-backup-token', (select token from public.backup_state where id = 1)), timeout_milliseconds := 60000)$job$);
exception when others then raise warning 'No nightly backup: %', sqlerrm;
end;
$$;

/* ---------------- only these may be called, and only signed in ---------------- */

do $$
declare f record;
begin
  for f in select p.oid::regprocedure as sig, p.proname from pg_proc p where p.pronamespace = 'public'::regnamespace
    and p.proname in ('_setup_me', '_office_block', '_office_group', '_setup_mail', '_setup_people', '_setup_schools', 'setup_get_data', '_setup_answer', '_main_post', '_setup_person', '_setup_school', '_setup_office',
      '_setup_post', '_setup_groups', '_change_person_email', 'setup_save_staff', 'setup_transfer', '_setup_charge', 'setup_charge', 'setup_remove_staff', 'setup_save_school', 'setup_remove_school', 'setup_save_block',
      '_recipient_lines', 'admin_change_person_email', '_site_list', 'site_get', 'site_save', 'site_photo_save', 'backup_data', 'backup_done', 'backup_last') loop
    execute format('revoke all on function %s from public, anon, authenticated', f.sig);
    if f.proname in ('backup_data', 'backup_done') then execute format('grant execute on function %s to service_role', f.sig);
    elsif f.proname !~ '^_' then execute format('grant execute on function %s to authenticated', f.sig); end if;
  end loop;
end;
$$;
