-- Only for the TEST COPY of eDak (never for the real one): made-up offices and people, one account for each,
-- and "Start afresh". Run after schema.sql. All accounts share one test code; it is set apart from this file:
--   select public._test_code('the code');
-- Nothing here is a real person, number or school. Addresses ending in .test cannot receive email.

create table public.test_state (id integer primary key default 1 check (id = 1), code_hash text not null default '');
insert into public.test_state (id) values (1);
alter table public.test_state enable row level security;
revoke all on public.test_state from public, anon, authenticated;

-- An account for everybody in the Staff list who has an email, so a person added while testing can sign in too.
create function public._test_account(p_email text, p_name text) returns void language plpgsql security definer set search_path to 'public' as $$
declare v_id uuid := gen_random_uuid(); v_email text := lower(trim(coalesce(p_email, ''))); v_hash text := (select code_hash from public.test_state);
begin
  if v_hash = '' or not public.is_valid_email(v_email) or exists (select 1 from auth.users where lower(email) = v_email) then return; end if;
  perform set_config('edak.test_account', 'yes', true);
  insert into auth.users (instance_id, id, aud, role, email, encrypted_password, email_confirmed_at, raw_app_meta_data, raw_user_meta_data, created_at, updated_at,
    confirmation_token, recovery_token, email_change_token_new, email_change)
  values ('00000000-0000-0000-0000-000000000000', v_id, 'authenticated', 'authenticated', v_email, v_hash, now(), '{"provider":"email","providers":["email"]}',
    jsonb_build_object('full_name', p_name), now(), now(), '', '', '', '');
  insert into auth.identities (id, provider_id, user_id, identity_data, provider, last_sign_in_at, created_at, updated_at)
  values (gen_random_uuid(), v_id::text, v_id, jsonb_build_object('sub', v_id::text, 'email', v_email, 'email_verified', true), 'email', now(), now(), now());
  perform set_config('edak.test_account', '', true);
end;
$$;
create function public._test_person() returns trigger language plpgsql security definer set search_path to 'public' as $$
begin
  if new.in_staff_list then perform public._test_account(new.email, new.name); end if;
  return new;
end;
$$;
create trigger test_person after insert or update of email, in_staff_list on public.people for each row execute function public._test_person();

-- Nobody can make an account from outside.
create function public._test_no_signup() returns trigger language plpgsql security definer set search_path to 'public' as $$
begin
  if coalesce(current_setting('edak.test_account', true), '') <> 'yes' then raise exception 'Only the test accounts can sign in here.'; end if;
  return new;
end;
$$;
create trigger test_no_signup before insert on auth.users for each row execute function public._test_no_signup();

