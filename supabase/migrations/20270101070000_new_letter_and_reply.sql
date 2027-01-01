-- eDak: New letter and Reply, made, printed, signed and recorded as on the DIET Chamba website. Run after 03_both_in_one.sql.

set local lock_timeout = '10s';
set local check_function_bodies = off;

create function pg_temp.patch(p_name text, p_parts text[]) returns void language plpgsql as $p$
declare d text; i int;
begin
  select replace(pg_get_functiondef(p.oid), E'\r\n', E'\n') into strict d from pg_proc p where p.proname = p_name and p.pronamespace = 'public'::regnamespace;
  for i in 1 .. array_length(p_parts, 1) by 2 loop
    if (length(d) - length(replace(d, p_parts[i], ''))) <> length(p_parts[i]) then raise exception 'Stopped: % is not as expected, part %', p_name, i; end if;
    d := replace(d, p_parts[i], p_parts[i + 1]);
  end loop;
  execute d;
end;
$p$;

-- What a saved reply answers: an item, or doc:<document> for a letter that nobody assigned.
alter table public.saved_letters add column item_ref text;


-- 1. Whom a letter can be from.

-- "GSSS Karian" as it is written in a letter.
create function public._full_school_name(p_name text) returns text language plpgsql immutable set search_path to 'public' as $$
declare m text[] := regexp_match(coalesce(p_name, ''), '^\s*(G\.?\s?S\.?\s?S\.?\s?S|G\.?\s?H\.?\s?S|G\.?\s?M\.?\s?S|C\.?\s?G\.?\s?P\.?\s?S|G\.?\s?P\.?\s?S)\y\.?[\s,]*(.*)$', 'i');
begin
  if m is null then return trim(regexp_replace(coalesce(p_name, ''), '^\s*K\.?\s?G\.?\s?B\.?\s?V\y\.?[\s,]*', 'Kasturba Gandhi Balika Vidyalaya ', 'i')); end if;
  return trim('Government ' || case upper(regexp_replace(m[1], '[^A-Za-z]', '', 'g')) when 'GSSS' then 'Senior Secondary' when 'GHS' then 'High' when 'GMS' then 'Middle'
    when 'CGPS' then 'Centre Primary' else 'Primary' end || ' School ' || m[2]);
end;
$$;

-- A block office or school as the sender of a letter.
create function public._letter_office_sender(p_office text, p_email text) returns jsonb language plpgsql stable security definer set search_path to 'public' as $$
declare
  v_kind text := split_part(p_office, ':', 1); v_place text := substr(p_office, length(split_part(p_office, ':', 1)) + 2);
  v_post text; v_name text; v_lines text[]; v_title text; v_said text; s record; h record;
begin
  select p.name, p.email, x.designation into h from public.postings x join public.people p on p.id = x.person_id
  where x.id = public._head_posting(p_office) and p.in_staff_list and public.is_valid_email(p.email);
  if v_kind = 'SCHOOL' then
    select * into s from public.school_list l where l.udise = public._office_udise(p_office);
    v_said := lower(substring(h.designation from '(?i)(principal|warden|(?:cent(?:re|er)\s+)?head\s*-?\s*(?:master|mistress|teacher))'));
    v_post := case when v_said = 'principal' then 'Principal' when v_said = 'warden' then 'Warden' when v_said ~ 'mistress' then 'Headmistress' when v_said ~ 'master' then 'Headmaster'
      when v_said ~ '^cent' then 'Centre Head Teacher' when v_said ~ 'teacher' then 'Head Teacher' when v_place like '9%' then 'Warden'
      when s.school_type = 'GSSS' then 'Principal' when s.school_type = 'GHS' then 'Headmaster' when s.school_type = 'GMS' then 'Incharge' when s.school_type = 'CGPS' then 'Centre Head Teacher' else 'Head Teacher' end;
    v_name := case when v_place like '9%' then coalesce(nullif(trim(s.kgbv_name), ''), 'KGBV, ' || s.name) else coalesce(s.name, public._office_label(p_office)) end;
    v_lines := array[v_name] || case when coalesce(s.block, '') <> '' then array['Education Block ' || s.block] else '{}' end;
  else
    v_post := case v_kind when 'BPO' then 'Block Project Officer' else 'Block Elementary Education Officer' end;
    v_name := v_place;
    v_lines := array['Education Block ' || v_place];
  end if;
  v_title := v_post || case v_kind when 'BPO' then ' (Samagra Shiksha)' else '' end;
  return jsonb_build_object(
    'name', v_post || ', ' || v_name, 'office', p_office, 'prefix', '', 'charge', public._office_label_full(p_office),
    'heading', (select jsonb_agg(case when l = v_name then public._full_school_name(l) else l end || ',' order by n) from unnest(array['Office of the ' || v_title] || v_lines) with ordinality u(l, n))
      || jsonb_build_array('District Chamba, Himachal Pradesh.'),
    'signature', E'Yours faithfully,\n\n\n\n' || v_title || E',\n' || array_to_string(v_lines, E',\n') || E',\nDistrict Chamba,\nHimachal Pradesh.',
    'canChange', coalesce(public.is_office_head_of(p_email, p_office), false),
    'hasImage', exists (select 1 from public.office_letterheads l where l.office = p_office),
    'people', case when h.email is null then '[]'::jsonb else jsonb_build_array(jsonb_build_object('email', h.email, 'name', h.name, 'designation', h.designation)) end);
end;
$$;

-- The block offices and schools this person writes letters for; for everybody else, the two heads in DIET.
create function public._letter_senders(p_email text) returns jsonb language plpgsql stable security definer set search_path to 'public' as $$
declare v_out jsonb;
begin
  select jsonb_agg(public._letter_office_sender(o, p_email) order by n) into v_out
  from unnest(public._user_office_keys(p_email)) with ordinality u(o, n) where o ~ '^(BPO|BEEO|SCHOOL):';
  if v_out is not null then return v_out; end if;
  return (select jsonb_agg(jsonb_build_object('name', x.name, 'prefix', x.prefix, 'signature', x.sign, 'people', coalesce((
      select jsonb_agg(jsonb_build_object('email', s.email, 'name', s.name, 'designation', s.designation) order by s.added_at) from public.staff s
      where public.is_valid_email(s.email) and public.staff_office_key(s.role, s.group_name, s.block, s.udise) = 'DIET'
        and exists (select 1 from regexp_split_to_table(coalesce(s.designation, ''), '[\s-]*\ycum\y[\s-]*|[,&]', 'i') part where public.is_head_designation(x.post, part))), '[]'::jsonb)) order by x.n)
    from (values (1, 'DIET', 'Principal, DIET Chamba', 'EDN-CHM-DIET-', E'Yours faithfully,\n\n\n\nPrincipal\nDistrict Institute of Education and Training,\nChamba at Saru, District Chamba,\nHimachal Pradesh.'),
      (2, 'DPO', 'District Project Officer (SS)', 'EDN-CHM-SS-', E'Yours faithfully,\n\n\n\nDistrict Project Officer (SS)-cum-\nDeputy Director of School Education (Quality),\nDIET Chamba at Saru, District Chamba,\nHimachal Pradesh.')) x(n, post, name, prefix, sign));