-- Empties everything and puts the made-up offices and people back. Accounts stay, so an open sign-in goes on working.
create function public._test_fill() returns void language plpgsql security definer set search_path to 'public' as $$
declare t text; x text;
begin
  for t in select c.relname from pg_class c where c.relnamespace = 'public'::regnamespace and c.relkind = 'r'
    and c.relname not in ('test_state', 'profiles', 'groups', 'user_groups', 'backup_state', 'mail_state') loop
    x := coalesce(x || ', ', '') || format('public.%I', t);
  end loop;
  execute 'truncate ' || x;
  delete from public.user_groups where true;

  insert into blocks (name) select unnest(array['Banikhet','Bharmour','Chamba','Chowari','Garola','Gehra','Hardaspura','Kalhel','Kiani','Mehla','Pangi','Salooni','Sihunta','Sundla','Tissa']);
  insert into categories (name) select unnest(array['Government Letters','School Education','Academic Resources','Office Orders','DIKSHA / Digital Education','Miscellaneous','Training and Workshops','Research and Reports','Notifications','Departmental Circulars','Meetings and Proceedings','Financial and Administrative Documents','Court Cases']);
  insert into intervention_list (name) select unnest(array['FLN (Foundational Literacy and Numeracy)','DIKSHA','Inclusive Education','Vocational Education','Community Mobilization','Yoga']);

  insert into school_list (udise, name, school_type, block, cluster_udise, cluster_name, pm_shri, kgbv, kgbv_name) values
    ('02019900001', 'GSSS Testpur', 'GSSS', 'Chamba', null, 'GSSS Testpur', true, true, 'KGBV Testpur'),
    ('02019900101', 'GSSS Namunagarh', 'GSSS', 'Tissa', null, 'GSSS Namunagarh', false, false, null);
  insert into school_list (udise, name, school_type, block, cluster_udise, cluster_name) values
    ('02019900002', 'GHS Nakalgaon', 'GHS', 'Chamba', '02019900001', 'GSSS Testpur'),
    ('02019900003', 'GMS Abhyas', 'GMS', 'Chamba', '02019900001', 'GSSS Testpur'),
    ('02019900004', 'CGPS Pariksha', 'CGPS', 'Chamba', '02019900001', 'GSSS Testpur'),
    ('02019900005', 'GPS Udaharan', 'GPS', 'Chamba', '02019900001', 'GSSS Testpur');

  insert into staff (email, role, group_name, source, name, designation, mobile, office_head_of) values
    ('admin@edak.test', 'Administrator', 'DIET', 'Test', 'Anil Test', 'Programmer', '9000000001', ''),
    ('publisher@edak.test', 'Publisher', 'DIET', 'Test', 'Bina Test', 'Lecturer', '9000000002', ''),
    ('uploader@edak.test', 'Uploader', 'DIET', 'Test', 'Chetan Test', 'Senior Assistant', '9000000003', ''),
    ('dpo@edak.test', '', 'DIET', 'Test', 'Deepa Test', 'District Project Officer', '9000000004', 'DIET'),
    ('principal.diet@edak.test', '', 'DIET', 'Test', 'Eshan Test', 'Principal', '9000000005', 'DIET'),
    ('clerk.diet@edak.test', '', 'DIET', 'Test', 'Farida Test', 'Diary and Despatch Clerk', '9000000006', ''),
    ('coordinator1@edak.test', '', 'DIET', 'Test', 'Gopal Test', 'Lecturer', '9000000007', ''),
    ('coordinator2@edak.test', '', 'DIET', 'Test', 'Hema Test', 'Lecturer', '9000000008', '');
  insert into staff (email, role, group_name, source, name, designation, mobile, block, office_head_of) values
    ('deo.chamba@edak.test', '', 'DEOs', 'Test', 'Indu Test', 'DEO', '9000000009', 'Chamba', ''),
    ('beeo.chamba@edak.test', '', 'BEEOs', 'Test', 'Jagat Test', 'BEEO', '9000000010', 'Chamba', 'BEEO:Chamba'),
    ('bpo.tissa@edak.test', '', 'BPOs', 'Test', 'Kiran Test', 'BPO', '9000000011', 'Tissa', 'BPO:Tissa'),
    ('clerk.tissa@edak.test', '', 'BPOs', 'Test', 'Lalit Test', 'Clerk', '9000000012', 'Tissa', '');
  insert into staff (email, role, group_name, source, name, designation, mobile, block, school, udise, office_head_of, second_charge, school_interventions) values
    ('principal.chamba@edak.test', '', 'GSSS', 'Test', 'Meena Test', 'Principal', '9000000013', 'Chamba', 'GSSS Testpur', '02019900001', 'SCHOOL:02019900001', 'BPO:Chamba', ''),
    ('teacher@edak.test', '', 'GSSS', 'Test', 'Naresh Test', 'TGT (Arts)', '9000000014', 'Chamba', 'GSSS Testpur', '02019900001', '', '', 'FLN (Foundational Literacy and Numeracy)'),
    ('principal.tissa@edak.test', '', 'GSSS', 'Test', 'Omkar Test', 'Principal', '9000000015', 'Tissa', 'GSSS Namunagarh', '02019900101', 'SCHOOL:02019900101', '', ''),
    ('ghs@edak.test', '', 'GHS', 'Test', 'Pooja Test', 'Headmaster', '9000000016', 'Chamba', 'GHS Nakalgaon', '02019900002', 'SCHOOL:02019900002', '', ''),
    ('gms@edak.test', '', 'GMS', 'Test', 'Qadir Test', 'Incharge', '9000000017', 'Chamba', 'GMS Abhyas', '02019900003', 'SCHOOL:02019900003', '', ''),
    ('cgps@edak.test', '', 'CGPS', 'Test', 'Rekha Test', 'Centre Head Teacher', '9000000018', 'Chamba', 'CGPS Pariksha', '02019900004', 'SCHOOL:02019900004', '', ''),
    ('gps@edak.test', '', 'GPS', 'Test', 'Sunil Test', 'Head Teacher', '9000000019', 'Chamba', 'GPS Udaharan', '02019900005', 'SCHOOL:02019900005', '', '');
  insert into staff (email, role, group_name, source, name, designation, mobile, block, school, udise, kgbv_name) values
    ('warden@edak.test', '', 'KGBV Wardens', 'Test', 'Tara Test', 'Warden', '9000000020', 'Chamba', 'GSSS Testpur', '02019900001', 'KGBV Testpur');

  insert into coordinators (intervention_id, office, person_id)
    select i.id, 'DIET', p.id from intervention_list i join people p on p.email = case when i.name in ('FLN (Foundational Literacy and Numeracy)', 'DIKSHA', 'Yoga') then 'coordinator1@edak.test' else 'coordinator2@edak.test' end;
  update blocks set headquarters_udise = '02019900001' where name = 'Chamba';