end;
$$;

-- "From me": the person's own letter, on plain paper. Null when Staff has no name or office for them.
create function public._letter_own_sender(p_email text) returns jsonb language plpgsql stable security definer set search_path to 'public' as $$
declare s public.staff%rowtype; v_office text := (public._user_office_keys(p_email))[1]; v_name text; v_desig text; v_place text;
begin
  select * into s from public.staff where lower(trim(email)) = lower(trim(p_email)) order by added_at limit 1;
  v_name := trim(regexp_replace(coalesce(s.name, ''), '\s+', ' ', 'g')); v_desig := trim(regexp_replace(coalesce(s.designation, ''), '\s+', ' ', 'g'));
  if v_name = '' or coalesce(v_office, '') = '' then return null; end if;
  v_place := case when v_office = 'DIET' then E'District Institute of Education and Training,\nChamba at Saru, District Chamba,\nHimachal Pradesh.' else public._office_label_full(v_office) end;
  return jsonb_build_object('name', 'From me (' || v_name || case when v_desig <> '' then ', ' || v_desig else '' end || ')', 'officer', v_name, 'designation', v_desig,
    'plain', true, 'prefix', '', 'place', case when v_office = 'DIET' then '' else v_place end,
    'signature', E'Yours faithfully,\n\n\n' || case when v_desig <> '' then E'\n' || v_desig else '' end || E'\n' || v_place);
end;
$$;


-- 2. The lists of the page.

select pg_temp.patch('get_my_letters_summary', array[
  $q$  foreach v_off_key in array v_all_offices loop
    if v_off_key = 'DIET' and (v_is_mgr or coalesce(v_me.group_name, '') = 'DIET') then
      v_ai_senders := v_ai_senders || jsonb_build_array(jsonb_build_object(
        'name', 'Principal, DIET Chamba',
        'office', 'DIET',
        'signature', E'Principal,\nDIET Chamba',
        'prefix', 'EDN-CHM-DIET-',
        'canChange', false
      ));
    elsif v_off_key <> 'DIET' and v_off_key = any(v_head_offices) then
      v_ai_senders := v_ai_senders || jsonb_build_array(jsonb_build_object(
        'name', public._office_label_full(v_off_key),
        'office', v_off_key,
        'charge', public._office_label_full(v_off_key),
        'signature', public._office_label_full(v_off_key),
        'prefix', '',
        'canChange', true
      ));
    end if;
  end loop;

  v_ai_me := jsonb_build_array(jsonb_build_object(
    'name', 'From me (' || coalesce(nullif(trim(v_me.name), ''), v_email) || ')',
    'plain', true,
    'signature', coalesce(nullif(trim(v_me.name), ''), v_email) || case when coalesce(v_me.designation, '') <> '' then E'\n' || v_me.designation else '' end,
    'prefix', ''
  ));
$q$, $q$  v_ai_senders := public._letter_senders(v_email);
  v_ai_me := case when public._letter_own_sender(v_email) is null then '[]'::jsonb else jsonb_build_array(public._letter_own_sender(v_email)) end;
$q$,
  $q$    'canUseAi', false,$q$, $q$    'canUseAi', true,$q$,
  $q$'["Reply to the letter","Directions / instructions to offices or schools","Request for information / data"]'$q$, $q$'["Reply to the sender","Letter to block / school officials","Request for information / data"]'$q$,
  $q$'["Reply","Directions / circular","Reminder","Office order","Request for information","Other"]'$q$, $q$'["Reply to the sender","Letter to block / school officials","Request for information / data","Letter to an office","Other"]'$q$,
  $q$'["Ordinary","Urgent","Most Immediate","Immediate","Time-bound"]'$q$, $q$'["Most Immediate","Immediate","Urgent","Time-bound","Ordinary"]'$q$,
  $q$'itemId', coalesce(sl.item_id::text, '')$q$, $q$'itemId', coalesce(nullif(sl.item_ref, ''), sl.item_id::text, '')$q$,
  $q$    'prefix', coalesce(lts.number_prefix, ''),$q$, $q$    'prefix', case when lts.number_prefix ~ '^(SCHOOL|BPO|BEEO):' then '' else coalesce(lts.number_prefix, '') end,$q$]);

select pg_temp.patch('_despatch_row_json', array[$q$coalesce(v_lts.number_prefix, '')$q$, $q$case when v_lts.number_prefix ~ '^(SCHOOL|BPO|BEEO):' then '' else coalesce(v_lts.number_prefix, '') end$q$]);

select pg_temp.patch('office_letterhead_get', array[$q$jsonb_build_array(public._office_label_full(p_office), 'District Chamba, Himachal Pradesh')$q$, $q$public._letter_office_sender(p_office, v_email)->'heading'$q$]);
select pg_temp.patch('office_letterhead_save', array[$q$jsonb_build_array(public._office_label_full(p_office), 'District Chamba, Himachal Pradesh')$q$, $q$public._letter_office_sender(p_office, v_email)->'heading'$q$]);

-- An attachment of a letter that is not signed yet is as closed as the letter.
select pg_temp.patch('can_view_document', array[$q$  if d.is_unsigned then$q$, $q$  if d.is_unsigned or exists (select 1 from public.documents p where p.id = d.enclosure_of and p.is_unsigned) then$q$,
  $q$where lts.document_id = p_doc_id)$q$, $q$where lts.document_id = coalesce(d.enclosure_of, d.id))$q$]);

-- "To, The Principal, GSSS X, ..." reaches the school, when its name is clear.
select pg_temp.patch('_resolve_delivery_offices', array[$q$    if v_u is not null then
      v_out := array_append(v_out, 'SCHOOL:' || v_u);
    elsif$q$, $q$    if v_u is null then
      select case when count(*) = 1 then min(s.udise) end into v_u from public.school_list s
      where length(trim(s.name)) > 5 and position(', ' || lower(trim(s.name)) || ',' in ', ' || v_low || ',') > 0
        and (v_low !~ 'education block\s' or v_low ~ ('education block\s+' || lower(s.block) || '\y'));
    end if;
    if v_u is not null then
      v_out := array_append(v_out, 'SCHOOL:' || v_u);
    elsif$q$]);

-- A reply "From me", or of a block office or school, gets no line in the register of DIET when it is closed.
select pg_temp.patch('letter_review_action', array[$q$if v_rdoc.id is not null and not exists (select 1 from public.despatch_register where document_id = v_rdoc.id) then$q$,
  $q$if exists (select 1 from public.letters_to_sign where document_id = v_rdoc.id and source in ('plain', 'made')) and not exists (select 1 from public.despatch_register where document_id = v_rdoc.id) then
        null;
      elsif v_rdoc.id is not null and not exists (select 1 from public.despatch_register where document_id = v_rdoc.id) then$q$]);


-- 3. Recording a letter that was printed, without its signed copy.

create function public._json_of(p jsonb) returns jsonb language sql immutable set search_path to 'public' as $$
  select case when jsonb_typeof(p) = 'object' then p when jsonb_typeof(p) = 'string' and p #>> '{}' ~ '^\s*\{' then (p #>> '{}')::jsonb else '{}'::jsonb end;
$$;

-- The same key is the same letter, printed again after a change. p_item: the item that it answers, or null.
-- x: { subject, kind, dated, priority, number, sender, source, upload: the payload has the file of an uploaded letter }.
create function public._letter_put_unsigned(p_payload jsonb, x jsonb, p_item uuid) returns uuid language plpgsql security definer set search_path to 'public' as $$
declare
  v_email text := lower(trim(coalesce(public.current_user_email(), '')));
  v_key text := left(trim(coalesce(p_payload->>'key', '')), 60);
  v_answers jsonb := public._json_of(p_payload->'answers');
  v_upload boolean := coalesce((x->>'upload')::boolean, false);
  v_sender jsonb; v_line text := ''; v_prefix text := ''; v_kind text := 'upload'; v_who text := public._staff_name(v_email);
  v_subject text := coalesce(nullif(left(trim(coalesce(x->>'subject', '')), 400), ''), x->>'kind');
  v_to text := left(trim(coalesce(p_payload->>'addressedTo', '')), 300);
  v_cat text := coalesce((select name from public.categories where name = trim(p_payload->>'category') limit 1), 'Miscellaneous');
  v_prio text := case when x->>'priority' in ('Most Immediate', 'Immediate', 'Urgent', 'Time-bound') then x->>'priority' else 'Ordinary' end;
  v_no text := left(trim(coalesce(x->>'number', '')), 100); v_ref text := '';
  v_day timestamptz := coalesce(public._parse_ist_ts(substring(x->>'dated' from '^\d{4}-\d{2}-\d{2}$')), now());
  v_office text := coalesce(nullif((public._user_office_keys(v_email))[1], ''), 'DIET');
  v_text text; v_lts public.letters_to_sign%rowtype; v_doc uuid; v_serial text; e record;
begin
  if not coalesce(public.can_upload_document(), false) then raise exception 'Your account cannot write letters.'; end if;
  if v_key = '' or v_answers = '{}' then raise exception 'The letter could not be recorded. Reload the page.'; end if;
  if length(v_answers::text) > 100000 or length(x::text) > 200000 then raise exception 'This letter is too long to be kept for editing.'; end if;
  if not v_upload then
    v_sender := public._letter_own_sender(v_email);
    if v_sender->>'name' is not distinct from x->>'sender' then v_kind := 'plain';
    else
      select s into v_sender from jsonb_array_elements(public._letter_senders(v_email)) s where s->>'name' = x->>'sender';
      if v_sender is null then raise exception 'This letterhead is not of your office. Reload the page and choose who the letter is from.'; end if;
      v_kind := 'made'; v_prefix := v_sender->>'prefix';
      v_line := coalesce(v_sender->>'office', v_prefix);   -- an office that numbers its letters itself, or the prefix of DIET or the DPO
      if v_sender ? 'office' then v_office := v_sender->>'office'; end if;
      if v_no <> '' then v_ref := case when upper(v_no) like upper(v_prefix) || '%' then v_no else v_prefix || v_no end; end if;
    end if;
  end if;
  select string_agg('#' || coalesce(d.serial_no, '') || ' ' || coalesce(d.title, ''), '; ' order by l.n) into v_text
  from jsonb_array_elements_text(case when jsonb_typeof(p_payload->'linkedIds') = 'array' then p_payload->'linkedIds' else '[]' end) with ordinality l(id, n)
  join public.documents d on d.id::text = l.id where public.can_view_document(d.id) and not d.is_unsigned;
  v_text := (x->>'kind') || ', written by ' || v_who || coalesce('. Attached: ' || v_text, '');

  perform pg_advisory_xact_lock(hashtext('edak_letter_' || v_email || v_key));
  select l.* into v_lts from public.letters_to_sign l where l.draft_key = v_key and lower(trim(coalesce(l.writer, ''))) = v_email order by l.recorded_at desc limit 1;
  if v_lts.signed_at is not null then raise exception 'The signed copy of this letter is already here, so it cannot be changed. Reload the page.'; end if;
  v_doc := v_lts.document_id;
  if v_doc is null then
    if v_upload and coalesce(p_payload->>'r2Key', '') = '' then raise exception 'Choose the letter''s file.'; end if;
    v_serial := public._next_doc_serial();
    -- Nobody but its writer, their Office Head and DIET's role holders sees it before the signed copy is here (can_view_document).
    insert into public.documents (serial_no, title, category, reference_number, issue_date, description, file_name, mime_type, r2_key, size_bytes, visibility, status,
      uploaded_by, uploaded_by_email, addressed_to, sender, audience, office, is_unsigned, needs_review)
    values (v_serial, v_subject, v_cat, v_ref, v_day, v_text, coalesce(nullif(p_payload->>'fileName', ''), 'letter.pdf'), coalesce(nullif(p_payload->>'mimeType', ''), 'application/pdf'),
      nullif(p_payload->>'r2Key', ''), nullif(p_payload->>'sizeBytes', '')::bigint, 'Private', 'Published',
      auth.uid(), v_email, v_to, v_who, case when v_office = 'DIET' then 'DIET' else 'Own office' end, v_office, true, false)
    returning id into v_doc;
    insert into public.letters_to_sign (document_id, writer, draft_key, number_prefix, typed_number, answers, source, item_id)
    values (v_doc, v_email, v_key, v_line, v_no, v_answers, v_kind, p_item);
  else
    update public.documents set title = v_subject, category = v_cat, reference_number = v_ref, issue_date = v_day, description = v_text, addressed_to = v_to,
      file_name = case when coalesce(p_payload->>'r2Key', '') <> '' then p_payload->>'fileName' else file_name end, mime_type = case when coalesce(p_payload->>'r2Key', '') <> '' then p_payload->>'mimeType' else mime_type end,
      size_bytes = case when coalesce(p_payload->>'r2Key', '') <> '' then nullif(p_payload->>'sizeBytes', '')::bigint else size_bytes end, r2_key = coalesce(nullif(p_payload->>'r2Key', ''), r2_key)
    where id = v_doc;
    update public.letters_to_sign set number_prefix = v_line, typed_number = v_no, answers = v_answers, source = v_kind, item_id = coalesce(p_item, item_id) where id = v_lts.id;
    for e in select d.id, d.title, (select k->>'title' from jsonb_array_elements(case when jsonb_typeof(p_payload->'enclosures') = 'array' then p_payload->'enclosures' else '[]' end) k where k->>'id' = d.id::text) as now
      from public.documents d where d.enclosure_of = v_doc and lower(trim(d.uploaded_by_email)) = v_email loop
      if e.now is null then delete from public.documents where id = e.id;   -- taken away since
      elsif e.now <> '' and e.now is distinct from e.title then update public.documents set title = left(e.now, 300) where id = e.id; end if;
    end loop;
  end if;
  if v_kind <> 'upload' then
    insert into public.letter_sources (document_id, source_json) values (v_doc, public._json_of(x->'source')) on conflict (document_id) do update set source_json = excluded.source_json, saved_at = now();
  end if;

  -- Its line in the despatch register, still without a number.
  if v_line = '' then
    delete from public.despatch_register where document_id = v_doc and issued_at is null;
  else
    update public.despatch_register set office = case when v_line ~ ':' then v_line else 'DIET' end, subject = left(v_subject, 300), addressed_to = v_to, reference_no = v_ref, priority = v_prio, issue_by = public._issue_due_at(v_prio, allotted_at)
    where document_id = v_doc;
    if not found then
      insert into public.despatch_register (office, year, document_id, serial_no, subject, addressed_to, reference_no, priority, item_id, issue_by)
      select case when v_line ~ ':' then v_line else 'DIET' end, extract(year from now() at time zone 'Asia/Kolkata')::int, d.id, d.serial_no, left(v_subject, 300), v_to, v_ref, v_prio, p_item, public._issue_due_at(v_prio)
      from public.documents d where d.id = v_doc;
    end if;
  end if;
  delete from public.saved_letters where draft_key = v_key and lower(trim(coalesce(writer, ''))) = v_email;
  perform public._audit(v_email, case when v_lts.id is null then 'letter_to_sign' else 'letter_to_sign_changed' end, v_doc::text, v_subject);
  return v_doc;