end;
$$;

create function public.test_start_afresh() returns void language plpgsql security definer set search_path to 'public' as $$
begin
  if auth.uid() is null then raise exception 'Sign in with the test code first.'; end if;
  perform public._test_fill();
end;
$$;

create function public._test_code(p_code text) returns void language plpgsql security definer set search_path to 'public', 'extensions' as $$
declare v_hash text := extensions.crypt(p_code, extensions.gen_salt('bf'));
begin
  update public.test_state set code_hash = v_hash where id = 1;
  update auth.users set encrypted_password = v_hash where email like '%@%';
  perform public._test_account(p.email, p.name) from public.people p where p.in_staff_list;
end;
$$;
do $$
declare f text;
begin
  for f in select p.oid::regprocedure::text from pg_proc p where p.pronamespace = 'public'::regnamespace and p.proname ~ '^_?test_' loop
    execute 'revoke all on function ' || f || ' from public, anon, authenticated';
  end loop;
  grant execute on function public.test_start_afresh() to authenticated;
end;
$$;
select public._test_fill();

-- The same rights as in the real one: helpers (_...) cannot be called from outside.
do $$
declare f record;
begin
  for f in select p.oid::regprocedure::text as sig, p.proname from pg_proc p where p.pronamespace = 'public'::regnamespace
    and not exists (select 1 from pg_depend x where x.objid = p.oid and x.deptype = 'e') loop
    execute 'revoke all on function ' || f.sig || ' from public, anon';
    if (f.proname ~ '^_' and f.proname not in ('_group_of', '_office_udise', '_people_i_see', '_see_all_people'))
      or f.proname in ('handle_new_user', 'backup_data', 'backup_done', 'mail_take', 'mail_done') then
      execute 'revoke all on function ' || f.sig || ' from authenticated';
    end if;
  end loop;
  revoke all on public.register_counters from authenticated;
  -- Files of the test copy stay in its own storage, not in Cloudflare.
  if to_regclass('storage.buckets') is not null then
    insert into storage.buckets (id, name, public, file_size_limit) values ('test-files', 'test-files', false, 10485760) on conflict do nothing;
  end if;
end;
$$;