end;
$$;

-- What the page sends of a letter that was made here: { source: text of { p: the words, fit, heading } }.
create function public._letter_made(p_payload jsonb) returns jsonb language plpgsql stable set search_path to 'public' as $$
declare v_src jsonb := public._json_of(p_payload->'source'); p jsonb := v_src->'p';
begin
  if jsonb_typeof(p) is distinct from 'object' or trim(coalesce(p->>'body', '')) = '' then raise exception 'The letter could not be recorded: make its PDF again.'; end if;
  return jsonb_build_object('subject', p->>'subject', 'kind', coalesce(nullif(p->>'kind', ''), 'Letter'), 'dated', p->>'dated', 'priority', p->>'priority', 'number', p->>'referenceNumber', 'sender', p->>'sender', 'source', v_src);
end;
$$;

create function public.letter_record_new(p_payload jsonb) returns jsonb language plpgsql security definer set search_path to 'public' as $$
begin
  return jsonb_build_object('docId', public._letter_put_unsigned(p_payload, public._letter_made(p_payload), null),
    'message', 'Recorded. When the letter is signed, open To do and press “Upload signed letter”.');
end;
$$;

create function public.letter_record_reply(p_payload jsonb) returns jsonb language plpgsql security definer set search_path to 'public' as $$
declare
  v_email text := lower(trim(coalesce(public.current_user_email(), ''))); v_who text := public._staff_name(v_email);
  v_ref text := trim(coalesce(p_payload->>'itemId', '')); v_key text := left(trim(coalesce(p_payload->>'key', '')), 60);
  v_note text := left(trim(coalesce(p_payload->>'note', '')), 2000); v_delay text := left(trim(coalesce(p_payload->>'delayReason', '')), 500);
  v_mgr boolean := coalesce(public.is_admin() or public.is_role_manager(), false) or coalesce(public.user_staff_role(v_email), '') = 'Publisher';
  v_heads text[] := public._user_head_offices(v_email); v_school boolean;
  v_la public.letter_actions%rowtype; v_doc public.documents%rowtype; v_reply public.documents%rowtype; v_waits public.letters_to_sign%rowtype;
  v_id uuid; v_first boolean; v_freed text := ''; r record;
begin
  if v_note = '' then raise exception 'Write briefly what action was taken.'; end if;
  if v_ref like 'doc:%' then
    select * into v_doc from public.documents where id::text = split_part(substr(v_ref, 5), '@', 1);
    if v_doc.id is null or v_doc.is_unsigned or not coalesce(public.can_view_document(v_doc.id), false) then raise exception 'Original document not found.'; end if;
    if not v_mgr and coalesce(array_length(v_heads, 1), 0) = 0 then raise exception 'Only the head of an office, a Publisher or an Administrator can reply to a letter that is not assigned to them.'; end if;
    -- Printed again, or a letter that is with this person already: no second item.
    select a.* into v_la from public.letter_actions a where a.document_id = v_doc.id and lower(trim(a.assignee_email)) = v_email and a.status in ('Assigned', 'Returned')
    order by exists (select 1 from public.letters_to_sign l where l.item_id = a.id and l.draft_key = v_key) desc, a.assigned_at desc limit 1;
    if v_la.id is null then
      v_school := not v_mgr and not ('DIET' = any(v_heads));
      insert into public.letter_actions (document_id, assignee_email, assignee_name, assignee_type, assigned_by, status)
      values (v_doc.id, v_email, v_who, case when v_school then 'SchoolStaff' else 'DIET' end, v_email, 'Assigned') returning * into v_la;
      update public.letter_actions set root_id = id where id = v_la.id;
    end if;
  else
    select * into v_la from public.letter_actions where id::text = v_ref for update;
    if v_la.id is null then raise exception 'That letter is no longer in the list. Reload the page.'; end if;
  end if;
  if lower(trim(coalesce(v_la.assignee_email, ''))) <> v_email or v_la.status not in ('Assigned', 'Returned') then raise exception 'This letter is no longer with you for action. Reload the page.'; end if;

  select * into v_waits from public.letters_to_sign where item_id = v_la.id and signed_at is null and document_id is not null order by recorded_at desc limit 1;
  if v_waits.id is not null and v_waits.draft_key is distinct from v_key then raise exception 'You have already made a reply to this letter. Change it with “Edit letter” in To do.'; end if;
  if v_waits.id is null and v_la.due_date < now() and v_delay = '' then raise exception 'This letter is past its due date. Write the reason for the delay.'; end if;

  v_id := public._letter_put_unsigned(p_payload, public._letter_made(p_payload), v_la.id);
  select * into v_reply from public.documents where id = v_id;
  v_first := v_waits.id is null;
  update public.letter_actions a set
    reply_document_id = coalesce(reply_document_id, v_id), reply_document_ids = case when v_id = any(reply_document_ids) then reply_document_ids else reply_document_ids || v_id end,
    -- The step of the letter before the change makes room for the new one.
    history = public._append_letter_step((select coalesce(jsonb_agg(h order by n), '[]') from jsonb_array_elements(a.history) with ordinality u(h, n) where not coalesce(h->>'reply', '') = v_id::text),
      'Reply made, signed copy awaited', v_who, v_note, left(trim(coalesce(p_payload->>'orders', '')), 500), v_delay, public._letter_link(v_id),
      '[]', (select coalesce(jsonb_agg(jsonb_build_object('no', '#' || coalesce(d.serial_no, ''), 'title', coalesce(d.title, ''), 'url', 'https://drive.google.com/file/d/' || d.id || '/view') order by l.n), '[]')
        from jsonb_array_elements_text(case when jsonb_typeof(p_payload->'linkedIds') = 'array' then p_payload->'linkedIds' else '[]' end) with ordinality l(id, n)
        join public.documents d on d.id::text = l.id where public.can_view_document(d.id) and not d.is_unsigned))
  where a.id = v_la.id;
  update public.letter_actions set history = jsonb_set(history, array[(jsonb_array_length(history) - 1)::text, 'reply'], to_jsonb(v_id::text)) where id = v_la.id;

  -- The office has replied: the letter is taken off those who still had to act on it.
  if v_first and (v_ref like 'doc:%' or coalesce((p_payload->>'reply')::boolean, false)) and (v_mgr or 'DIET' = any(v_heads)) then
    for r in update public.letter_actions set status = 'Unassigned', history = public._append_letter_step(history, 'Unassigned (office replied directly)', v_who, v_note)
      where document_id = v_la.document_id and id <> v_la.id and status in ('Assigned', 'Returned') and coalesce(assignee_type, '') = 'DIET' returning assignee_name loop
      v_freed := v_freed || case when v_freed = '' then '' else ', ' end || coalesce(r.assignee_name, '');
    end loop;
  end if;
  perform public._audit(v_email, 'reply_to_sign', v_la.id::text, v_id::text);
  return jsonb_build_object('docId', v_id, 'message', 'Recorded. When the reply is signed, open To do and press “Upload signed letter”.' || case when v_freed <> '' then ' The letter is unassigned from ' || v_freed || '.' else '' end);
end;
$$;

-- A letter as a line in the history of the one that it answers.
create function public._letter_link(p_doc uuid) returns jsonb language sql stable security definer set search_path to 'public' as $$
  select coalesce(jsonb_agg(jsonb_build_object('id', d.id, 'serial', coalesce(d.serial_no, ''), 'title', d.title, 'to', coalesce(d.addressed_to, ''), 'visibility', d.visibility, 'status', d.status,
    'url', case when d.is_unsigned then '' else 'https://drive.google.com/file/d/' || d.id || '/view' end, 'by', public._staff_name(d.uploaded_by_email))), '[]') from public.documents d where d.id = p_doc;
$$;


-- 4. The signed copy.

-- The recipients of a letter, a line each: { to, copyTo }.
create function public._letter_recipients(p_doc uuid) returns jsonb language plpgsql stable security definer set search_path to 'public' as $$
declare
  v_lts public.letters_to_sign%rowtype; p jsonb; v_to text; v_copy text; v_addr text := (select addressed_to from public.documents where id = p_doc);
  v_ai jsonb; v_blocks text;
begin
  select * into v_lts from public.letters_to_sign where document_id = p_doc order by recorded_at desc limit 1;
  if coalesce(v_lts.source, '') not in ('made', 'plain') then
    return jsonb_build_object('to', coalesce(nullif(v_lts.answers->>'nlTo', ''), v_addr, ''), 'copyTo', coalesce(v_lts.answers->>'nlCopy', ''));
  end if;
  select source_json->'p' into p from public.letter_sources where document_id = p_doc;
  v_ai := v_lts.answers->'ai';
  if p->>'language' = 'Hindi' and jsonb_typeof(v_ai->'v') = 'object' then   -- the words are in Hindi: the offices that were chosen in the list
    select case when coalesce((v_ai->'v'->>'aiAllBlocks')::boolean, false) then null else string_agg(b || ' block', ', ') end into v_blocks
    from jsonb_array_elements_text(case when jsonb_typeof(v_ai->'blocks') = 'array' then v_ai->'blocks' else '[]' end) b;
    select string_agg(case when w ~* '^(All |Group:)|Education Block\s' or w !~* '\((BEEOs|BPOs|DEOs|GSSS|GHS|GMS|GPS|CGPS)\)|^Heads of all' then w when v_blocks is null then 'All ' || w else w || ' (' || v_blocks || ')' end, E'\n') into v_to
    from (select k || coalesce(s->>'except', '') as w from jsonb_each(case when jsonb_typeof(v_ai->'who'->'chosen'->'sel') = 'object' then v_ai->'who'->'chosen'->'sel' else '{}' end) e(k, s)) q;
    select string_agg(k || coalesce(s->>'except', ''), E'\n') into v_copy
    from jsonb_each(case when jsonb_typeof(v_ai->'copy'->'chosen'->'sel') = 'object' then v_ai->'copy'->'chosen'->'sel' else '{}' end) e(k, s);
    return jsonb_build_object('to', concat_ws(E'\n', v_to, v_ai->'v'->>'aiAlso'), 'copyTo', concat_ws(E'\n', v_copy, v_ai->'v'->>'aiCopyOther'));
  end if;
  v_to := coalesce(nullif(p->>'to', ''), v_addr, '');
  if p->>'toOne' = '1' then v_to := regexp_replace(v_to, '\s*\n\s*', ' ', 'g'); end if;
  return jsonb_build_object('to', v_to, 'copyTo', coalesce(p->>'copyTo', ''));
end;
$$;

create or replace function public.letter_upload_signed(p_payload jsonb) returns jsonb language plpgsql security definer set search_path to 'public' as $$
declare
  v_email text := lower(trim(coalesce(public.current_user_email(), '')));
  v_key text := trim(coalesce(p_payload->>'r2Key', '')); v_no text := trim(regexp_replace(left(trim(coalesce(p_payload->>'despatchNo', '')), 60), '^no\.?\s+', '', 'i'));
  v_day timestamptz; v_lts public.letters_to_sign%rowtype; v_doc public.documents%rowtype; v_la public.letter_actions%rowtype;
  v_line text := ''; v_prefix text := ''; v_ref text := ''; v_reg text := ''; v_regno text; v_mine text[]; v_to jsonb; v_keys text[]; v_lines jsonb;
  v_year int; v_clash text; v_msg text; v_step jsonb; v_open boolean; v_done boolean; v_own boolean;
begin
  if v_key = '' then raise exception 'Choose the file of the signed letter (scan or photo).'; end if;
  select * into v_doc from public.documents where id::text = trim(coalesce(p_payload->>'documentId', '')) for update;
  select * into v_lts from public.letters_to_sign where document_id = v_doc.id order by recorded_at desc limit 1;
  if v_doc.id is null or v_lts.id is null or v_lts.signed_at is not null then raise exception 'The signed copy of this letter is already here. Reload the page.'; end if;
  v_line := coalesce(v_lts.number_prefix, '');
  if not coalesce(public.is_admin() or public.is_role_manager() or lower(trim(coalesce(v_lts.writer, ''))) = v_email or public.is_diet_clerk(v_email)
    or (v_line ~ ':' and public.keeps_office_registers(v_line, v_email)), false) then
    raise exception 'Only the person who wrote the letter, the diary and despatch coordinator, or a Publisher, can upload its signed copy.';
  end if;
  v_own := coalesce(v_lts.source, '') = 'plain';

  if not v_own then
    v_day := coalesce(public._parse_ist_ts(substring(p_payload->>'issuedOn' from '^\d{4}-\d{2}-\d{2}$')), case when coalesce(p_payload->>'issuedOn', '') = '' then now() end);
    if v_day is null then raise exception 'Enter the date of issue.'; end if;
    if v_day > now() + interval '1 day' then raise exception 'The date of issue cannot be in the future.'; end if;
    if coalesce(v_lts.source, '') = 'made' then
      if v_no = '' then raise exception 'Type the despatch number of the letter.'; end if;
      v_prefix := case when v_line ~ ':' then '' else v_line end;
      v_reg := case when v_line ~ ':' then v_line else 'DIET' end;
    elsif v_no <> '' then   -- a letter that was not written here: a number of DIET, of the DPO or of the writer's own office goes in the register
      select array_agg(o) into v_mine from unnest(public._user_office_keys(v_lts.writer)) o where o ~ '^(BPO|BEEO|SCHOOL):';
      if v_mine is not null then v_reg := case when p_payload->>'office' = any(v_mine) then p_payload->>'office' else v_mine[1] end;
      else
        v_prefix := case when upper(v_no) ~ '^EDN-CHM-DIET-.' then 'EDN-CHM-DIET-' when upper(v_no) ~ '^EDN-CHM-SS-.' then 'EDN-CHM-SS-' else '' end;
        v_reg := case when v_prefix <> '' then 'DIET' else '' end;
      end if;
    end if;
    if v_prefix <> '' and upper(v_no) like v_prefix || '_%' then v_no := substr(v_no, length(v_prefix) + 1); end if;
    v_ref := case when v_no <> '' then v_prefix || v_no else '' end;
    -- DIET and the DPO share one register here, and each counts for itself.
    v_regno := case when v_prefix = 'EDN-CHM-SS-' then 'SS-' else '' end || v_no;
    v_year := extract(year from v_day at time zone 'Asia/Kolkata');
    if v_reg <> '' then
      select subject into v_clash from public.despatch_register where upper(trim(office)) = upper(v_reg) and year = v_year and lower(trim(despatch_no)) = lower(v_regno) and document_id is distinct from v_doc.id limit 1;
      if found then raise exception 'Despatch No. % is already recorded for "%". Check the office despatch register.', v_no, v_clash; end if;
    end if;
  end if;
  v_to := public._letter_recipients(v_doc.id);

  update public.documents set r2_key = v_key, file_name = coalesce(nullif(trim(p_payload->>'fileName'), ''), 'signed-letter.pdf'), mime_type = coalesce(nullif(trim(p_payload->>'mimeType'), ''), 'application/pdf'),
    size_bytes = nullif(p_payload->>'sizeBytes', '')::bigint, issue_date = coalesce(v_day, issue_date), reference_number = case when v_ref <> '' then v_ref else reference_number end, is_unsigned = false, needs_review = false
  where id = v_doc.id;
  if v_reg <> '' then
    update public.despatch_register set office = v_reg, despatch_no = v_regno, year = v_year, issued_at = v_day, issued_by = v_email, reference_no = v_ref, signed_r2_key = v_key where document_id = v_doc.id;
    if not found then
      insert into public.despatch_register (despatch_no, office, year, document_id, serial_no, subject, addressed_to, reference_no, issued_at, issued_by, signed_r2_key, item_id)
      values (v_regno, v_reg, v_year, v_doc.id, v_doc.serial_no, v_doc.title, v_doc.addressed_to, v_ref, v_day, v_email, v_key, v_lts.item_id);
    end if;
  end if;
  -- The words that were kept for "Edit letter" go. Its recipients stay, for Forward.
  update public.letters_to_sign set signed_at = now(), signed_by = v_email, typed_number = v_no, answers = '{}' where id = v_lts.id;
  insert into public.letter_sources (document_id, source_json) values (v_doc.id, v_to) on conflict (document_id) do update set source_json = excluded.source_json, saved_at = now();
  delete from public.saved_letters where document_id = v_doc.id or (draft_key = v_lts.draft_key and lower(trim(writer)) = lower(trim(v_lts.writer)));
  v_msg := 'The signed letter is saved' || case when v_no <> '' then ' with despatch No. ' || v_no else '' end || '. It can be opened in “Documents and letters” now.';

  -- To the offices that it is written to, and those that get a copy.
  select jsonb_agg(regexp_replace(regexp_replace(trim(l), '^\d+[.)]\s+', ''), '(\s+for\s+(n/a|necessary action)(\s+please)?)?[\s,;.]*$', '', 'i')) into v_lines
  from regexp_split_to_table(coalesce(v_to->>'to', '') || E'\n' || coalesce(v_to->>'copyTo', ''), '[;\n]+') l where trim(l) <> '';
  v_keys := array_remove(public._resolve_delivery_offices(coalesce(v_lines, '[]'), v_doc.office), v_doc.office);
  if coalesce(array_length(v_keys, 1), 0) > 0 and not exists (select 1 from public.letter_deliveries where document_id = v_doc.id) then
    insert into public.letter_deliveries (document_id, delivered_by, offices, forwarded_by_office) values (v_doc.id, v_email, v_keys, v_doc.office);
    v_msg := v_msg || ' It is now in the letters of ' || case when array_length(v_keys, 1) = 1 then public._office_label_full(v_keys[1]) else array_length(v_keys, 1) || ' offices' end || '.';
  end if;

  -- A reply: the action on the letter that it answers is reported now.
  select a.* into v_la from public.letter_actions a where a.id = v_lts.item_id for update;
  select h into v_step from jsonb_array_elements(v_la.history) h where h->>'reply' = v_doc.id::text;
  if v_step is not null then
    v_open := v_la.status in ('Assigned', 'Returned') and lower(trim(v_la.assignee_email)) = lower(trim(v_lts.writer));
    v_done := coalesce(v_la.assignee_type, '') in ('SchoolStaff', 'OfficeStaff') or lower(trim(coalesce(v_la.assigned_by, ''))) = lower(trim(v_lts.writer));
    update public.letter_actions set
      status = case when not v_open then status when v_done then 'Closed' else 'Action taken' end,
      action_note = case when v_open then v_step->>'note' else action_note end, action_at = case when v_open then now() else action_at end,
      history = public._append_letter_step((select jsonb_agg(case when h->>'reply' = v_doc.id::text then h || '{"note":"","orders":"","delay":"","letters":[],"linked":[]}' else h end order by n) from jsonb_array_elements(history) with ordinality u(h, n)),
        case when not v_open then 'Signed copy of the reply uploaded' when v_done then 'Closed (reply sent)' else 'Action taken' end, v_step->>'by', v_step->>'note', v_step->>'orders', v_step->>'delay', public._letter_link(v_doc.id), '[]', v_step->'linked')
    where id = v_la.id;
    if v_open then v_msg := v_msg || case when v_done then ' The letter that it answers is now under “Done”.' else ' The letter that it answers is now with ' || public._staff_name(v_la.assigned_by) || ' to close.' end; end if;
  end if;
  perform public._audit(v_email, 'upload_signed_letter', v_doc.id::text, coalesce(nullif(v_ref, ''), '(no despatch no)'));
  return jsonb_build_object('message', v_msg);
end;
$$;

-- "Upload my own letter": kept until its signed copy is here, or signed already.
create or replace function public.letter_record_own(p_payload jsonb) returns jsonb language plpgsql security definer set search_path to 'public' as $$
declare v_id uuid; v_kind text := trim(coalesce(p_payload->>'kind', '')); v_r2 text := trim(coalesce(p_payload->>'r2Key', ''));
begin
  if trim(coalesce(p_payload->>'subject', '')) = '' or trim(coalesce(p_payload->>'addressedTo', '')) = '' then raise exception 'Write the subject and whom the letter is addressed to.'; end if;
  v_id := public._letter_put_unsigned(p_payload, jsonb_build_object('upload', true, 'subject', p_payload->>'subject', 'kind', coalesce(nullif(v_kind, ''), 'Letter'), 'priority', p_payload->>'priority'), null);
  if not coalesce((p_payload->>'signed')::boolean, false) then
    return jsonb_build_object('docId', v_id, 'message', 'Kept in To do. When the letter is signed, press “Upload signed letter” there.');
  end if;
  return jsonb_build_object('docId', v_id, 'signed', true, 'message', (select public.letter_upload_signed(jsonb_build_object('documentId', d.id, 'r2Key', d.r2_key, 'fileName', d.file_name, 'mimeType', d.mime_type, 'sizeBytes', d.size_bytes,
    'despatchNo', p_payload->>'despatchNo', 'issuedOn', p_payload->>'issuedOn', 'office', p_payload->>'office'))->>'message' from public.documents d where d.id = v_id));
end;
$$;


-- 5. Saved for later, and opened again.

create or replace function public.letter_save_later(p_payload jsonb) returns jsonb language plpgsql security definer set search_path to 'public' as $$
declare
  v_email text := lower(trim(coalesce(public.current_user_email(), ''))); v_key text := left(trim(coalesce(p_payload->>'key', '')), 60);
  v_ref text := trim(coalesce(p_payload->>'itemId', '')); v_doc uuid := nullif(trim(coalesce(p_payload->>'docId', '')), '')::uuid;
  v_answers jsonb := public._json_of(p_payload->'answers'); v_old jsonb; v_files jsonb;
begin
  if not coalesce(public.can_upload_document(), false) then raise exception 'Your account cannot write letters.'; end if;
  if v_key = '' or v_answers = '{}' then raise exception 'The letter could not be saved. Reload the page.'; end if;
  if length(v_answers::text) > 100000 then raise exception 'This letter is too long to be saved.'; end if;
  if v_doc is not null and not exists (select 1 from public.letters_to_sign where document_id = v_doc and draft_key = v_key and signed_at is null and lower(trim(writer)) = v_email) then
    raise exception 'The signed copy of this letter is already here, so it cannot be changed. Reload the page.';
  end if;
  select files into v_old from public.saved_letters where draft_key = v_key and lower(trim(coalesce(writer, ''))) = v_email;
  select coalesce(jsonb_agg(case when o.f is not null then o.f || jsonb_build_object('n', k->'n', 'title', k->>'title') else jsonb_build_object('n', k->'n', 'title', k->>'title', 'doc', k->>'doc') end order by u.n), '[]') into v_files
  from jsonb_array_elements(case when jsonb_typeof(p_payload->'files') = 'array' then p_payload->'files' else '[]' end) with ordinality u(k, n)
  left join lateral (select f from jsonb_array_elements(coalesce(v_old, '[]')) f where f->>'id' = k->>'id') o on true
  where o.f is not null or coalesce(k->>'doc', '') <> '';
  insert into public.saved_letters as s (draft_key, writer, saved_at, title, addressed_to, item_id, item_ref, document_id, files, answers)
  values (v_key, v_email, now(), left(trim(coalesce(p_payload->>'title', '')), 400), left(trim(coalesce(p_payload->>'to', '')), 300),
    (select id from public.letter_actions where id::text = v_ref), v_ref, v_doc, v_files, v_answers)
  on conflict (draft_key) do update set saved_at = now(), title = excluded.title, addressed_to = excluded.addressed_to, item_id = excluded.item_id, item_ref = excluded.item_ref,
    document_id = excluded.document_id, files = excluded.files, answers = excluded.answers
  where lower(trim(coalesce(s.writer, ''))) = v_email;
  if not found then raise exception 'The letter could not be saved. Reload the page.'; end if;
  return jsonb_build_object('savedAt', to_char(now() at time zone 'Asia/Kolkata', 'FMHH12:MI AM'));
end;
$$;

create or replace function public.letter_get_saved(p_key text) returns jsonb language plpgsql stable security definer set search_path to 'public' as $$
declare v_sl public.saved_letters%rowtype;
begin
  select * into v_sl from public.saved_letters where draft_key = p_key and lower(trim(coalesce(writer, ''))) = lower(trim(public.current_user_email()));
  if v_sl.draft_key is null then raise exception 'Saved letter not found.'; end if;
  return jsonb_build_object('key', v_sl.draft_key, 'itemId', coalesce(nullif(v_sl.item_ref, ''), v_sl.item_id::text, ''), 'docId', coalesce(v_sl.document_id::text, ''), 'saved', true, 'answers', v_sl.answers::text,
    'enclosures', coalesce((select jsonb_agg(case when f ? 'doc' then jsonb_build_object('id', f->>'doc', 'title', f->>'title', 'name', coalesce(d.file_name, d.title), 'file', false)
        else jsonb_build_object('id', f->>'id', 'title', f->>'title', 'name', f->>'name', 'file', true) end order by f->'n')
      from jsonb_array_elements(coalesce(v_sl.files, '[]')) f left join public.documents d on d.id::text = f->>'doc' and d.enclosure_of = v_sl.document_id where not f ? 'doc' or d.id is not null), '[]'));
end;
$$;

-- "Edit letter", for its writer only. What was saved after the last print goes before what was printed.
create or replace function public.letter_get_unsigned(p_doc_id uuid) returns jsonb language plpgsql stable security definer set search_path to 'public' as $$
declare v_email text := lower(trim(coalesce(public.current_user_email(), ''))); v_lts public.letters_to_sign%rowtype;
begin
  select * into v_lts from public.letters_to_sign where document_id = p_doc_id and lower(trim(coalesce(writer, ''))) = v_email order by recorded_at desc limit 1;
  if v_lts.id is null then raise exception 'Only the person who wrote this letter can edit it.'; end if;
  if v_lts.signed_at is not null then raise exception 'The signed copy of this letter is already here, so it cannot be edited. Reload the page.'; end if;
  if exists (select 1 from public.saved_letters where draft_key = v_lts.draft_key and lower(trim(writer)) = v_email) then return public.letter_get_saved(v_lts.draft_key); end if;
  return jsonb_build_object('key', coalesce(v_lts.draft_key, v_lts.id::text), 'docId', p_doc_id, 'itemId', coalesce(v_lts.item_id::text, ''), 'answers', v_lts.answers::text,
    'upload', coalesce((v_lts.answers->>'upload')::boolean, v_lts.source = 'upload', false),
    'enclosures', coalesce((select jsonb_agg(jsonb_build_object('id', e.id, 'title', coalesce(e.title, e.file_name), 'name', coalesce(e.file_name, e.title), 'file', false) order by e.uploaded_at) from public.documents e where e.enclosure_of = p_doc_id), '[]'));
end;
$$;

-- The words of an unsigned letter, from which an Administrator's page makes its marked copy. Null for a letter that was uploaded.
create function public.letter_unsigned_source(p_doc_id uuid) returns jsonb language plpgsql stable security definer set search_path to 'public' as $$
declare v_lts public.letters_to_sign%rowtype; v_src jsonb;
begin
  if not coalesce(public.is_admin(), false) then raise exception 'Only an Administrator can open an unsigned copy.'; end if;
  select * into v_lts from public.letters_to_sign where document_id = p_doc_id order by recorded_at desc limit 1;
  if v_lts.id is null or v_lts.signed_at is not null then raise exception 'The signed copy of this letter is here now. Reload the page and press View.'; end if;
  if coalesce(v_lts.source, '') not in ('made', 'plain') then return null; end if;
  select source_json into v_src from public.letter_sources where document_id = p_doc_id;
  return jsonb_build_object('source', v_src, 'sender', case when v_lts.number_prefix ~ ':' then public._letter_office_sender(v_lts.number_prefix, '') end);
end;
$$;


-- 6. What the AI is told besides the person's own words.

create function public.letter_ai_context(p_item text, p_sender text) returns jsonb language plpgsql stable security definer set search_path to 'public' as $$
declare v_email text := lower(trim(coalesce(public.current_user_email(), ''))); v_me public.staff%rowtype; v_la public.letter_actions%rowtype; v_doc public.documents%rowtype; v_own jsonb; v_sender jsonb; v_id text := trim(coalesce(p_item, ''));
begin
  if not coalesce(public.is_registered_staff(), false) then raise exception 'Only staff can use this.'; end if;
  select * into v_me from public.staff where lower(trim(email)) = v_email order by added_at limit 1;
  if v_id like 'doc:%' then v_id := split_part(substr(v_id, 5), '@', 1);
  elsif v_id <> '' then
    select * into v_la from public.letter_actions where id::text = v_id;
    if v_la.id is null or not (lower(trim(coalesce(v_la.assignee_email, ''))) = v_email or coalesce(public.is_admin(), false)) then raise exception 'This letter is no longer with you for action. Reload the page.'; end if;
    v_id := v_la.document_id::text;
  end if;
  if v_id <> '' then
    select * into v_doc from public.documents where id::text = v_id;
    if v_doc.id is null or not coalesce(public.can_view_document(v_doc.id), false) then raise exception 'Original document not found.'; end if;
  end if;
  v_own := public._letter_own_sender(v_email);
  if v_own->>'name' is distinct from p_sender then
    v_own := null;
    select s into v_sender from jsonb_array_elements(public._letter_senders(v_email)) s where s->>'name' = p_sender;
    if v_sender is null and coalesce(p_sender, '') <> '' then raise exception 'This letterhead is not of your office. Reload the page and choose who the letter is from.'; end if;
  end if;
  return jsonb_build_object('name', coalesce(nullif(trim(v_me.name), ''), v_email), 'designation', coalesce(v_me.designation, ''), 'own', v_own is not null, 'place', coalesce(v_own->>'place', ''), 'heading', coalesce(v_sender->'heading', '[]'),
    'doc', case when v_doc.id is not null then jsonb_build_object('id', v_doc.id, 'subject', coalesce(v_doc.title, ''), 'referenceNumber', coalesce(v_doc.reference_number, ''), 'dated', public._fmt_ist_date(v_doc.issue_date),
      'from', coalesce(public._letter_sent_by(v_doc.id, v_email), ''), 'to', coalesce(v_doc.addressed_to, ''), 'summary', coalesce(v_doc.description, ''), 'mime', coalesce(v_doc.mime_type, ''), 'size', coalesce(v_doc.size_bytes, 0)) end);
end;
$$;

create function public.document_ai_lists(p_doc_id text default '') returns jsonb language plpgsql stable security definer set search_path to 'public' as $$
begin
  if not coalesce(public.can_upload_document(), false) then raise exception 'Your account cannot upload documents.'; end if;
  if coalesce(p_doc_id, '') <> '' and not exists (select 1 from public.documents d where d.id::text = p_doc_id and public.can_view_document(d.id)) then raise exception 'Document not found.'; end if;
  return jsonb_build_object('categories', (select coalesce(jsonb_agg(name order by name), '[]') from public.categories), 'interventions', (select coalesce(jsonb_agg(name order by name), '[]') from public.intervention_list),
    'doc', (select jsonb_build_object('name', d.file_name, 'mime', d.mime_type, 'size', d.size_bytes) from public.documents d where d.id::text = p_doc_id));
end;
$$;


-- 6b. A received letter is from the office that sent it, and its reply is from the office that has it.
create function public._letter_sent_by(p_doc uuid, p_email text) returns text language sql stable security definer set search_path to 'public' as $$
  select coalesce(case when public._doc_delivered_to_user(d.id, p_email) then (
      select case when l.number_prefix ~ '^(SCHOOL|BPO|BEEO):' then public._office_label_full(l.number_prefix)
        when l.number_prefix like 'EDN-CHM-SS%' then 'District Project Officer (SS)' when l.number_prefix like 'EDN-CHM-DIET%' then 'Principal, DIET Chamba' end
      from public.letters_to_sign l where l.document_id = d.id order by l.recorded_at desc limit 1) end, d.sender, '')
  from public.documents d where d.id = p_doc;
$$;

create function public._item_office(la public.letter_actions) returns text language sql stable security definer set search_path to 'public' as $$
  select coalesce(
    (select l.number_prefix from public.letters_to_sign l where l.item_id = la.id and l.signed_at is null and l.number_prefix ~ '^(SCHOOL|BPO|BEEO):' order by l.recorded_at desc limit 1),
    (select k.o from unnest(public._user_office_keys(la.assignee_email)) with ordinality k(o, n) where k.o ~ '^(SCHOOL|BPO|BEEO):'
      order by exists (select 1 from public.letter_deliveries x where x.document_id = la.document_id and k.o = any(x.offices)) desc,
        k.o = (select d.office from public.documents d where d.id = la.document_id) desc nulls last, k.n limit 1));
$$;

select pg_temp.patch('_letter_item_json', array[
  $q$    'sender', coalesce(v_doc.sender, ''),$q$, $q$    'sender', coalesce(public._letter_sent_by(v_doc.id, v_email), ''),
    'from', case when v_is_school and v_mine and la.status in ('Assigned', 'Returned') and public._item_office(la) is not null then public._letter_office_sender(public._item_office(la), v_email) end,$q$,
  $q$    'charge', v_charge,$q$, $q$    'charge', case when v_is_school and cardinality(public._user_office_keys(v_email)) > 1 then public._office_label_full(public._item_office(la)) else v_charge end,$q$]);
select pg_temp.patch('get_members_page_data', array[$q$    'sender', coalesce(d.sender, ''),$q$, $q$    'sender', public._letter_sent_by(d.id, v_email),$q$]);


-- 7. Only signed-in people may call these, and only those that the pages use.
do $$
declare r record;
begin
  for r in select p.oid::regprocedure as f, p.proname as n from pg_proc p where p.pronamespace = 'public'::regnamespace
    and p.proname in ('_full_school_name', '_letter_office_sender', '_letter_senders', '_letter_own_sender', '_json_of', '_letter_put_unsigned', '_letter_made', '_letter_link', '_letter_recipients', '_letter_sent_by', '_item_office',
      'letter_record_new', 'letter_record_reply', 'letter_upload_signed', 'letter_record_own', 'letter_save_later', 'letter_get_saved', 'letter_get_unsigned', 'letter_unsigned_source', 'letter_ai_context', 'document_ai_lists') loop
    execute format('revoke all on function %s from public, anon, authenticated', r.f);
    if r.n not like '\_%' then execute format('grant execute on function %s to authenticated, service_role', r.f); end if;
  end loop;
end;
$$;
