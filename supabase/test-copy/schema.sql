set local check_function_bodies = off;
create table public.addressees (id uuid not null default gen_random_uuid(), sort_order integer, office text not null, for_necessary_action boolean not null default false, by_block boolean not null default false);
alter table public.addressees enable row level security; grant select,insert,update,delete on public.addressees to authenticated;
create table public.audit_logs (id uuid not null default gen_random_uuid(), logged_at timestamp with time zone not null default now(), actor text, action text not null, target_id text, details text);
alter table public.audit_logs enable row level security; grant select,insert,update,delete on public.audit_logs to authenticated;
create table public.blocks (name text not null);
alter table public.blocks enable row level security; grant select,insert,update,delete on public.blocks to authenticated;
create table public.categories (name text not null);
alter table public.categories enable row level security; grant select,insert,update,delete on public.categories to authenticated;
create table public.category_requests (id uuid not null default gen_random_uuid(), requested_at timestamp with time zone not null default now(), requested_by text not null, category_asked_for text not null, document_id uuid, document_title text, status text not null default 'Pending'::text, handled_by text, handled_at timestamp with time zone, category_used text);
alter table public.category_requests enable row level security; grant select,insert,update,delete on public.category_requests to authenticated;
create table public.deleted_records (id uuid not null default gen_random_uuid(), original_doc_id uuid not null, folder_label text not null, deleted_by text not null, deleted_at timestamp with time zone not null default now(), record_json jsonb not null default '{}'::jsonb, files_json jsonb not null default '[]'::jsonb);
alter table public.deleted_records enable row level security; grant select,insert,update,delete on public.deleted_records to authenticated;
create table public.despatch_register (id uuid not null default gen_random_uuid(), despatch_no text default ''::text, office text not null, year integer not null, allotted_at timestamp with time zone default now(), document_id uuid, serial_no text, subject text, addressed_to text, reference_no text, priority text default 'Ordinary'::text, item_id uuid, approved_by text, issue_by timestamp with time zone, issued_at timestamp with time zone, mode text, issued_by text, signed_r2_key text, draft_r2_key text, soft_copy_r2_key text, legacy_signed_file_id text, legacy_draft_file_id text, legacy_soft_copy_file_id text);
alter table public.despatch_register enable row level security; grant select,insert,update,delete on public.despatch_register to authenticated;
create table public.diary_register (id uuid not null default gen_random_uuid(), diary_no text default ''::text, register text not null default 'General'::text, year integer not null, received_on timestamp with time zone, mode text, document_id uuid, serial_no text, letter_no text, letter_dated timestamp with time zone, from_office text, subject text, item_id uuid, marked_to text, entered_by text, entered_at timestamp with time zone default now(), office text not null default 'DIET'::text);
alter table public.diary_register enable row level security; grant select,insert,update,delete on public.diary_register to authenticated;
create table public.directory_entries (id uuid not null default gen_random_uuid(), group_name text, name text, school_or_office text, block text, mobile text, email text, entered_by text, updated_at timestamp with time zone not null default now(), status text, udise_code text);
alter table public.directory_entries enable row level security; grant select,insert,update,delete on public.directory_entries to authenticated;
create table public.document_likes (document_id uuid not null, liked_by text not null, liked_at timestamp with time zone not null default now());
alter table public.document_likes enable row level security; grant select,insert,update,delete on public.document_likes to authenticated;
create table public.document_old_files (id uuid not null default gen_random_uuid(), document_id uuid not null, r2_key text, legacy_drive_file_id text, file_name text, mime_type text, size_bytes bigint, replaced_at timestamp with time zone not null default now(), replaced_by text);
alter table public.document_old_files enable row level security; grant select,insert,update,delete on public.document_old_files to authenticated;
create table public.document_shares (document_id uuid not null, group_id uuid not null);
alter table public.document_shares enable row level security; grant select,insert,update,delete on public.document_shares to authenticated;
create table public.documents (id uuid not null default gen_random_uuid(), title text not null, category text, reference_number text, issue_date timestamp with time zone, description text, file_name text, mime_type text, r2_key text, size_bytes bigint, legacy_drive_file_id text, visibility text not null default 'All users'::text, status text not null default 'Published'::text, uploaded_by uuid, uploaded_by_email text, uploaded_at timestamp with time zone not null default now(), alternate_link text, visible_from timestamp with time zone, visible_until timestamp with time zone, access_state text, needs_review boolean not null default false, addressed_to text, sender text, intervention text, coordinator text, coordinator_designation text, coordinator_phone text, coordinator_email text, audience text, serial_no text, office text default 'DIET'::text, office_staff_allowed text[] not null default '{}'::text[], private_set_by text, enclosure_of uuid, is_unsigned boolean not null default false);
alter table public.documents enable row level security; grant select,insert,update,delete on public.documents to authenticated;
create table public.file_shares (file_id uuid not null, group_id uuid not null);
alter table public.file_shares enable row level security; grant select,insert,update,delete on public.file_shares to authenticated;
create table public.files (id uuid not null default gen_random_uuid(), title text not null, r2_key text not null, mime_type text not null, size_bytes bigint not null, uploaded_by uuid, created_at timestamp with time zone default now());
alter table public.files enable row level security; grant select,insert,update,delete on public.files to authenticated;
create table public.groups (id uuid not null default gen_random_uuid(), name text not null);
alter table public.groups enable row level security; grant select,insert,update,delete on public.groups to authenticated;
create table public.inbox_logs (id uuid not null default gen_random_uuid(), logged_at timestamp with time zone not null default now(), source_file_id text, file_name text, status text, document_id uuid, details text);
alter table public.inbox_logs enable row level security; grant select,insert,update,delete on public.inbox_logs to authenticated;
create table public.interventions (id uuid not null default gen_random_uuid(), name text not null, coordinator text, designation text, phone text, email text);
alter table public.interventions enable row level security; grant select,insert,update,delete on public.interventions to authenticated;
create table public.letter_actions (id uuid not null default gen_random_uuid(), parent_id uuid, root_id uuid, document_id uuid, assignee_email text, assignee_name text, assignee_type text, block text, udise_code text, assigned_by text, assigned_at timestamp with time zone default now(), due_date timestamp with time zone, status text not null default 'Assigned'::text, action_note text, reply_document_id uuid, action_at timestamp with time zone, review_comment text, reviewed_by text, reviewed_at timestamp with time zone, notified text, last_reminder timestamp with time zone, history jsonb not null default '[]'::jsonb, priority text default 'Ordinary'::text, receipt_issue text, reply_document_ids uuid[] not null default '{}'::uuid[]);
alter table public.letter_actions enable row level security; grant select,insert,update,delete on public.letter_actions to authenticated;
create table public.letter_deliveries (id uuid not null default gen_random_uuid(), document_id uuid not null, delivered_at timestamp with time zone not null default now(), delivered_by text, offices text[] not null default '{}'::text[], forwarded_by_office text);
alter table public.letter_deliveries enable row level security; grant select,insert,update,delete on public.letter_deliveries to authenticated;
create table public.letter_forms (form_id text not null, writer text, created_at timestamp with time zone default now(), title text, link text, answers_id text);
alter table public.letter_forms enable row level security; grant select,insert,update,delete on public.letter_forms to authenticated;
create table public.letter_sources (document_id uuid not null, saved_at timestamp with time zone not null default now(), source_json jsonb not null default '{}'::jsonb);
alter table public.letter_sources enable row level security; grant select,insert,update,delete on public.letter_sources to authenticated;
create table public.letters_to_sign (id uuid not null default gen_random_uuid(), document_id uuid, writer text, recorded_at timestamp with time zone default now(), draft_key text, number_prefix text, typed_number text, signed_at timestamp with time zone, signed_by text, answers jsonb not null default '{}'::jsonb, source text, item_id uuid);
alter table public.letters_to_sign enable row level security; grant select,insert,update,delete on public.letters_to_sign to authenticated;
create table public.office_letterheads (office text not null, r2_key text not null, ratio numeric(6,4), updated_at timestamp with time zone not null default now(), updated_by text);
alter table public.office_letterheads enable row level security; grant select,insert,update,delete on public.office_letterheads to authenticated;
create table public.profiles (id uuid not null, email text not null, full_name text, created_at timestamp with time zone default now());
alter table public.profiles enable row level security; grant select,insert,update,delete on public.profiles to authenticated;
create table public.register_counters (office text not null, register text not null, year integer not null, last_no integer not null default 0);
alter table public.register_counters enable row level security; grant select,insert,update,delete on public.register_counters to authenticated;
create table public.saved_letters (draft_key text not null, writer text, saved_at timestamp with time zone default now(), title text, addressed_to text, item_id uuid, document_id uuid, files jsonb not null default '[]'::jsonb, answers jsonb not null default '{}'::jsonb);
alter table public.saved_letters enable row level security; grant select,insert,update,delete on public.saved_letters to authenticated;
create table public.school_groups (id uuid not null default gen_random_uuid(), office text not null, name text not null, school_udises text[] not null default '{}'::text[], saved_by text, saved_at timestamp with time zone not null default now(), deleted_at timestamp with time zone);
alter table public.school_groups enable row level security; grant select,insert,update,delete on public.school_groups to authenticated;
create table public.schools (id uuid not null default gen_random_uuid(), block text, cluster text, school_type text, school_name text not null, udise_code text, reports_to text, head_name text, designation text, whatsapp_number text, email text, pm_shri text, cbse text, kgbv_hostel text, warden_name text, warden_whatsapp text, warden_email text, school_email text);
alter table public.schools enable row level security; grant select,insert,update,delete on public.schools to authenticated;
create table public.schools_to_add (id uuid not null default gen_random_uuid(), school_type text, school_name text not null, block text, udise_code text, reports_to_udise text, head_name text, designation text, whatsapp_number text, email text, pm_shri text, cbse text, kgbv_hostel_attached text, kgbv_name text, warden_name text, warden_whatsapp text, warden_email text, also_bpo_of_block text, review_status text not null default 'Pending'::text, submitted_at timestamp with time zone not null default now(), reviewed_by text, reviewed_at timestamp with time zone);
alter table public.schools_to_add enable row level security; grant select,insert,update,delete on public.schools_to_add to authenticated;
create table public.site_config (id integer not null, version integer not null default 1, site jsonb not null, updated_at timestamp with time zone not null default now(), updated_by text);
alter table public.site_config enable row level security; grant select,insert,update,delete on public.site_config to authenticated;
create table public.site_photos (id text not null, data_base64 text not null, mime_type text not null default 'image/jpeg'::text, created_at timestamp with time zone not null default now(), uploaded_by text);
alter table public.site_photos enable row level security; grant select,insert,update,delete on public.site_photos to authenticated;
create table public.staff (id uuid not null default gen_random_uuid(), email text not null, role text, added_at timestamp with time zone default now(), name text, group_name text, source text, block text, designation text, mobile text, school text, udise text, office_head_of text, school_interventions text, second_charge text, drive_access text, reports_to_udise text, school_marks text, kgbv_name text, school_email text, national_code text);
alter table public.staff enable row level security; grant select,insert,update,delete on public.staff to authenticated;
create table public.teachers_to_add (id uuid not null default gen_random_uuid(), udise_code text not null, school_name text, block text, name text not null, designation text, mobile text, email text, national_code text, updated_at timestamp with time zone not null default now());
alter table public.teachers_to_add enable row level security; grant select,insert,update,delete on public.teachers_to_add to authenticated;
create table public.user_groups (user_id uuid not null, group_id uuid not null);
alter table public.user_groups enable row level security; grant select,insert,update,delete on public.user_groups to authenticated;
alter table public.addressees add constraint addressees_office_key UNIQUE (office);
alter table public.addressees add constraint addressees_pkey PRIMARY KEY (id);
alter table public.audit_logs add constraint audit_logs_pkey PRIMARY KEY (id);
alter table public.blocks add constraint blocks_pkey PRIMARY KEY (name);
alter table public.categories add constraint categories_pkey PRIMARY KEY (name);
alter table public.category_requests add constraint category_requests_pkey PRIMARY KEY (id);
alter table public.deleted_records add constraint deleted_records_pkey PRIMARY KEY (id);
alter table public.despatch_register add constraint despatch_register_pkey PRIMARY KEY (id);
alter table public.diary_register add constraint diary_register_pkey PRIMARY KEY (id);
alter table public.directory_entries add constraint directory_entries_pkey PRIMARY KEY (id);
alter table public.document_likes add constraint document_likes_pkey PRIMARY KEY (document_id, liked_by);
alter table public.document_old_files add constraint document_old_files_pkey PRIMARY KEY (id);
alter table public.document_shares add constraint document_shares_pkey PRIMARY KEY (document_id, group_id);
alter table public.documents add constraint documents_pkey PRIMARY KEY (id);
alter table public.documents add constraint documents_r2_key_key UNIQUE (r2_key);
alter table public.file_shares add constraint file_shares_pkey PRIMARY KEY (file_id, group_id);
alter table public.files add constraint files_pkey PRIMARY KEY (id);
alter table public.files add constraint files_r2_key_key UNIQUE (r2_key);
alter table public.groups add constraint groups_name_key UNIQUE (name);
alter table public.groups add constraint groups_pkey PRIMARY KEY (id);
alter table public.inbox_logs add constraint inbox_logs_pkey PRIMARY KEY (id);
alter table public.interventions add constraint interventions_name_key UNIQUE (name);
alter table public.interventions add constraint interventions_pkey PRIMARY KEY (id);
alter table public.letter_actions add constraint letter_actions_pkey PRIMARY KEY (id);
alter table public.letter_deliveries add constraint letter_deliveries_pkey PRIMARY KEY (id);
alter table public.letter_forms add constraint letter_forms_pkey PRIMARY KEY (form_id);
alter table public.letter_sources add constraint letter_sources_pkey PRIMARY KEY (document_id);
alter table public.letters_to_sign add constraint letters_to_sign_pkey PRIMARY KEY (id);
alter table public.office_letterheads add constraint office_letterheads_pkey PRIMARY KEY (office);
alter table public.profiles add constraint profiles_email_key UNIQUE (email);
alter table public.profiles add constraint profiles_pkey PRIMARY KEY (id);
alter table public.register_counters add constraint register_counters_pkey PRIMARY KEY (office, register, year);
alter table public.saved_letters add constraint saved_letters_pkey PRIMARY KEY (draft_key);
alter table public.school_groups add constraint school_groups_pkey PRIMARY KEY (id);
alter table public.schools add constraint schools_pkey PRIMARY KEY (id);
alter table public.schools_to_add add constraint schools_to_add_pkey PRIMARY KEY (id);
alter table public.site_config add constraint site_config_id_check CHECK ((id = 1));
alter table public.site_config add constraint site_config_pkey PRIMARY KEY (id);
alter table public.site_photos add constraint site_photos_pkey PRIMARY KEY (id);
alter table public.staff add constraint staff_pkey PRIMARY KEY (id);
alter table public.teachers_to_add add constraint teachers_to_add_pkey PRIMARY KEY (id);
alter table public.user_groups add constraint user_groups_pkey PRIMARY KEY (user_id, group_id);
alter table public.category_requests add constraint category_requests_document_id_fkey FOREIGN KEY (document_id) REFERENCES documents(id) ON DELETE SET NULL;
alter table public.despatch_register add constraint despatch_register_document_id_fkey FOREIGN KEY (document_id) REFERENCES documents(id) ON DELETE SET NULL;
alter table public.despatch_register add constraint despatch_register_item_id_fkey FOREIGN KEY (item_id) REFERENCES letter_actions(id) ON DELETE SET NULL;
alter table public.diary_register add constraint diary_register_document_id_fkey FOREIGN KEY (document_id) REFERENCES documents(id) ON DELETE SET NULL;
alter table public.diary_register add constraint diary_register_item_id_fkey FOREIGN KEY (item_id) REFERENCES letter_actions(id) ON DELETE SET NULL;
alter table public.document_likes add constraint document_likes_document_id_fkey FOREIGN KEY (document_id) REFERENCES documents(id) ON DELETE CASCADE;
alter table public.document_old_files add constraint document_old_files_document_id_fkey FOREIGN KEY (document_id) REFERENCES documents(id) ON DELETE CASCADE;
alter table public.document_shares add constraint document_shares_document_id_fkey FOREIGN KEY (document_id) REFERENCES documents(id) ON DELETE CASCADE;
alter table public.document_shares add constraint document_shares_group_id_fkey FOREIGN KEY (group_id) REFERENCES groups(id) ON DELETE CASCADE;
alter table public.documents add constraint documents_enclosure_of_fkey FOREIGN KEY (enclosure_of) REFERENCES documents(id) ON DELETE SET NULL;
alter table public.documents add constraint documents_uploaded_by_fkey FOREIGN KEY (uploaded_by) REFERENCES auth.users(id) ON DELETE SET NULL;
alter table public.file_shares add constraint file_shares_file_id_fkey FOREIGN KEY (file_id) REFERENCES files(id) ON DELETE CASCADE;
alter table public.file_shares add constraint file_shares_group_id_fkey FOREIGN KEY (group_id) REFERENCES groups(id) ON DELETE CASCADE;
alter table public.files add constraint files_uploaded_by_fkey FOREIGN KEY (uploaded_by) REFERENCES auth.users(id);
alter table public.inbox_logs add constraint inbox_logs_document_id_fkey FOREIGN KEY (document_id) REFERENCES documents(id) ON DELETE SET NULL;
alter table public.letter_actions add constraint letter_actions_document_id_fkey FOREIGN KEY (document_id) REFERENCES documents(id) ON DELETE CASCADE DEFERRABLE INITIALLY DEFERRED;
alter table public.letter_actions add constraint letter_actions_parent_id_fkey FOREIGN KEY (parent_id) REFERENCES letter_actions(id) ON DELETE SET NULL DEFERRABLE INITIALLY DEFERRED;
alter table public.letter_actions add constraint letter_actions_reply_document_id_fkey FOREIGN KEY (reply_document_id) REFERENCES documents(id) ON DELETE SET NULL DEFERRABLE INITIALLY DEFERRED;
alter table public.letter_deliveries add constraint letter_deliveries_document_id_fkey FOREIGN KEY (document_id) REFERENCES documents(id) ON DELETE CASCADE;
alter table public.letter_sources add constraint letter_sources_document_id_fkey FOREIGN KEY (document_id) REFERENCES documents(id) ON DELETE CASCADE;
alter table public.letters_to_sign add constraint letters_to_sign_document_id_fkey FOREIGN KEY (document_id) REFERENCES documents(id) ON DELETE CASCADE;
alter table public.letters_to_sign add constraint letters_to_sign_item_id_fkey FOREIGN KEY (item_id) REFERENCES letter_actions(id) ON DELETE SET NULL;
alter table public.profiles add constraint profiles_id_fkey FOREIGN KEY (id) REFERENCES auth.users(id) ON DELETE CASCADE;
alter table public.saved_letters add constraint saved_letters_document_id_fkey FOREIGN KEY (document_id) REFERENCES documents(id) ON DELETE SET NULL;
alter table public.saved_letters add constraint saved_letters_item_id_fkey FOREIGN KEY (item_id) REFERENCES letter_actions(id) ON DELETE SET NULL;
alter table public.user_groups add constraint user_groups_group_id_fkey FOREIGN KEY (group_id) REFERENCES groups(id) ON DELETE CASCADE;
alter table public.user_groups add constraint user_groups_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;
CREATE INDEX idx_actions_assignee_lower ON public.letter_actions USING btree (lower(assignee_email));
CREATE INDEX idx_actions_doc ON public.letter_actions USING btree (document_id);
CREATE INDEX idx_actions_root ON public.letter_actions USING btree (root_id);
CREATE INDEX idx_actions_status_due ON public.letter_actions USING btree (status, due_date);
CREATE INDEX idx_audit_logged_at ON public.audit_logs USING btree (logged_at DESC);
CREATE INDEX idx_category_requests_status ON public.category_requests USING btree (status, requested_at DESC);
CREATE INDEX idx_deleted_records_at ON public.deleted_records USING btree (deleted_at DESC);
CREATE INDEX idx_deliveries_doc ON public.letter_deliveries USING btree (document_id);
CREATE INDEX idx_deliveries_offices ON public.letter_deliveries USING gin (offices);
CREATE INDEX idx_despatch_office_year ON public.despatch_register USING btree (office, year, despatch_no DESC);
CREATE INDEX idx_diary_office_year ON public.diary_register USING btree (office, year, diary_no DESC);
CREATE INDEX idx_directory_entries_block ON public.directory_entries USING btree (block);
CREATE INDEX idx_directory_entries_udise ON public.directory_entries USING btree (udise_code);
CREATE INDEX idx_documents_category ON public.documents USING btree (category);
CREATE INDEX idx_documents_enclosure ON public.documents USING btree (enclosure_of);
CREATE INDEX idx_documents_intervention ON public.documents USING btree (intervention);
CREATE INDEX idx_documents_office ON public.documents USING btree (office);
CREATE INDEX idx_documents_staff_allowed ON public.documents USING gin (office_staff_allowed);
CREATE INDEX idx_documents_status_vis ON public.documents USING btree (status, visibility);
CREATE INDEX idx_documents_uploaded_at ON public.documents USING btree (uploaded_at DESC);
CREATE INDEX idx_old_files_doc ON public.document_old_files USING btree (document_id);
CREATE INDEX idx_school_groups_office ON public.school_groups USING btree (office) WHERE (deleted_at IS NULL);
CREATE INDEX idx_schools_block ON public.schools USING btree (block);
CREATE INDEX idx_schools_cluster ON public.schools USING btree (cluster);
CREATE INDEX idx_schools_udise ON public.schools USING btree (udise_code);
CREATE INDEX idx_staff_block ON public.staff USING btree (block);
CREATE INDEX idx_staff_email_lower ON public.staff USING btree (lower(email));
CREATE INDEX idx_staff_udise ON public.staff USING btree (udise);
CREATE INDEX idx_teachers_to_add_national_code ON public.teachers_to_add USING btree (national_code) WHERE (TRIM(BOTH FROM COALESCE(national_code, ''::text)) <> ''::text);
CREATE INDEX idx_teachers_to_add_udise ON public.teachers_to_add USING btree (udise_code);
CREATE UNIQUE INDEX uq_despatch_office_year_no ON public.despatch_register USING btree (upper(TRIM(BOTH FROM office)), year, lower(TRIM(BOTH FROM despatch_no))) WHERE (TRIM(BOTH FROM COALESCE(despatch_no, ''::text)) <> ''::text);
CREATE UNIQUE INDEX uq_diary_office_year_no ON public.diary_register USING btree (upper(COALESCE(NULLIF(TRIM(BOTH FROM office), ''::text), 'DIET'::text)), year, lower(TRIM(BOTH FROM diary_no))) WHERE (TRIM(BOTH FROM COALESCE(diary_no, ''::text)) <> ''::text);
CREATE OR REPLACE FUNCTION public._append_letter_step(p_history jsonb, p_what text, p_by text, p_note text DEFAULT ''::text, p_orders text DEFAULT ''::text, p_delay text DEFAULT ''::text, p_letters jsonb DEFAULT '[]'::jsonb, p_files jsonb DEFAULT '[]'::jsonb, p_linked jsonb DEFAULT '[]'::jsonb)
 RETURNS jsonb
 LANGUAGE sql
 IMMUTABLE
AS $function$
  select coalesce(p_history, '[]'::jsonb) || jsonb_build_array(jsonb_build_object(
    'what', p_what,
    'when', to_char(now() at time zone 'Asia/Kolkata', 'DD Mon YYYY HH24:MI'),
    'by', coalesce(p_by, ''),
    'note', coalesce(p_note, ''),
    'orders', coalesce(p_orders, ''),
    'delay', coalesce(p_delay, ''),
    'letters', coalesce(p_letters, '[]'::jsonb),
    'files', coalesce(p_files, '[]'::jsonb),
    'linked', coalesce(p_linked, '[]'::jsonb)
  ));
$function$;
CREATE OR REPLACE FUNCTION public._audit(p_actor text, p_action text, p_target text, p_details text)
 RETURNS void
 LANGUAGE sql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  insert into public.audit_logs (actor, action, target_id, details)
  values (coalesce(p_actor, public.current_user_email()), p_action, p_target, p_details);
$function$;
CREATE OR REPLACE FUNCTION public._build_letter_trails(p_viewer_email text, p_is_admin boolean)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_email text := lower(trim(coalesce(p_viewer_email, '')));
  v_trails jsonb := '{}'::jsonb;
  v_uploads jsonb := '{}'::jsonb;
  v_my_heads text[] := public._user_head_offices(v_email);
begin
  -- Map each reply document ID that should stay nested inside its parent letter's action history
  select coalesce(jsonb_object_agg(rid::text, true), '{}'::jsonb)
  into v_uploads
  from (
    select unnest(coalesce(la.reply_document_ids, array[]::uuid[]) || case when la.reply_document_id is not null then array[la.reply_document_id] else array[]::uuid[] end) as rid
    from public.letter_actions la
    where la.assignee_type <> 'NewLetter'
  ) u
  where rid is not null;

  select coalesce(jsonb_object_agg(doc_id, items), '{}'::jsonb)
  into v_trails
  from (
    select
      la.document_id::text as doc_id,
      jsonb_agg(jsonb_build_object(
        'id', la.id::text,
        'coordinator', coalesce(nullif(la.assignee_name, ''), la.assignee_email, ''),
        'email', lower(trim(coalesce(la.assignee_email, ''))),
        'status', la.status,
        'assigned', la.status in ('Assigned', 'Returned', 'Not my subject'),
        'due', public._fmt_ist_date(la.due_date),
        'overdue', la.status in ('Assigned', 'Returned') and la.due_date is not null and now() > la.due_date,
        'canReassign', la.status in ('Assigned', 'Returned', 'Not my subject') and (
          p_is_admin
          or lower(trim(coalesce(la.assigned_by, ''))) = v_email
          or (coalesce(la.assignee_type, '') = 'SchoolStaff' and coalesce(nullif(public.udise_key(la.udise_code), ''), '') <> '' and ('SCHOOL:' || public.udise_key(la.udise_code)) = any(v_my_heads))
          or (coalesce(la.block, '') <> '' and ('BPO:' || la.block = any(v_my_heads) or 'BEEO:' || la.block = any(v_my_heads)))
        ),
        'awaits', coalesce((
          select lts.document_id::text from public.letters_to_sign lts
          where lts.item_id = la.id and lts.signed_at is null
          order by lts.recorded_at desc limit 1
        ), ''),
        'toIssue', coalesce((
          select jsonb_agg(jsonb_build_object('docId', dr.document_id::text, 'issueBy', public._fmt_ist_date(dr.issue_by), 'late', dr.issue_by is not null and now() > dr.issue_by))
          from public.despatch_register dr
          where dr.item_id = la.id and dr.issued_at is null
        ), '[]'::jsonb),
        'steps', coalesce(la.history, '[]'::jsonb)
      ) order by la.assigned_at desc) as items
    from public.letter_actions la
    where la.document_id is not null
      and (
        p_is_admin
        or public.is_role_manager()
        or lower(trim(coalesce(la.assignee_email, ''))) = v_email
        or lower(trim(coalesce(la.assigned_by, ''))) = v_email
        or exists (
          select 1 from public.documents d
          where d.id = la.document_id
            and coalesce(nullif(trim(d.office), ''), 'DIET') = any(v_my_heads)
        )
      )
    group by la.document_id
  ) t;

  return jsonb_build_object('trails', v_trails, 'uploads', v_uploads);
end;
$function$;
CREATE OR REPLACE FUNCTION public._despatch_row_json(dr despatch_register)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_doc public.documents%rowtype;
  v_lts public.letters_to_sign%rowtype;
  v_unsigned jsonb := null;
  v_soft_url text := '';
  v_signed_url text := '';
  v_main_url text := '';
  v_soft_mode text := 'none';
begin
  if dr.document_id is not null then
    select * into v_doc from public.documents where id = dr.document_id;
    if v_doc.id is not null and not coalesce(v_doc.is_unsigned, false) then
      v_main_url := 'https://drive.google.com/file/d/' || v_doc.id::text || '/view';
    end if;
    if v_doc.id is not null and lower(coalesce(v_doc.mime_type, '')) = 'application/pdf' then
      v_soft_mode := 'stamp';
    end if;
    select * into v_lts from public.letters_to_sign where document_id = v_doc.id and signed_at is null limit 1;
    if v_lts.id is not null then
      v_unsigned := jsonb_build_object(
        'docId', v_doc.id::text,
        'title', coalesce(v_doc.title, dr.subject, ''),
        'to', coalesce(v_doc.addressed_to, dr.addressed_to, ''),
        'prefix', coalesce(v_lts.number_prefix, ''),
        'number', coalesce(v_lts.typed_number, ''),
        'dated', public._fmt_ist_date(coalesce(v_doc.issue_date, v_lts.recorded_at)),
        'datedIso', to_char(coalesce(v_doc.issue_date, v_lts.recorded_at) at time zone 'Asia/Kolkata', 'YYYY-MM-DD'),
        'upload', coalesce((v_lts.answers->>'upload')::boolean, false),
        'own', coalesce(v_lts.source, '') = 'plain'
      );
    end if;
  end if;

  if coalesce(dr.soft_copy_r2_key, '') <> '' or coalesce(dr.legacy_soft_copy_file_id, '') <> '' then
    v_soft_url := 'https://drive.google.com/file/d/drsoft_' || dr.id::text || '/view';
  end if;
  if coalesce(dr.signed_r2_key, '') <> '' or coalesce(dr.legacy_signed_file_id, '') <> '' then
    v_signed_url := 'https://drive.google.com/file/d/drsigned_' || dr.id::text || '/view';
  end if;

  return jsonb_build_object(
    'id', dr.id::text,
    'docId', coalesce(dr.document_id::text, ''),
    'no', coalesce(dr.despatch_no, ''),
    'office', public._office_label_full(dr.office),
    'officeKey', dr.office,
    'title', coalesce(dr.subject, v_doc.title, ''),
    'to', coalesce(dr.addressed_to, v_doc.addressed_to, ''),
    'reference', coalesce(dr.reference_no, v_doc.reference_number, ''),
    'priority', coalesce(nullif(dr.priority, ''), 'Ordinary'),
    'allotted', public._fmt_ist_date(dr.allotted_at),
    'approvedBy', coalesce(dr.approved_by, ''),
    'issueBy', public._fmt_ist_date(dr.issue_by),
    'issued', public._fmt_ist_date(dr.issued_at),
    'mode', coalesce(dr.mode, ''),
    'late', dr.issued_at is null and dr.issue_by is not null and now() > dr.issue_by,
    'signed', coalesce(dr.signed_r2_key, '') <> '' or coalesce(dr.legacy_signed_file_id, '') <> '',
    'soft', v_soft_mode,
    'url', v_main_url,
    'softUrl', v_soft_url,
    'signedUrl', v_signed_url,
    'unsigned', v_unsigned
  );
end;
$function$;
CREATE OR REPLACE FUNCTION public._diary_row_json(dy diary_register)
 RETURNS jsonb
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select jsonb_build_object(
    'id', dy.id::text,
    'docId', coalesce(dy.document_id::text, ''),
    'no', coalesce(dy.diary_no, ''),
    'register', coalesce(nullif(dy.register, ''), 'General'),
    'office', coalesce(nullif(dy.office, ''), 'DIET'),
    'receivedOn', public._fmt_ist_date(dy.received_on),
    'mode', coalesce(dy.mode, ''),
    'serial', coalesce(dy.serial_no, ''),
    'letterNo', coalesce(dy.letter_no, ''),
    'dated', public._fmt_ist_date(dy.letter_dated),
    'from', coalesce(dy.from_office, ''),
    'subject', coalesce(dy.subject, ''),
    'markedTo', coalesce(dy.marked_to, '')
  );
$function$;
CREATE OR REPLACE FUNCTION public._doc_admin_json(d documents)
 RETURNS jsonb
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select jsonb_build_object(
    'id', d.id::text,
    'serial', coalesce(d.serial_no, ''),
    'title', coalesce(d.title, ''),
    'category', coalesce(d.category, ''),
    'referenceNumber', coalesce(d.reference_number, ''),
    'issueDate', case when d.issue_date is not null then to_char(d.issue_date at time zone 'Asia/Kolkata', 'DD-MM-YYYY') else '' end,
    'issueDateIso', case when d.issue_date is not null then to_char(d.issue_date at time zone 'Asia/Kolkata', 'YYYY-MM-DD') else '' end,
    'description', coalesce(d.description, ''),
    'fileName', coalesce(d.file_name, ''),
    'mimeType', coalesce(d.mime_type, 'application/octet-stream'),
    'visibility', coalesce(nullif(trim(d.visibility), ''), 'Private'),
    'status', coalesce(nullif(trim(d.status), ''), 'Draft'),
    'alternateUrl', coalesce(d.alternate_link, ''),
    'visibleFrom', case when d.visible_from is not null then to_char(d.visible_from at time zone 'Asia/Kolkata', 'DD Mon YYYY HH24:MI') else '' end,
    'visibleUntil', case when d.visible_until is not null then to_char(d.visible_until at time zone 'Asia/Kolkata', 'DD Mon YYYY HH24:MI') else '' end,
    'visibleFromInput', case when d.visible_from is not null then to_char(d.visible_from at time zone 'Asia/Kolkata', 'YYYY-MM-DD"T"HH24:MI') else '' end,
    'visibleUntilInput', case when d.visible_until is not null then to_char(d.visible_until at time zone 'Asia/Kolkata', 'YYYY-MM-DD"T"HH24:MI') else '' end,
    'windowState', public._window_state(d.visible_from, d.visible_until),
    'needsReview', coalesce(d.needs_review, false),
    'addressedTo', coalesce(d.addressed_to, ''),
    'sender', coalesce(d.sender, ''),
    'intervention', coalesce(d.intervention, ''),
    'coordinator', coalesce(d.coordinator, ''),
    'coordinatorDesignation', coalesce(d.coordinator_designation, ''),
    'coordinatorPhone', coalesce(d.coordinator_phone, ''),
    'coordinatorEmail', coalesce(d.coordinator_email, ''),
    'audience', coalesce(to_jsonb(public.parse_csv_list(d.audience)), '[]'::jsonb),
    'office', coalesce(nullif(trim(d.office), ''), 'DIET'),
    'officeName', public._office_label(coalesce(nullif(trim(d.office), ''), 'DIET')),
    'officeTo', array_to_string(coalesce(d.office_staff_allowed, array[]::text[]), ','),
    'enclosureOf', coalesce(d.enclosure_of::text, ''),
    'unsigned', coalesce(d.is_unsigned, false),
    'waiting', public.is_waiting_document(d.id),
    'uploadedBy', coalesce(d.uploaded_by_email, ''),
    'uploadedByName', coalesce(
      (select nullif(trim(s.name), '') from public.staff s where lower(trim(s.email)) = lower(trim(coalesce(d.uploaded_by_email, ''))) limit 1),
      coalesce(d.uploaded_by_email, '')
    ),
    'uploadedAt', to_char(d.uploaded_at at time zone 'Asia/Kolkata', 'DD Mon YYYY HH24:MI'),
    'uploadedAtIso', to_char(d.uploaded_at at time zone 'Asia/Kolkata', 'YYYY-MM-DD'),
    'viewUrl', 'https://drive.google.com/file/d/' || d.id::text || '/view',
    'downloadUrl', 'https://drive.google.com/uc?export=download&id=' || d.id::text
  );
$function$;
CREATE OR REPLACE FUNCTION public._doc_delivered_to_user(p_doc_id uuid, p_email text)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select exists (
    select 1
    from public.letter_deliveries ld
    where ld.document_id = p_doc_id
      and ld.offices && public._user_office_keys(p_email)
  );
$function$;
CREATE OR REPLACE FUNCTION public._doc_linked_to_user_action(p_doc_id uuid, p_email text)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select exists (
    select 1
    from public.letter_actions la
    where (
      la.document_id = p_doc_id
      or la.reply_document_id = p_doc_id
      or p_doc_id = any(coalesce(la.reply_document_ids, array[]::uuid[]))
    )
    and (
      lower(trim(coalesce(la.assignee_email, ''))) = lower(trim(coalesce(p_email, '')))
      or lower(trim(coalesce(la.assigned_by, ''))) = lower(trim(coalesce(p_email, '')))
    )
  );
$function$;
CREATE OR REPLACE FUNCTION public._fmt_ist_date(p_ts timestamp with time zone)
 RETURNS text
 LANGUAGE sql
 IMMUTABLE
AS $function$
  select case when p_ts is null then '' else to_char(p_ts at time zone 'Asia/Kolkata', 'DD Mon YYYY') end;
$function$;
CREATE OR REPLACE FUNCTION public._is_office_clerk(p_email text, p_office text)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select exists (
    select 1
    from public.staff s
    where lower(trim(s.email)) = lower(trim(coalesce(p_email, '')))
      and lower(trim(s.email)) not like 'no-email:%'
      and (
        lower(coalesce(s.designation, '')) like '%diary%'
        or lower(coalesce(s.designation, '')) like '%despatch%'
        or lower(coalesce(s.designation, '')) like '%dispatch%'
        or lower(coalesce(s.designation, '')) like '%clerk%'
        or lower(coalesce(s.designation, '')) like '%joa%'
      )
      and (
        (p_office = 'DIET' and coalesce(s.group_name, '') = 'DIET')
        or (p_office <> 'DIET' and p_office = any(public._user_office_keys(p_email)))
      )
  );
$function$;
CREATE OR REPLACE FUNCTION public._issue_due_at(p_priority text, p_base timestamp with time zone DEFAULT now())
 RETURNS timestamp with time zone
 LANGUAGE sql
 IMMUTABLE
AS $function$
  select case
    when p_priority in ('Most Immediate', 'Immediate') then date_trunc('day', p_base at time zone 'Asia/Kolkata') at time zone 'Asia/Kolkata' + interval '17 hours'
    when p_priority = 'Urgent' then (date_trunc('day', p_base at time zone 'Asia/Kolkata') + interval '1 day 17 hours') at time zone 'Asia/Kolkata'
    else (date_trunc('day', p_base at time zone 'Asia/Kolkata') + interval '3 days 17 hours') at time zone 'Asia/Kolkata'
  end;
$function$;
CREATE OR REPLACE FUNCTION public._letter_item_json(la letter_actions, p_email text, p_is_admin boolean, p_is_mgr boolean, p_is_clerk boolean)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_email text := lower(trim(coalesce(p_email, '')));
  v_doc public.documents%rowtype;
  v_mine boolean := lower(trim(coalesce(la.assignee_email, ''))) = v_email;
  v_by_me boolean := lower(trim(coalesce(la.assigned_by, ''))) = v_email;
  v_is_school boolean := coalesce(la.assignee_type, '') in ('SchoolStaff', 'OfficeStaff');
  v_awaits text := '';
  v_diary jsonb := null;
  v_desp jsonb := '[]'::jsonb;
  v_encls jsonb := '[]'::jsonb;
  v_missing jsonb := null;
  v_can_review boolean := false;
  v_can_reassign boolean := false;
  v_charge text := '';
  v_head_offices text[] := public._user_head_offices(v_email);
begin
  if la.document_id is not null then
    select * into v_doc from public.documents where id = la.document_id;
  end if;

  if v_doc.id is not null and coalesce(v_doc.office, 'DIET') <> 'DIET' then
    v_charge := public._office_label_full(v_doc.office);
  end if;

  select coalesce(lts.document_id::text, '') into v_awaits
  from public.letters_to_sign lts
  where lts.item_id = la.id and lts.signed_at is null
  order by lts.recorded_at desc limit 1;

  select public._diary_row_json(dy) into v_diary
  from public.diary_register dy
  where (dy.item_id = la.id or (dy.document_id = la.document_id and dy.office = coalesce(nullif(trim(v_doc.office), ''), 'DIET')))
  order by dy.entered_at desc limit 1;

  if v_diary is not null then
    v_diary := v_diary || jsonb_build_object(
      'canNumber', p_is_admin or p_is_mgr or p_is_clerk or public._is_office_clerk(v_email, v_diary->>'office') or (v_diary->>'office' = any(v_head_offices))
    );
  end if;

  select coalesce(jsonb_agg(public._despatch_row_json(dr) order by dr.allotted_at desc), '[]'::jsonb)
  into v_desp
  from public.despatch_register dr
  where dr.item_id = la.id or (la.assignee_type = 'NewLetter' and dr.document_id = la.document_id);

  if v_doc.id is not null then
    select coalesce(jsonb_agg(jsonb_build_object(
      'id', e.id::text,
      'no', 'E' || e.rn::text,
      'title', coalesce(e.title, e.file_name, 'Enclosure'),
      'url', 'https://drive.google.com/file/d/' || e.id::text || '/view',
      'visibility', coalesce(nullif(trim(e.visibility), ''), 'Private')
    ) order by e.rn), '[]'::jsonb)
    into v_encls
    from (
      select e2.*, row_number() over (order by e2.uploaded_at asc, e2.id asc) as rn
      from public.documents e2
      where e2.enclosure_of = v_doc.id
    ) e;
  end if;

  if coalesce(la.receipt_issue, '') like '%Enclosure missing%' and v_doc.id is not null then
    v_missing := jsonb_build_object(
      'from', public._staff_name(v_doc.uploaded_by_email),
      'to', lower(trim(coalesce(v_doc.uploaded_by_email, ''))),
      'who', coalesce(nullif(la.assignee_name, ''), la.assignee_email, ''),
      'on', public._fmt_ist_date(la.action_at),
      'note', trim(regexp_replace(la.receipt_issue, '^.*Enclosure missing[:\s]*', ''))
    );
  end if;

  v_can_review := (la.status = 'Action taken' or (la.assignee_type = 'NewLetter' and la.status = 'Assigned'))
    and (p_is_admin or v_by_me or (la.assignee_type = 'NewLetter' and v_mine) or (not v_is_school and p_is_mgr));

  v_can_reassign := la.status in ('Assigned', 'Returned', 'Not my subject')
    and (p_is_admin or v_by_me or (not v_is_school and p_is_mgr) or (v_is_school and coalesce(nullif(trim(v_doc.office), ''), '') = any(v_head_offices)));

  return jsonb_build_object(
    'id', la.id::text,
    'docId', coalesce(la.document_id::text, ''),
    'title', coalesce(v_doc.title, ''),
    'reference', coalesce(v_doc.reference_number, ''),
    'category', coalesce(v_doc.category, ''),
    'sender', coalesce(v_doc.sender, ''),
    'addressedTo', coalesce(v_doc.addressed_to, ''),
    'intervention', coalesce(v_doc.intervention, ''),
    'coordinator', coalesce(v_doc.coordinator, ''),
    'description', coalesce(v_doc.description, ''),
    'dated', public._fmt_ist_date(v_doc.issue_date),
    'issueDateIso', case when v_doc.issue_date is not null then to_char(v_doc.issue_date at time zone 'Asia/Kolkata', 'YYYY-MM-DD') else '' end,
    'uploadedAt', case when v_doc.uploaded_at is not null then to_char(v_doc.uploaded_at at time zone 'Asia/Kolkata', 'DD Mon YYYY HH24:MI') else '' end,
    'uploadedAtIso', case when v_doc.uploaded_at is not null then to_char(v_doc.uploaded_at at time zone 'Asia/Kolkata', 'YYYY-MM-DD') else '' end,
    'uploadedBy', public._staff_name(v_doc.uploaded_by_email),
    'uploaderEmail', coalesce(v_doc.uploaded_by_email, ''),
    'serial', coalesce(v_doc.serial_no, ''),
    'allUsers', coalesce(v_doc.visibility, 'Private') = 'All users',
    'ownDoc', lower(trim(coalesce(v_doc.uploaded_by_email, ''))) = v_email,
    'docUrl', case when v_doc.id is not null and not coalesce(v_doc.is_unsigned, false) then 'https://drive.google.com/file/d/' || v_doc.id::text || '/view' else '' end,
    'assigneeEmail', lower(trim(coalesce(la.assignee_email, ''))),
    'assigneeName', coalesce(nullif(la.assignee_name, ''), la.assignee_email, ''),
    'assignedBy', public._staff_name(la.assigned_by),
    'assignedAt', public._fmt_ist_date(la.assigned_at),
    'due', public._fmt_ist_date(la.due_date),
    'dueIso', case when la.due_date is not null then to_char(la.due_date at time zone 'Asia/Kolkata', 'YYYY-MM-DD') else '' end,
    'overdue', la.status in ('Assigned', 'Returned') and la.due_date is not null and now() > la.due_date,
    'status', la.status,
    'priority', coalesce(nullif(la.priority, ''), 'Ordinary'),
    'reviewComment', coalesce(la.review_comment, ''),
    'receiptIssue', coalesce(la.receipt_issue, ''),
    'awaits', coalesce(v_awaits, ''),
    'unsigned', coalesce(v_doc.is_unsigned, false),
    'mine', v_mine,
    'canAct', v_mine and la.status in ('Assigned', 'Returned'),
    'canReview', v_can_review,
    'canRemark', la.status = 'Not my subject' and v_can_reassign,
    'canReassign', v_can_reassign,
    'isNew', coalesce(la.assignee_type, '') = 'NewLetter',
    'isSchool', v_is_school,
    'noReview', v_is_school,
    'charge', v_charge,
    'diary', v_diary,
    'despatch', v_desp,
    'enclosures', v_encls,
    'missing', v_missing,
    'history', coalesce(la.history, '[]'::jsonb)
  );
end;
$function$;
CREATE OR REPLACE FUNCTION public._next_doc_serial()
 RETURNS text
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_next int;
begin
  perform pg_advisory_xact_lock(hashtext('edak_doc_serial'));
  select coalesce(max(nullif(regexp_replace(coalesce(serial_no, ''), '\D', '', 'g'), '')::int), 0) + 1
    into v_next
  from public.documents;
  return v_next::text;
end;
$function$;
CREATE OR REPLACE FUNCTION public._office_label(p_office text)
 RETURNS text
 LANGUAGE sql
 IMMUTABLE
 SET search_path TO 'public'
AS $function$
  select case
    when coalesce(trim(p_office), '') = '' then ''
    when upper(trim(p_office)) = 'DIET' then 'DIET Chamba'
    when p_office like 'BPO:%' then 'BPO office, ' || substr(p_office, 5) || ' block'
    when p_office like 'BEEO:%' then 'BEEO office, ' || substr(p_office, 6) || ' block'
    when p_office like 'SCHOOL:%' then 'School ' || substr(p_office, 8)
    else p_office
  end;
$function$;
CREATE OR REPLACE FUNCTION public._office_label_full(p_office text)
 RETURNS text
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_o text := trim(coalesce(p_office, ''));
  v_name text;
begin
  if v_o = '' then return ''; end if;
  if upper(v_o) = 'DIET' then return 'DIET Chamba'; end if;
  if v_o like 'SCHOOL:%' then
    select school_name into v_name from public.schools where public.udise_key(udise_code) = public.udise_key(substr(v_o, 8)) limit 1;
    if coalesce(v_name, '') <> '' then return v_name; end if;
  end if;
  return public._office_label(v_o);
end;
$function$;
CREATE OR REPLACE FUNCTION public._parse_ist_ts(p_raw text)
 RETURNS timestamp with time zone
 LANGUAGE plpgsql
 IMMUTABLE
 SET search_path TO 'public'
AS $function$
declare
  v_s text := trim(coalesce(p_raw, ''));
begin
  if v_s = '' then
    return null;
  end if;
  if v_s ~ '^\d{4}-\d{2}-\d{2}$' then
    return (v_s || ' 00:00:00')::timestamp at time zone 'Asia/Kolkata';
  end if;
  if v_s ~ '^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}(:\d{2})?$' then
    return replace(v_s, 'T', ' ')::timestamp at time zone 'Asia/Kolkata';
  end if;
  return v_s::timestamptz;
exception when others then
  return null;
end;
$function$;
CREATE OR REPLACE FUNCTION public._require_admin()
 RETURNS text
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_me text := public.current_user_email();
begin
  if not (public.is_admin() or public.is_role_manager()) then
    raise exception 'Only an Administrator can do this.';
  end if;
  return v_me;
end;
$function$;
CREATE OR REPLACE FUNCTION public._resolve_delivery_offices(p_lines jsonb, p_caller_office text)
 RETURNS text[]
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_line text;
  v_low text;
  v_blk text;
  v_kind text;
  v_gname text;
  v_cluster_ref text;
  v_cluster_udise text;
  v_out text[] := array[]::text[];
  v_u text;
  v_except_part text;
  v_except_names text[];
  v_bpo_name text;
begin
  for v_line in select trim(x) from jsonb_array_elements_text(case when jsonb_typeof(p_lines) = 'array' then p_lines else '[]'::jsonb end) as x loop
    if v_line = '' then continue; end if;
    v_except_part := '';
    if v_line ~* '\(except\s+[^)]+\)' then
      v_except_part := substring(v_line from '(?i)\(except\s+([^)]+)\)');
      v_line := trim(regexp_replace(v_line, '(?i)\s*\(except\s+[^)]+\)', '', 'g'));
    end if;
    v_line := trim(regexp_replace(v_line, '(?i)\s+for\s+n/a\s+please$', '', 'g'));
    v_low := lower(v_line);

    v_except_names := array[]::text[];
    if v_except_part <> '' then
      select coalesce(array_agg(lower(trim(x))), array[]::text[]) into v_except_names
      from unnest(string_to_array(v_except_part, ',')) x where trim(x) <> '';
    end if;

    -- 1. Saved school group: "Group: <name>"
    if v_low like 'group:%' then
      v_gname := trim(substr(v_line, 7));
      for v_u in
        select unnest(g.school_udises)
        from public.school_groups g
        where g.deleted_at is null and lower(trim(g.name)) = lower(v_gname)
          and (g.office = p_caller_office or p_caller_office = 'DIET')
      loop
        v_out := array_append(v_out, 'SCHOOL:' || public.udise_key(v_u));
      end loop;
      continue;
    end if;

    -- 2. All BPOs / specific BPO
    if v_low like 'all block project officer%' or v_low like 'all bpo%' then
      for v_bpo_name in select name from public.blocks loop
        v_out := array_append(v_out, 'BPO:' || v_bpo_name);
      end loop;
      continue;
    end if;
    if v_low like '%block project officer%' or v_low like 'bpo %' or v_low like 'bpo:%' then
      for v_bpo_name in select name from public.blocks where v_low like '%' || lower(name) || '%' loop
        v_out := array_append(v_out, 'BPO:' || v_bpo_name);
      end loop;
      continue;
    end if;

    -- 3. All BEEOs / specific BEEO
    if v_low like 'all block elementary education officer%' or v_low like 'all beeo%' then
      for v_bpo_name in select name from public.blocks loop
        v_out := array_append(v_out, 'BEEO:' || v_bpo_name);
      end loop;
      continue;
    end if;
    if v_low like '%block elementary education officer%' or v_low like 'beeo %' or v_low like 'beeo:%' then
      for v_bpo_name in select name from public.blocks where v_low like '%' || lower(name) || '%' loop
        v_out := array_append(v_out, 'BEEO:' || v_bpo_name);
      end loop;
      continue;
    end if;

    -- 4. Cluster: "All Heads of Schools in the Cluster <ref>, Education Block <blk>"
    if v_line ~* 'in the Cluster\s+' or v_line ~* '\sunder\s+' then
      v_cluster_ref := trim(substring(v_line from '(?i)(?:in the Cluster|under)\s+([^,]+),'));
      v_blk := public.canonical_block(coalesce(substring(v_line from '(?i)Education Block\s+(.+)$'), ''));
      select public.udise_key(s.udise_code) into v_cluster_udise
      from public.schools s
      where lower(trim(s.school_name)) = lower(v_cluster_ref)
        and (v_blk = '' or lower(trim(s.block)) = lower(v_blk))
      limit 1;
      if v_cluster_udise is not null then
        if v_line ~* 'in the Cluster' then
          v_out := array_append(v_out, 'SCHOOL:' || v_cluster_udise);
        end if;
        for v_u in
          select public.udise_key(s.udise_code)
          from public.schools s
          where public.udise_key(s.reports_to) = v_cluster_udise
            and not (lower(trim(s.school_name)) = any(v_except_names))
        loop
          v_out := array_append(v_out, 'SCHOOL:' || v_u);
        end loop;
      end if;
      continue;
    end if;

    -- 5. District or block groups of schools
    if v_line ~* '^All (Heads|Wardens) of ' then
      v_blk := public.canonical_block(coalesce(substring(v_line from '(?i)Education Block\s+(.+)$'), ''));
      v_kind := case
        when v_low like '%pm shri%' then 'PMSHRI'
        when v_low like '%cbse%' then 'CBSE'
        when v_low like '%schools with kgbv%' then 'KGBVSCHOOL'
        when v_low like '%kgbv%' then 'KGBV'
        when v_low like '%gms / cgps / gps%' then 'LOWER'
        when v_low like '% gsss%' then 'GSSS'
        when v_low like '% ghs%' then 'GHS'
        when v_low like '% gms%' then 'GMS'
        when v_low like '% cgps%' then 'CGPS'
        when v_low like '% gps%' then 'GPS'
        else 'ALL'
      end;
      for v_u in
        select public.udise_key(s.udise_code)
        from public.schools s
        where (v_blk = '' or lower(trim(coalesce(s.block, ''))) = lower(v_blk))
          and not (lower(trim(s.school_name)) = any(v_except_names))
          and (
            v_kind = 'ALL'
            or (v_kind = 'PMSHRI' and lower(coalesce(s.pm_shri, '')) = 'yes')
            or (v_kind = 'CBSE' and lower(coalesce(s.cbse, '')) = 'yes')
            or (v_kind in ('KGBVSCHOOL', 'KGBV') and lower(coalesce(s.kgbv_hostel, '')) = 'yes')
            or (v_kind = 'LOWER' and s.school_type in ('GMS', 'CGPS', 'GPS'))
            or s.school_type = v_kind
          )
      loop
        v_out := array_append(v_out, 'SCHOOL:' || v_u);
      end loop;
      continue;
    end if;

    -- 6. Single school ("School Name, Block")
    select public.udise_key(s.udise_code) into v_u
    from public.schools s
    where lower(trim(s.school_name)) = lower(trim(split_part(v_line, ',', 1)))
       or lower(trim(s.school_name || case when coalesce(s.block, '') <> '' then ', ' || s.block else '' end)) = v_low
    limit 1;
    if v_u is not null then
      v_out := array_append(v_out, 'SCHOOL:' || v_u);
    elsif v_low like '%diet%' then
      v_out := array_append(v_out, 'DIET');
    end if;
  end loop;

  return coalesce((select array_agg(distinct x) from unnest(v_out) x where x <> ''), array[]::text[]);
end;
$function$;
CREATE OR REPLACE FUNCTION public._split_interventions(v text)
 RETURNS text[]
 LANGUAGE sql
 IMMUTABLE
 SET search_path TO 'public'
AS $function$
  select coalesce(
    array(
      select trim(x)
      from unnest(regexp_split_to_array(coalesce(v, ''), '\s*[;\n]+\s*')) as x
      where trim(x) <> ''
    ),
    array[]::text[]
  );
$function$;
CREATE OR REPLACE FUNCTION public._staff_name(p_email text)
 RETURNS text
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select coalesce(
    (select nullif(trim(s.name), '') from public.staff s where lower(trim(s.email)) = lower(trim(coalesce(p_email, ''))) order by added_at asc limit 1),
    trim(coalesce(p_email, ''))
  );
$function$;
CREATE OR REPLACE FUNCTION public._sync_user_groups_for_email(p_email text, p_group text, p_role text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_email text := lower(trim(coalesce(p_email, '')));
  v_uid uuid;
  v_gid uuid;
  v_admin_gid uuid;
begin
  if v_email = '' or v_email like 'no-email:%' then
    return;
  end if;
  select id into v_uid from public.profiles where lower(trim(email)) = v_email limit 1;
  if v_uid is null then
    return;
  end if;

  -- Sync Administrator role with Admins group
  select id into v_admin_gid from public.groups where lower(trim(name)) = 'admins' limit 1;
  if v_admin_gid is null and trim(coalesce(p_role, '')) = 'Administrator' then
    insert into public.groups (name) values ('Admins')
    on conflict (name) do nothing;
    select id into v_admin_gid from public.groups where lower(trim(name)) = 'admins' limit 1;
  end if;
  if v_admin_gid is not null then
    if trim(coalesce(p_role, '')) = 'Administrator' then
      insert into public.user_groups (user_id, group_id)
      values (v_uid, v_admin_gid)
      on conflict (user_id, group_id) do nothing;
    else
      delete from public.user_groups where user_id = v_uid and group_id = v_admin_gid;
    end if;
  end if;

  -- Sync primary access group (ensure group exists if named)
  if trim(coalesce(p_group, '')) <> '' then
    insert into public.groups (name) values (trim(p_group))
    on conflict (name) do nothing;
    select id into v_gid from public.groups where name = trim(p_group) limit 1;
    if v_gid is not null then
      insert into public.user_groups (user_id, group_id)
      values (v_uid, v_gid)
      on conflict (user_id, group_id) do nothing;
    end if;
  end if;
end;
$function$;
CREATE OR REPLACE FUNCTION public._user_head_offices(p_email text)
 RETURNS text[]
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_email text := lower(trim(coalesce(p_email, '')));
  v_s public.staff%rowtype;
  v_out text[] := array[]::text[];
begin
  if v_email = '' or v_email like 'no-email:%' then
    return v_out;
  end if;
  select * into v_s from public.staff where lower(trim(email)) = v_email order by added_at asc limit 1;
  if v_s.id is null then
    return v_out;
  end if;
  if coalesce(trim(v_s.office_head_of), '') <> '' then
    v_out := array_append(v_out, trim(v_s.office_head_of));
  end if;
  if coalesce(trim(v_s.second_charge), '') <> '' and not (trim(v_s.second_charge) = any(v_out)) then
    v_out := array_append(v_out, trim(v_s.second_charge));
  end if;
  return v_out;
end;
$function$;
CREATE OR REPLACE FUNCTION public._user_office_keys(p_email text)
 RETURNS text[]
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_email text := lower(trim(coalesce(p_email, '')));
  v_s public.staff%rowtype;
  v_out text[] := array[]::text[];
  v_k text;
begin
  if v_email = '' or v_email like 'no-email:%' then
    return v_out;
  end if;
  select * into v_s from public.staff where lower(trim(email)) = v_email order by added_at asc limit 1;
  if v_s.id is null then
    return v_out;
  end if;
  v_k := coalesce(public.staff_office_key(v_s.role, v_s.group_name, v_s.block, v_s.udise), '');
  if v_k <> '' then v_out := array_append(v_out, v_k); end if;
  if coalesce(trim(v_s.office_head_of), '') <> '' and not (trim(v_s.office_head_of) = any(v_out)) then
    v_out := array_append(v_out, trim(v_s.office_head_of));
  end if;
  if coalesce(trim(v_s.second_charge), '') <> '' and not (trim(v_s.second_charge) = any(v_out)) then
    v_out := array_append(v_out, trim(v_s.second_charge));
  end if;
  return v_out;
end;
$function$;
CREATE OR REPLACE FUNCTION public._window_state(p_from timestamp with time zone, p_until timestamp with time zone)
 RETURNS text
 LANGUAGE sql
 STABLE
 SET search_path TO 'public'
AS $function$
  select case
    when p_from is null and p_until is null then 'none'
    when p_until is not null and now() > p_until then 'expired'
    when p_from is not null and now() < p_from then 'scheduled'
    else 'live'
  end;
$function$;
CREATE OR REPLACE FUNCTION public._window_text(p_from timestamp with time zone, p_until timestamp with time zone)
 RETURNS text
 LANGUAGE sql
 IMMUTABLE
 SET search_path TO 'public'
AS $function$
  select trim(concat_ws(' ',
    case when p_from is not null then 'from ' || to_char(p_from at time zone 'Asia/Kolkata', 'DD Mon YYYY HH24:MI') end,
    case when p_until is not null then 'until ' || to_char(p_until at time zone 'Asia/Kolkata', 'DD Mon YYYY HH24:MI') end
  ));
$function$;
CREATE OR REPLACE FUNCTION public.add_school_staff(p_email text, p_name text, p_designation text, p_mobile text, p_interventions text[] DEFAULT '{}'::text[])
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  h record;
  v_email text := lower(trim(coalesce(p_email, '')));
  v_name text := left(trim(coalesce(p_name, '')), 120);
  v_desig text := left(trim(coalesce(p_designation, '')), 150);
  v_mob text := public.mobile_key(p_mobile);
  v_count integer;
  v_iv_raw text;
  v_iv_hit text;
  v_iv_clean text[] := '{}';
  v_new_id uuid;
begin
  select * into h from public.current_staff_head_info();
  if not found then
    raise exception 'Only the head of a school, BPO office or BEEO office can do this.';
  end if;
  if not public.is_valid_email(v_email) then
    raise exception 'Enter a valid email ID (for example name@gmail.com).';
  end if;
  if v_email = public.current_user_email() then
    raise exception 'This is your own email ID.';
  end if;
  if exists (select 1 from public.staff s where lower(trim(s.email)) = v_email) then
    raise exception '% is already in the website Staff list. Ask the DIET Administrator if it needs changing.', v_email;
  end if;
  if v_name = '' then raise exception 'Enter the person''s name.'; end if;
  if v_desig = '' then raise exception 'Enter the person''s designation.'; end if;
  if v_mob = '' or v_mob !~ '^[6-9][0-9]{9}$' then
    raise exception 'Enter a 10-digit WhatsApp number (for example 9876543210).';
  end if;

  if public.is_head_designation(h.grp, v_desig)
     or (h.udise <> '' and v_desig ~* '\y(principal|head[[:space:]]*-?[[:space:]]*(master|mistress|teacher)|in-?[[:space:]]?charge|hm|cht)\y'
         and v_desig !~* '\y(vice|deputy|asst|assistant)\y') then
    raise exception '"%" is the designation of a head. Only the DIET Administrator can add a head.', v_desig;
  end if;

  select count(*) into v_count
  from public.staff s
  where trim(coalesce(s.role, '')) = ''
    and trim(coalesce(s.group_name, '')) <> 'KGBV Wardens'
    and (
      (h.udise <> '' and public.udise_key(s.udise) = h.udise)
      or public.staff_office_key(s.role, s.group_name, s.block, s.udise) = any(h.offices)
    );
  if v_count >= 150 then
    raise exception 'Your % already has 150 people in the list. Please ask the DIET Administrator.', h.word;
  end if;

  foreach v_iv_raw in array coalesce(p_interventions, '{}') loop
    if trim(coalesce(v_iv_raw, '')) = '' then continue; end if;
    select i.name into v_iv_hit
    from public.interventions i
    where lower(trim(i.name)) = lower(trim(v_iv_raw))
      and i.name !~* '(diary|despatch|dispatch)'
    limit 1;
    if v_iv_hit is null then
      raise exception 'There is no intervention called "%" available for your %.', v_iv_raw, h.word;
    end if;
    if not (v_iv_hit = any(v_iv_clean)) then
      v_iv_clean := array_append(v_iv_clean, v_iv_hit);
    end if;
  end loop;

  insert into public.staff (
    email, role, added_at, name, group_name, source, block,
    designation, mobile, school, udise, school_interventions
  ) values (
    v_email, '', now(), v_name, h.grp, h.src, h.blk,
    v_desig, v_mob, h.school, h.udise, array_to_string(v_iv_clean, ' | ')
  ) returning id into v_new_id;

  insert into public.audit_logs (actor, action, target_id, details)
  values (public.current_user_email(), 'ADD_SCHOOL_STAFF', v_email,
          coalesce(nullif(h.udise, ''), h.office) || ' | ' || array_to_string(v_iv_clean, ' | '));

  return jsonb_build_object(
    'id', v_new_id,
    'message', v_name || ' was added to your ' || h.word || '. You can choose them in Assign.'
  );
end;
$function$;
CREATE OR REPLACE FUNCTION public.admin_add_category(p_name text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_actor text := public._require_admin();
  v_name text := trim(coalesce(p_name, ''));
begin
  if v_name = '' then raise exception 'Enter a category name.'; end if;
  if exists (select 1 from public.categories where lower(trim(name)) = lower(v_name)) then
    raise exception 'Category "%" already exists.', v_name;
  end if;
  insert into public.categories (name) values (v_name);
  perform public._audit(v_actor, 'add_category', v_name, '');
  return jsonb_build_object('message', 'Category "' || v_name || '" added.');
end;
$function$;
CREATE OR REPLACE FUNCTION public.admin_add_person(p_email text, p_group text, p_name text, p_block text DEFAULT ''::text, p_meta jsonb DEFAULT '{}'::jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_actor text := public._require_admin();
  v_email text := lower(trim(coalesce(p_email, '')));
  v_grp text := trim(coalesce(p_group, ''));
  v_role text := '';
  v_group_name text := '';
  v_blk text := public.canonical_block(coalesce(p_block, ''));
  v_name text := trim(coalesce(p_name, ''));
  v_desig text := trim(coalesce(p_meta->>'designation', ''));
  v_mobile text := public.mobile_key(coalesce(p_meta->>'mobile', ''));
  v_school text := trim(coalesce(p_meta->>'school', ''));
  v_udise text := public.udise_key(coalesce(p_meta->>'udise', ''));
  v_existing_id uuid;
  v_head_office text := '';
begin
  if not public.is_valid_email(v_email) then
    raise exception 'Enter a valid email address.';
  end if;
  if v_name = '' then
    raise exception 'Enter the person''s name.';
  end if;
  if v_grp in ('Uploader', 'Publisher', 'Administrator') then
    v_role := v_grp;
    v_group_name := 'DIET';
  else
    v_group_name := v_grp;
  end if;
  if v_group_name in ('DEOs', 'BPOs', 'BEEOs') and v_blk = '' then
    raise exception 'Choose the block for %.', v_group_name;
  end if;
  if v_group_name in ('GSSS', 'GHS', 'GMS', 'CGPS', 'GPS', 'KGBV Wardens') and v_udise = '' then
    raise exception 'Enter the school''s 11-digit UDISE code.';
  end if;

  if v_school = '' and v_udise <> '' then
    select school_name, coalesce(nullif(v_blk, ''), block)
      into v_school, v_blk
    from public.schools
    where public.udise_key(udise_code) = v_udise
    limit 1;
  end if;

  if public.is_head_designation(v_group_name, v_desig) then
    v_head_office := coalesce(public.staff_office_key(v_role, v_group_name, v_blk, v_udise), '');
  end if;

  select id into v_existing_id from public.staff where lower(trim(email)) = v_email order by added_at asc limit 1;
  if v_existing_id is not null then
    update public.staff set
      name = v_name,
      role = case when v_role <> '' then v_role else role end,
      group_name = case when v_group_name <> '' then v_group_name else group_name end,
      block = coalesce(nullif(v_blk, ''), block),
      designation = coalesce(nullif(v_desig, ''), designation),
      mobile = coalesce(nullif(v_mobile, ''), mobile),
      school = coalesce(nullif(v_school, ''), school),
      udise = coalesce(nullif(v_udise, ''), udise),
      office_head_of = case when v_head_office <> '' then v_head_office else office_head_of end
    where id = v_existing_id;
  else
    insert into public.staff (email, role, group_name, name, block, designation, mobile, school, udise, source, office_head_of)
    values (v_email, v_role, v_group_name, v_name, v_blk, v_desig, v_mobile, v_school, v_udise, 'Admin', v_head_office);
  end if;

  perform public._sync_user_groups_for_email(v_email, v_group_name, v_role);
  perform public._audit(v_actor, 'add_person', v_email, v_name || ' (' || coalesce(nullif(v_role, ''), nullif(v_group_name, ''), 'contact') || ')');
  return jsonb_build_object('message', v_name || ' saved.');
end;
$function$;
CREATE OR REPLACE FUNCTION public.admin_apply_schools_batch(p_rows jsonb, p_sync_heads boolean DEFAULT false)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_actor text := public._require_admin();
  r jsonb;
  v_udise text;
  v_existing public.schools%rowtype;
  v_added int := 0;
  v_changed int := 0;
  v_same int := 0;
  v_type text;
  v_name text;
  v_block text;
  v_cluster text;
  v_reports_to text;
  v_head text;
  v_desig text;
  v_mobile text;
  v_email text;
  v_school_email text;
  v_pmshri text;
  v_cbse text;
  v_kgbv text;
  v_kgbv_name text;
  v_warden text;
  v_warden_mobile text;
  v_warden_email text;
  v_bpo text;
  v_staff_email text;
  v_sid uuid;
  v_marks text;
  v_office text;
  v_charge text;
begin
  for r in select * from jsonb_array_elements(coalesce(p_rows, '[]'::jsonb)) loop
    v_udise := public.udise_key(coalesce(r->>'udise', ''));
    v_name := trim(coalesce(r->>'school_name', ''));
    if v_udise = '' or v_name = '' then continue; end if;

    v_type := trim(coalesce(r->>'school_type', ''));
    v_block := public.canonical_block(coalesce(r->>'block', ''));
    v_cluster := trim(coalesce(r->>'cluster', ''));
    v_reports_to := case when r ? 'reports_to' then public.udise_key(coalesce(r->>'reports_to', '')) else null end;
    v_head := trim(coalesce(r->>'head_name', ''));
    v_desig := trim(coalesce(r->>'designation', ''));
    v_mobile := public.mobile_key(coalesce(r->>'whatsapp_number', ''));
    v_email := lower(trim(coalesce(r->>'email', '')));
    v_school_email := lower(trim(coalesce(r->>'school_email', '')));
    v_pmshri := nullif(trim(coalesce(r->>'pm_shri', '')), '');
    v_cbse := nullif(trim(coalesce(r->>'cbse', '')), '');
    v_kgbv := coalesce(nullif(trim(r->>'kgbv_hostel'), ''), '');
    v_kgbv_name := trim(coalesce(r->>'kgbv_name', ''));
    v_warden := trim(coalesce(r->>'warden_name', ''));
    v_warden_mobile := public.mobile_key(coalesce(r->>'warden_whatsapp', ''));
    v_warden_email := lower(trim(coalesce(r->>'warden_email', '')));
    v_bpo := lower(trim(coalesce(r->>'bpo', '')));

    select * into v_existing from public.schools where public.udise_key(udise_code) = v_udise limit 1;
    if v_existing.id is null then
      insert into public.schools (
        block, cluster, school_type, school_name, udise_code, reports_to,
        head_name, designation, whatsapp_number, email, school_email,
        pm_shri, cbse, kgbv_hostel, warden_name, warden_whatsapp, warden_email
      ) values (
        v_block, v_cluster, v_type, v_name, v_udise, coalesce(v_reports_to, ''),
        v_head, v_desig, v_mobile, v_email, v_school_email,
        coalesce(v_pmshri, 'No'), coalesce(v_cbse, 'No'), coalesce(nullif(v_kgbv, ''), 'No'), v_warden, v_warden_mobile, v_warden_email
      );
      v_added := v_added + 1;
    else
      if coalesce(v_existing.school_name, '') = v_name
         and coalesce(v_existing.block, '') = coalesce(nullif(v_block, ''), coalesce(v_existing.block, ''))
         and coalesce(v_existing.school_type, '') = coalesce(nullif(v_type, ''), coalesce(v_existing.school_type, ''))
         and coalesce(v_existing.cluster, '') = coalesce(nullif(v_cluster, ''), coalesce(v_existing.cluster, ''))
and (v_reports_to is null or coalesce(v_existing.reports_to, '') = v_reports_to)

         and coalesce(v_existing.head_name, '') = coalesce(nullif(v_head, ''), coalesce(v_existing.head_name, ''))
         and coalesce(v_existing.designation, '') = coalesce(nullif(v_desig, ''), coalesce(v_existing.designation, ''))
         and coalesce(v_existing.whatsapp_number, '') = coalesce(nullif(v_mobile, ''), coalesce(v_existing.whatsapp_number, ''))
         and coalesce(v_existing.email, '') = coalesce(nullif(v_email, ''), coalesce(v_existing.email, ''))
         and coalesce(v_existing.school_email, '') = coalesce(nullif(v_school_email, ''), coalesce(v_existing.school_email, ''))
         and (v_pmshri is null or coalesce(v_existing.pm_shri, 'No') = v_pmshri)
         and (v_cbse is null or coalesce(v_existing.cbse, 'No') = v_cbse)
         and (v_kgbv = '' or coalesce(v_existing.kgbv_hostel, 'No') = v_kgbv)
         and (v_warden = '' or coalesce(v_existing.warden_name, '') = v_warden)
         and (v_warden_mobile = '' or coalesce(v_existing.warden_whatsapp, '') = v_warden_mobile)
         and (v_warden_email = '' or coalesce(v_existing.warden_email, '') = v_warden_email)
      then
        v_same := v_same + 1;
      else
        update public.schools set
          block = coalesce(nullif(v_block, ''), block),
          cluster = coalesce(nullif(v_cluster, ''), cluster),
          school_type = coalesce(nullif(v_type, ''), school_type),
          school_name = v_name,
          reports_to = case when v_reports_to is null then reports_to else v_reports_to end,
          head_name = coalesce(nullif(v_head, ''), head_name),
          designation = coalesce(nullif(v_desig, ''), designation),
          whatsapp_number = coalesce(nullif(v_mobile, ''), whatsapp_number),
          email = coalesce(nullif(v_email, ''), email),
          school_email = coalesce(nullif(v_school_email, ''), school_email),
          pm_shri = coalesce(v_pmshri, pm_shri),
          cbse = coalesce(v_cbse, cbse),
          kgbv_hostel = case when v_kgbv = '' then kgbv_hostel else v_kgbv end,
          warden_name = coalesce(nullif(v_warden, ''), warden_name),
          warden_whatsapp = coalesce(nullif(v_warden_mobile, ''), warden_whatsapp),
          warden_email = coalesce(nullif(v_warden_email, ''), warden_email)
        where id = v_existing.id;
        v_changed := v_changed + 1;
      end if;
    end if;

    -- Template #3 ("schools"): also sync head (and optional KGBV Warden + BPO charge) into public.staff
    if p_sync_heads and v_type in ('GSSS', 'GHS', 'GMS', 'CGPS', 'GPS') then
      v_marks := trim(both ',' from concat_ws(',',
        case when v_pmshri = 'Yes' then 'PMSHRI' end,
        case when v_cbse = 'Yes' then 'CBSE' end,
        case when v_kgbv = 'Yes' then 'KGBVSCHOOL' end
      ));
      v_office := coalesce(public.staff_office_key('', v_type, v_block, v_udise), 'SCHOOL:' || v_udise);
      v_charge := case when v_type = 'GSSS' and v_bpo in ('yes', 'y', 'true', '1') and v_block <> ''
                       then coalesce(public.staff_office_key('', 'BPOs', v_block, ''), 'BPO:' || v_block)
                       else '' end;
      v_staff_email := case when public.is_valid_email(v_email) then v_email else 'no-email:' || v_udise end;

      -- Match existing staff by valid email, else existing placeholder for this UDISE,
      -- else existing head row for this school when re-uploading without an email.
      select id into v_sid from public.staff
      where (public.is_valid_email(v_email) and lower(trim(email)) = v_email)
         or lower(trim(email)) = 'no-email:' || v_udise
         or (not public.is_valid_email(v_email)
             and public.udise_key(udise) = v_udise
             and group_name = v_type
             and (coalesce(trim(office_head_of), '') <> '' or public.is_head_designation(group_name, designation)))
      order by case
        when public.is_valid_email(v_email) and lower(trim(email)) = v_email then 0
        when lower(trim(email)) = 'no-email:' || v_udise then 1
        else 2
      end
      limit 1;

      if v_sid is null then
        insert into public.staff (
          email, name, group_name, source, block, designation, mobile, school, udise,
          office_head_of, second_charge, reports_to_udise, school_marks, kgbv_name, school_email
        ) values (
          v_staff_email, v_head, v_type, 'Excel', v_block, v_desig, v_mobile, v_name, v_udise,
          case when public.is_valid_email(v_email) then v_office else '' end, v_charge,
          coalesce(v_reports_to, ''), v_marks, v_kgbv_name, v_school_email
        );
      else
        update public.staff set
          email = case when public.is_valid_email(v_email) then v_email else email end,
          name = coalesce(nullif(v_head, ''), name),
          group_name = v_type,
          block = coalesce(nullif(v_block, ''), block),
          designation = coalesce(nullif(v_desig, ''), designation),
          mobile = coalesce(nullif(v_mobile, ''), mobile),
          school = v_name,
          udise = v_udise,
          office_head_of = case when public.is_valid_email(v_email) then v_office else office_head_of end,
          second_charge = case when v_bpo in ('yes', 'y', 'true', '1') then v_charge when v_bpo in ('no', 'n', 'false', '0') then '' else second_charge end,
          reports_to_udise = coalesce(v_reports_to, reports_to_udise),
          school_marks = v_marks,
          kgbv_name = coalesce(nullif(v_kgbv_name, ''), kgbv_name)
        where id = v_sid;
      end if;

      if public.is_valid_email(v_email) then
        perform public._sync_user_groups_for_email(v_email, v_type, '');
      end if;

      if v_kgbv = 'Yes' and public.is_valid_email(v_warden_email) then
        select id into v_sid from public.staff where lower(trim(email)) = v_warden_email limit 1;
        if v_sid is null then
          insert into public.staff (email, name, group_name, source, block, designation, mobile, school, udise, kgbv_name)
          values (v_warden_email, v_warden, 'KGBV Wardens', 'Excel', v_block, 'KGBV Warden', v_warden_mobile, v_name, v_udise, v_kgbv_name);
        else
          update public.staff set
            name = coalesce(nullif(v_warden, ''), name),
            group_name = 'KGBV Wardens',
            block = coalesce(nullif(v_block, ''), block),
            mobile = coalesce(nullif(v_warden_mobile, ''), mobile),
            school = v_name,
            udise = v_udise,
            kgbv_name = coalesce(nullif(v_kgbv_name, ''), kgbv_name)
          where id = v_sid;
        end if;
        perform public._sync_user_groups_for_email(v_warden_email, 'KGBV Wardens', '');
      end if;
    end if;
  end loop;

  perform public._audit(v_actor, 'import_schools', case when p_sync_heads then 'schools' else 'udise' end,
    'added=' || v_added || ', changed=' || v_changed || ', same=' || v_same);
  return jsonb_build_object('added', v_added, 'changed', v_changed, 'same', v_same);
end;
$function$;
CREATE OR REPLACE FUNCTION public.admin_apply_staff_batch(p_rows jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_actor text := public._require_admin();
  r jsonb;
  v_email text;
  v_name text;
  v_desig text;
  v_mobile text;
  v_grp text;
  v_block text;
  v_udise text;
  v_school text;
  v_ivs text;
  v_head_office text;
  v_ex public.staff%rowtype;
  v_iv text;
  v_added int := 0;
  v_changed int := 0;
  v_same int := 0;
begin
  for r in select * from jsonb_array_elements(coalesce(p_rows, '[]'::jsonb)) loop
    v_email := lower(trim(coalesce(r->>'email', '')));
    if not public.is_valid_email(v_email) then continue; end if;
    v_name := trim(coalesce(r->>'name', ''));
    v_desig := trim(coalesce(r->>'designation', ''));
    v_mobile := public.mobile_key(coalesce(r->>'mobile', ''));
    v_grp := trim(coalesce(r->>'group_name', ''));
    v_block := public.canonical_block(coalesce(r->>'block', ''));
    v_udise := public.udise_key(coalesce(r->>'udise', ''));
    v_school := trim(coalesce(r->>'school', ''));
    v_ivs := trim(coalesce(r->>'interventions', ''));
    v_head_office := case when coalesce(r->>'is_head', 'false') = 'true'
                          then coalesce(public.staff_office_key('', v_grp, v_block, v_udise), '')
                          else '' end;

    select * into v_ex from public.staff where lower(trim(email)) = v_email order by added_at asc limit 1;
    if v_ex.id is null then
      insert into public.staff (
        email, name, designation, mobile, group_name, block, udise, school,
        school_interventions, office_head_of, source
      ) values (
        v_email, v_name, v_desig, v_mobile, v_grp, v_block, v_udise, v_school,
        v_ivs, v_head_office, 'Excel'
      );
      v_added := v_added + 1;
    elsif coalesce(v_ex.name, '') = v_name
      and coalesce(v_ex.designation, '') = coalesce(nullif(v_desig, ''), coalesce(v_ex.designation, ''))
      and coalesce(v_ex.mobile, '') = coalesce(nullif(v_mobile, ''), coalesce(v_ex.mobile, ''))
      and coalesce(v_ex.group_name, '') = coalesce(nullif(v_grp, ''), coalesce(v_ex.group_name, ''))
      and coalesce(v_ex.block, '') = coalesce(nullif(v_block, ''), coalesce(v_ex.block, ''))
      and coalesce(v_ex.udise, '') = coalesce(nullif(v_udise, ''), coalesce(v_ex.udise, ''))
      and coalesce(v_ex.school_interventions, '') = coalesce(nullif(v_ivs, ''), coalesce(v_ex.school_interventions, ''))
      and (v_head_office = '' or coalesce(v_ex.office_head_of, '') = v_head_office)
    then
      v_same := v_same + 1;
    else
      update public.staff set
        name = coalesce(nullif(v_name, ''), name),
        designation = coalesce(nullif(v_desig, ''), designation),
        mobile = coalesce(nullif(v_mobile, ''), mobile),
        group_name = coalesce(nullif(v_grp, ''), group_name),
        block = coalesce(nullif(v_block, ''), block),
        udise = coalesce(nullif(v_udise, ''), udise),
        school = coalesce(nullif(v_school, ''), school),
        school_interventions = case when v_ivs <> '' then v_ivs else school_interventions end,
        office_head_of = case when v_head_office <> '' then v_head_office else office_head_of end
      where id = v_ex.id;
      v_changed := v_changed + 1;
    end if;

    -- For DIET staff, assign vacant interventions listed on their row
    if v_grp = 'DIET' and v_ivs <> '' then
      foreach v_iv in array public._split_interventions(v_ivs) loop
        update public.interventions set
          coordinator = v_name,
          designation = v_desig,
          phone = v_mobile,
          email = v_email
        where lower(trim(name)) = lower(trim(v_iv))
          and trim(coalesce(coordinator, '')) = '';
      end loop;
    end if;

    perform public._sync_user_groups_for_email(v_email, v_grp, coalesce(v_ex.role, ''));
  end loop;

  perform public._audit(v_actor, 'import_staff', 'staff',
    'added=' || v_added || ', changed=' || v_changed || ', same=' || v_same);
  return jsonb_build_object('added', v_added, 'changed', v_changed, 'same', v_same);
end;
$function$;
CREATE OR REPLACE FUNCTION public.admin_apply_teachers_batch(p_rows jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_actor text := public._require_admin();
  r jsonb;
  v_udise text;
  v_name text;
  v_code text;
  v_desig text;
  v_mobile text;
  v_email text;
  v_school text;
  v_block text;
  v_ex public.teachers_to_add%rowtype;
  v_added int := 0;
  v_changed int := 0;
  v_same int := 0;
begin
  for r in select * from jsonb_array_elements(coalesce(p_rows, '[]'::jsonb)) loop
    v_udise := public.udise_key(coalesce(r->>'udise', ''));
    v_name := trim(coalesce(r->>'name', ''));
    v_code := trim(coalesce(r->>'national_code', ''));
    v_desig := trim(coalesce(r->>'designation', ''));
    v_mobile := public.mobile_key(coalesce(r->>'mobile', ''));
    v_email := lower(trim(coalesce(r->>'email', '')));
    v_school := trim(coalesce(r->>'school_name', ''));
    v_block := public.canonical_block(coalesce(r->>'block', ''));
    if v_udise = '' or v_name = '' then continue; end if;

    select * into v_ex from public.teachers_to_add
    where (v_code <> '' and trim(coalesce(national_code, '')) = v_code)
       or (v_code = '' and public.udise_key(udise_code) = v_udise and public.same_name(name, v_name))
    order by updated_at desc
    limit 1;

    if v_ex.id is null then
      insert into public.teachers_to_add (udise_code, school_name, block, name, designation, mobile, email, national_code)
      values (v_udise, v_school, v_block, v_name, v_desig, v_mobile, v_email, v_code);
      v_added := v_added + 1;
    elsif public.udise_key(v_ex.udise_code) = v_udise
      and coalesce(v_ex.name, '') = v_name
      and coalesce(v_ex.designation, '') = coalesce(nullif(v_desig, ''), coalesce(v_ex.designation, ''))
      and coalesce(v_ex.mobile, '') = coalesce(nullif(v_mobile, ''), coalesce(v_ex.mobile, ''))
      and coalesce(v_ex.email, '') = coalesce(nullif(v_email, ''), coalesce(v_ex.email, ''))
    then
      v_same := v_same + 1;
    else
      update public.teachers_to_add set
        udise_code = v_udise,
        school_name = coalesce(nullif(v_school, ''), school_name),
        block = coalesce(nullif(v_block, ''), block),
        name = v_name,
        designation = coalesce(nullif(v_desig, ''), designation),
        mobile = coalesce(nullif(v_mobile, ''), mobile),
        email = coalesce(nullif(v_email, ''), email),
        national_code = coalesce(nullif(v_code, ''), national_code),
        updated_at = now()
      where id = v_ex.id;
      v_changed := v_changed + 1;
    end if;
  end loop;

  perform public._audit(v_actor, 'import_teachers', 'teachers_to_add',
    'added=' || v_added || ', changed=' || v_changed || ', same=' || v_same);
  return jsonb_build_object('added', v_added, 'changed', v_changed, 'same', v_same);
end;
$function$;
CREATE OR REPLACE FUNCTION public.admin_approve_category_request(p_id uuid, p_name text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_actor text := public._require_admin();
  v_req public.category_requests%rowtype;
  v_use text := trim(coalesce(p_name, ''));
begin
  select * into v_req from public.category_requests where id = p_id and status = 'Pending';
  if v_req.id is null then raise exception 'Pending category request not found.'; end if;
  if v_use = '' then v_use := trim(v_req.category_asked_for); end if;
  if not exists (select 1 from public.categories where lower(trim(name)) = lower(v_use)) then
    insert into public.categories (name) values (v_use);
  else
    select name into v_use from public.categories where lower(trim(name)) = lower(v_use) limit 1;
  end if;
  if v_req.document_id is not null then
    update public.documents set category = v_use where id = v_req.document_id;
  end if;
  update public.category_requests set status = 'Approved', category_used = v_use, handled_by = v_actor, handled_at = now() where id = p_id;
  perform public._audit(v_actor, 'approve_category_request', v_use, v_req.category_asked_for);
  return jsonb_build_object('message', 'Category "' || v_use || '" approved.');
end;
$function$;
CREATE OR REPLACE FUNCTION public.admin_change_person_email(p_from text, p_to text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_actor text := public._require_admin();
  v_from text := lower(trim(coalesce(p_from, '')));
  v_to text := lower(trim(coalesce(p_to, '')));
  v_row public.staff%rowtype;
begin
  if not public.is_valid_email(v_to) then
    raise exception 'Enter a valid email address.';
  end if;
  if v_from = v_to then
    return jsonb_build_object('email', v_to, 'message', 'Email is unchanged.');
  end if;
  select * into v_row from public.staff where lower(trim(email)) = v_from order by added_at asc limit 1;
  if v_row.id is null then
    raise exception 'Account not found: %', v_from;
  end if;
  if exists (select 1 from public.staff where lower(trim(email)) = v_to and id <> v_row.id) then
    raise exception '% is already in the Staff list.', v_to;
  end if;

  update public.staff set email = v_to where id = v_row.id;
  update public.interventions set email = v_to where lower(trim(coalesce(email, ''))) = v_from;
  if coalesce(v_row.udise, '') <> '' and coalesce(v_row.group_name, '') in ('GSSS', 'GHS', 'GMS', 'CGPS', 'GPS') then
    update public.schools set email = v_to where public.udise_key(udise_code) = public.udise_key(v_row.udise);
  end if;
  if coalesce(v_row.udise, '') <> '' and coalesce(v_row.group_name, '') = 'KGBV Wardens' then
    update public.schools set warden_email = v_to where public.udise_key(udise_code) = public.udise_key(v_row.udise);
  end if;

  perform public._sync_user_groups_for_email(v_to, v_row.group_name, v_row.role);
  perform public._audit(v_actor, 'change_email', v_to, v_from || ' -> ' || v_to);
  return jsonb_build_object('email', v_to, 'message', 'Email updated to ' || v_to || '.');
end;
$function$;
CREATE OR REPLACE FUNCTION public.admin_check_access(p_email text)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_dummy text := public._require_admin();
  v_email text := lower(trim(coalesce(p_email, '')));
  v_row public.staff%rowtype;
  v_has_profile boolean := false;
  v_is_admins_grp boolean := false;
  v_lines text[] := array[]::text[];
  v_can boolean := false;
begin
  select * into v_row from public.staff where lower(trim(email)) = v_email order by added_at asc limit 1;
  select exists (select 1 from public.profiles where lower(trim(email)) = v_email) into v_has_profile;
  select exists (
    select 1 from public.profiles p
    join public.user_groups ug on ug.user_id = p.id
    join public.groups g on g.id = ug.group_id
    where lower(trim(p.email)) = v_email and lower(trim(g.name)) = 'admins'
  ) into v_is_admins_grp;

  if v_row.id is null then
    v_lines := array_append(v_lines, 'Not in the Staff table.');
  else
    v_lines := array_append(v_lines, 'Staff row found: ' || coalesce(nullif(v_row.name, ''), '(no name)'));
    v_lines := array_append(v_lines, 'Role: ' || coalesce(nullif(v_row.role, ''), '(none)') || ' · Group: ' || coalesce(nullif(v_row.group_name, ''), '(none)'));
    if coalesce(v_row.block, '') <> '' then v_lines := array_append(v_lines, 'Block: ' || v_row.block); end if;
    if coalesce(v_row.udise, '') <> '' then v_lines := array_append(v_lines, 'School: ' || coalesce(v_row.school, '') || ' (UDISE ' || v_row.udise || ')'); end if;
    if coalesce(v_row.office_head_of, '') <> '' then v_lines := array_append(v_lines, 'Office Head of: ' || public._office_label(v_row.office_head_of)); end if;
    if coalesce(v_row.second_charge, '') <> '' then v_lines := array_append(v_lines, 'Second charge: ' || public._office_label(v_row.second_charge)); end if;
    v_can := (coalesce(trim(v_row.role), '') <> '' or coalesce(trim(v_row.group_name), '') <> '') and v_email not like 'no-email:%';
  end if;

  if v_is_admins_grp then
    v_can := true;
    v_lines := array_append(v_lines, 'Member of the Admins auth group.');
  end if;
  v_lines := array_append(v_lines, case when v_has_profile then 'Has signed in with Google before.' else 'Has not signed in with Google yet.' end);

  return jsonb_build_object('email', v_email, 'canSignIn', v_can, 'lines', to_jsonb(v_lines));
end;
$function$;
CREATE OR REPLACE FUNCTION public.admin_decline_category_request(p_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_actor text := public._require_admin();
  v_asked text;
begin
  update public.category_requests
  set status = 'Declined', handled_by = v_actor, handled_at = now()
  where id = p_id and status = 'Pending'
  returning category_asked_for into v_asked;
  if v_asked is null then raise exception 'Pending category request not found.'; end if;
  perform public._audit(v_actor, 'decline_category_request', v_asked, '');
  return jsonb_build_object('message', 'Request for "' || v_asked || '" declined. The document stays under Miscellaneous.');
end;
$function$;
CREATE OR REPLACE FUNCTION public.admin_get_data()
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_email text := lower(trim(public.current_user_email()));
  v_is_admin boolean := public.is_admin() or public.is_role_manager();
  v_role text := coalesce(nullif(trim(public.user_staff_role(v_email)), ''), case when v_is_admin then 'Administrator' else '' end);
  v_can_publish boolean := v_is_admin or v_role = 'Publisher';
  v_me_row public.staff%rowtype;
  v_groups jsonb := '["DIET","DEOs","BPOs","BEEOs","GSSS","GHS","GMS","CGPS","GPS","KGBV Wardens"]'::jsonb;
  v_blocks jsonb;
  v_cats jsonb;
  v_cat_reqs jsonb;
  v_ivs jsonb;
  v_coords jsonb;
  v_signins jsonb := '[]'::jsonb;
  v_head_groups jsonb := '{}'::jsonb;
  v_docs jsonb := '[]'::jsonb;
  v_enclosures jsonb := '{}'::jsonb;
  v_can jsonb := '{}'::jsonb;
  v_like_counts jsonb := '{}'::jsonb;
  v_like_mine jsonb := '{}'::jsonb;
  v_diet_staff jsonb := '[]'::jsonb;
  v_diet_heads jsonb := '[]'::jsonb;
  v_offices jsonb := '{}'::jsonb;
  v_clerks jsonb;
  v_perms jsonb;
  v_me jsonb;
begin
  if not (v_is_admin or public.is_role_holder()) then
    raise exception 'Access denied: this page is for Administrators, Publishers and Uploaders.';
  end if;

  select * into v_me_row from public.staff where lower(trim(email)) = v_email order by added_at asc limit 1;

  v_perms := jsonb_build_object(
    'upload', true,
    'publish', v_can_publish,
    'manageCategories', v_is_admin,
    'manageMembers', v_is_admin,
    'manageInterventions', v_is_admin,
    'manageWebsite', v_is_admin
  );

  v_me := jsonb_build_object(
    'name', coalesce(nullif(trim(v_me_row.name), ''), v_email),
    'role', v_role,
    'designation', coalesce(v_me_row.designation, ''),
    'office', case
      when coalesce(v_me_row.school, '') <> '' then v_me_row.school
      when coalesce(v_me_row.group_name, '') = 'DIET' or v_is_admin then 'DIET Chamba'
      else coalesce(v_me_row.group_name, '')
    end,
    'head', coalesce(trim(v_me_row.office_head_of), '') <> ''
  );

  select coalesce(jsonb_agg(name order by name), '[]'::jsonb) into v_blocks from public.blocks;
  select coalesce(jsonb_agg(name order by name), '[]'::jsonb) into v_cats from public.categories;

  select coalesce(jsonb_agg(jsonb_build_object(
    'id', id::text, 'askedFor', category_asked_for, 'document', coalesce(document_title, ''),
    'requestedBy', requested_by, 'requestedAt', to_char(requested_at at time zone 'Asia/Kolkata', 'DD Mon YYYY'),
    'status', coalesce(status, 'Pending'), 'categoryUsed', coalesce(category_used, ''), 'handledBy', coalesce(handled_by, '')
  ) order by case when status = 'Pending' then 0 else 1 end, requested_at desc), '[]'::jsonb)
  into v_cat_reqs from public.category_requests;

  select coalesce(jsonb_agg(jsonb_build_object(
    'name', r.name, 'coordinator', coalesce(r.coordinator, ''), 'designation', coalesce(r.designation, ''),
    'phone', coalesce(r.phone, ''), 'email', coalesce(r.email, '')
  ) order by lower(r.name)), '[]'::jsonb)
  into v_ivs from public.interventions_resolved r;

  select coalesce(jsonb_agg(jsonb_build_object(
    'name', s.name, 'designation', s.designation, 'phone', s.phone, 'email', s.email
  ) order by lower(s.name)), '[]'::jsonb)
  into v_coords
  from (
    select distinct on (lower(trim(name)))
      trim(name) as name, coalesce(designation, '') as designation, coalesce(mobile, '') as phone,
      case when lower(email) like 'no-email:%' then '' else coalesce(email, '') end as email
    from public.staff where trim(coalesce(name, '')) <> '' and coalesce(group_name, '') in ('DIET', '')
    order by lower(trim(name)), added_at asc
  ) s;

  select coalesce(jsonb_agg(jsonb_build_object(
    'email', lower(trim(s.email)), 'name', coalesce(nullif(trim(s.name), ''), s.email),
    'designation', coalesce(s.designation, ''), 'role', coalesce(s.role, '')
  ) order by lower(coalesce(nullif(trim(s.name), ''), s.email))), '[]'::jsonb)
  into v_diet_staff from public.staff s where coalesce(s.group_name, '') = 'DIET' and lower(trim(s.email)) not like 'no-email:%';

  select coalesce(jsonb_agg(lower(trim(s.email))), '[]'::jsonb)
  into v_diet_heads from public.staff s where s.office_head_of = 'DIET' and lower(trim(s.email)) not like 'no-email:%';

  v_offices := jsonb_build_object('DIET', jsonb_build_object('name', 'DIET Chamba', 'isDiet', true, 'heads', v_diet_heads, 'staff', v_diet_staff));

  select v_offices || coalesce(jsonb_object_agg(o.office_key, jsonb_build_object(
    'name', public._office_label_full(o.office_key), 'isDiet', false,
    'heads', coalesce((select jsonb_agg(lower(trim(s.email))) from public.staff s where s.office_head_of = o.office_key and lower(trim(s.email)) not like 'no-email:%'), '[]'::jsonb),
    'staff', coalesce((select jsonb_agg(jsonb_build_object(
      'email', lower(trim(s.email)), 'name', coalesce(nullif(trim(s.name), ''), s.email),
      'designation', coalesce(s.designation, ''), 'role', coalesce(s.role, '')
    ) order by lower(coalesce(nullif(trim(s.name), ''), s.email)))
      from public.staff s where lower(trim(s.email)) not like 'no-email:%' and public.staff_office_key(s.role, s.group_name, s.block, s.udise) = o.office_key), '[]'::jsonb)
  )), '{}'::jsonb)
  into v_offices
  from (select distinct coalesce(nullif(trim(office), ''), 'DIET') as office_key from public.documents where coalesce(nullif(trim(office), ''), 'DIET') <> 'DIET') o;

  select jsonb_build_object(
    'diary', coalesce((select jsonb_agg(jsonb_build_object('name', coalesce(nullif(trim(s.name), ''), s.email), 'email', lower(trim(s.email))))
      from public.staff s where s.group_name = 'DIET' and lower(trim(s.email)) not like 'no-email:%' and lower(coalesce(s.designation, '')) like '%diary%'), '[]'::jsonb),
    'despatch', coalesce((select jsonb_agg(jsonb_build_object('name', coalesce(nullif(trim(s.name), ''), s.email), 'email', lower(trim(s.email))))
      from public.staff s where s.group_name = 'DIET' and lower(trim(s.email)) not like 'no-email:%' and (lower(coalesce(s.designation, '')) like '%despatch%' or lower(coalesce(s.designation, '')) like '%dispatch%')), '[]'::jsonb)
  ) into v_clerks;

  select coalesce(jsonb_agg(public._doc_admin_json(d) order by d.uploaded_at desc), '[]'::jsonb) into v_docs from public.documents d;

  select coalesce(jsonb_object_agg(parent_id, items), '{}'::jsonb) into v_enclosures
  from (
    select d.enclosure_of::text as parent_id,
      jsonb_agg(jsonb_build_object(
        'id', d.id::text, 'no', 'E' || rn::text, 'title', coalesce(d.title, d.file_name, 'Enclosure'),
        'url', 'https://drive.google.com/file/d/' || d.id::text || '/view',
        'visibility', coalesce(nullif(trim(d.visibility), ''), 'Private'),
        'status', coalesce(nullif(trim(d.status), ''), 'Draft'),
        'enclosureOf', d.enclosure_of::text
      ) order by rn) as items
    from (select d2.*, row_number() over (partition by d2.enclosure_of order by d2.uploaded_at asc, d2.id asc) as rn from public.documents d2 where d2.enclosure_of is not null) d
    group by d.enclosure_of
  ) enc;

  select coalesce(jsonb_object_agg(d.id::text, jsonb_build_object(
    'edit', v_can_publish or lower(trim(coalesce(d.uploaded_by_email, ''))) = v_email,
    'publish', v_can_publish,
    'remove', v_is_admin or (v_can_publish and coalesce(public.document_delete_stop(d.id), '') = '')
      or (lower(trim(coalesce(d.uploaded_by_email, ''))) = v_email and coalesce(d.status, 'Draft') <> 'Published'),
    'stop', coalesce(public.document_delete_stop(d.id), ''),
    'withWhom', '',
    'all', v_is_admin,
    'noReplace', coalesce(public.document_replace_stop(d.id), ''),
    'old', (select case when count(*) = 0 then null else jsonb_agg(jsonb_build_object(
        'name', coalesce(nullif(trim(o.file_name), ''), 'Previous file'),
        'url', 'https://drive.google.com/file/d/' || o.id::text || '/view',
        'when', to_char(o.replaced_at at time zone 'Asia/Kolkata', 'DD Mon YYYY HH24:MI'),
        'by', coalesce(o.replaced_by, '')
      ) order by o.replaced_at desc) end from public.document_old_files o where o.document_id = d.id)
  )), '{}'::jsonb) into v_can from public.documents d;

  select coalesce(jsonb_object_agg(document_id::text, cnt), '{}'::jsonb) into v_like_counts
  from (select document_id, count(*)::int as cnt from public.document_likes group by document_id) lc;
  select coalesce(jsonb_object_agg(document_id::text, true), '{}'::jsonb) into v_like_mine
  from public.document_likes where lower(trim(liked_by)) = v_email;

  if v_is_admin then
    select coalesce(jsonb_agg(jsonb_build_object(
      'email', s.email, 'name', coalesce(s.name, ''), 'designation', coalesce(s.designation, ''),
      'mobile', coalesce(s.mobile, ''), 'role', coalesce(s.role, ''), 'group', coalesce(s.group_name, ''),
      'block', coalesce(s.block, ''), 'school', coalesce(s.school, ''), 'udise', coalesce(s.udise, ''),
      'source', coalesce(s.source, ''), 'interventions', coalesce(public._split_interventions(s.school_interventions), array[]::text[]),
      'noEmail', lower(trim(s.email)) like 'no-email:%',
      'headOf', case when coalesce(trim(s.office_head_of), '') <> '' then public._office_label_full(s.office_head_of) else '' end,
      'chargeOf', case when coalesce(trim(s.second_charge), '') <> '' then public._office_label_full(s.second_charge) else '' end,
      'canHead', lower(trim(s.email)) not like 'no-email:%' and coalesce(s.group_name, '') in ('DIET', 'BPOs', 'BEEOs', 'GSSS', 'GHS', 'GMS', 'CGPS', 'GPS'),
      'canCharge', lower(trim(s.email)) not like 'no-email:%' and coalesce(s.group_name, '') = 'GSSS' and coalesce(trim(s.block), '') <> '',
      'checkOffice', false
    ) order by case when lower(trim(s.email)) like 'no-email:%' then 1 else 0 end, lower(coalesce(nullif(trim(s.name), ''), s.email))), '[]'::jsonb)
    into v_signins from public.staff s;
  end if;

  select coalesce(jsonb_object_agg(grp, jsonb_build_object('heads', heads_cnt, 'all', all_cnt)), '{}'::jsonb)
  into v_head_groups
  from (
    select group_name as grp,
      count(*) filter (where coalesce(trim(office_head_of), '') <> '' or public.is_head_designation(group_name, designation)) as heads_cnt,
      count(*) as all_cnt
    from public.staff where group_name in ('BPOs', 'BEEOs', 'GSSS', 'GHS', 'GMS', 'CGPS', 'GPS') and lower(trim(email)) not like 'no-email:%'
    group by group_name
  ) g;

  return jsonb_build_object(
    'stamp', public.get_change_stamp(),
    'email', v_email,
    'role', v_role,
    'me', v_me,
    'permissions', v_perms,
    'groups', v_groups,
    'audienceOptions', v_groups,
    'headGroups', v_head_groups,
    'blocks', v_blocks,
    'categories', v_cats,
    'categoryRequests', v_cat_reqs,
    'interventions', v_ivs,
    'coordinators', v_coords,
    'staffOnlyCoordinators', '[]'::jsonb,
    'interventionStaffSync', false,
    'signIns', v_signins,
    'offices', v_offices,
    'clerks', v_clerks,
    'documents', v_docs,
    'enclosures', v_enclosures,
    'letterTrails', public._build_letter_trails(v_email, v_is_admin),
    'likes', jsonb_build_object('counts', v_like_counts, 'mine', v_like_mine),
    'can', v_can,
    'ownerTools', null
  );
end;
$function$;
CREATE OR REPLACE FUNCTION public.admin_remove_intervention(p_name text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_actor text := public._require_admin();
  v_name text := trim(coalesce(p_name, ''));
begin
  delete from public.interventions where lower(trim(name)) = lower(v_name);
  if not found then raise exception 'Intervention "%" not found.', v_name; end if;
  perform public._audit(v_actor, 'remove_intervention', v_name, '');
  return jsonb_build_object('message', 'Removed "' || v_name || '".');
end;
$function$;
CREATE OR REPLACE FUNCTION public.admin_remove_person(p_email text, p_mode text DEFAULT 'all'::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_actor text := public._require_admin();
  v_email text := lower(trim(coalesce(p_email, '')));
  v_row public.staff%rowtype;
begin
  if v_email = v_actor and p_mode in ('all', 'role') then
    raise exception 'You cannot remove your own Administrator access.';
  end if;
  select * into v_row from public.staff where lower(trim(email)) = v_email order by added_at asc limit 1;
  if v_row.id is null then raise exception 'Person not found.'; end if;

  if p_mode = 'role' then
    update public.staff set role = '' where id = v_row.id;
    perform public._sync_user_groups_for_email(v_email, v_row.group_name, '');
    perform public._audit(v_actor, 'remove_role', v_email, coalesce(v_row.role, ''));
    return jsonb_build_object('message', 'Role removed for ' || v_email || '.');
  elsif p_mode = 'group' then
    update public.staff set group_name = '', office_head_of = '' where id = v_row.id;
    perform public._audit(v_actor, 'remove_group', v_email, coalesce(v_row.group_name, ''));
    return jsonb_build_object('message', 'Removed ' || v_email || ' from their group.');
  else
    delete from public.staff where id = v_row.id;
    perform public._sync_user_groups_for_email(v_email, '', '');
    perform public._audit(v_actor, 'remove_person', v_email, coalesce(v_row.name, ''));
    return jsonb_build_object('message', coalesce(nullif(v_row.name, ''), v_email) || ' removed.');
  end if;
end;
$function$;
CREATE OR REPLACE FUNCTION public.admin_rename_category(p_old text, p_new text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_actor text := public._require_admin();
  v_old text := trim(coalesce(p_old, ''));
  v_new text := trim(coalesce(p_new, ''));
begin
  if v_new = '' then raise exception 'Enter the new category name.'; end if;
  if exists (select 1 from public.categories where lower(trim(name)) = lower(v_new) and lower(trim(name)) <> lower(v_old)) then
    raise exception 'Category "%" already exists.', v_new;
  end if;
  update public.categories set name = v_new where lower(trim(name)) = lower(v_old);
  if not found then raise exception 'Category "%" not found.', v_old; end if;
  update public.documents set category = v_new where lower(trim(coalesce(category, ''))) = lower(v_old);
  perform public._audit(v_actor, 'rename_category', v_new, v_old || ' -> ' || v_new);
  return jsonb_build_object('message', 'Category renamed to "' || v_new || '".');
end;
$function$;
CREATE OR REPLACE FUNCTION public.admin_rename_intervention(p_old text, p_new text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_actor text := public._require_admin();
  v_old text := trim(coalesce(p_old, ''));
  v_new text := trim(coalesce(p_new, ''));
begin
  if v_new = '' then raise exception 'Enter the new name.'; end if;
  if exists (select 1 from public.interventions where lower(trim(name)) = lower(v_new) and lower(trim(name)) <> lower(v_old)) then
    raise exception '"%" already exists.', v_new;
  end if;
  update public.interventions set name = v_new where lower(trim(name)) = lower(v_old);
  if not found then raise exception 'Intervention "%" not found.', v_old; end if;
  update public.documents set intervention = v_new where lower(trim(coalesce(intervention, ''))) = lower(v_old);
  perform public._audit(v_actor, 'rename_intervention', v_new, v_old || ' -> ' || v_new);
  return jsonb_build_object('message', 'Renamed to "' || v_new || '".');
end;
$function$;
CREATE OR REPLACE FUNCTION public.admin_save_intervention(p_name text, p_coord text DEFAULT ''::text, p_desig text DEFAULT ''::text, p_phone text DEFAULT ''::text, p_email text DEFAULT ''::text, p_mode text DEFAULT 'edit'::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_actor text := public._require_admin();
  v_name text := trim(coalesce(p_name, ''));
  v_phone text := public.mobile_key(coalesce(p_phone, ''));
  v_email text := lower(trim(coalesce(p_email, '')));
begin
  if v_name = '' then raise exception 'Enter the intervention name.'; end if;
  if p_mode = 'add' then
    if exists (select 1 from public.interventions where lower(trim(name)) = lower(v_name)) then
      raise exception '"%" is already in the list.', v_name;
    end if;
    insert into public.interventions (name, coordinator, designation, phone, email)
    values (v_name, trim(coalesce(p_coord, '')), trim(coalesce(p_desig, '')), coalesce(nullif(v_phone, ''), trim(coalesce(p_phone, ''))), v_email);
    perform public._audit(v_actor, 'add_intervention', v_name, coalesce(p_coord, ''));
    return jsonb_build_object('message', 'Intervention "' || v_name || '" added.');
  else
    update public.interventions set
      coordinator = trim(coalesce(p_coord, '')),
      designation = trim(coalesce(p_desig, '')),
      phone = coalesce(nullif(v_phone, ''), trim(coalesce(p_phone, ''))),
      email = v_email
    where lower(trim(name)) = lower(v_name);
    if not found then raise exception 'Intervention "%" not found.', v_name; end if;
    perform public._audit(v_actor, 'update_intervention', v_name, coalesce(p_coord, ''));
    return jsonb_build_object('message', 'Saved coordinator for "' || v_name || '".');
  end if;
end;
$function$;
CREATE OR REPLACE FUNCTION public.admin_set_block_charge(p_email text, p_on boolean)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_actor text := public._require_admin();
  v_email text := lower(trim(coalesce(p_email, '')));
  v_row public.staff%rowtype;
  v_charge text := '';
begin
  select * into v_row from public.staff where lower(trim(email)) = v_email order by added_at asc limit 1;
  if v_row.id is null then raise exception 'Person not found.'; end if;
  if p_on then
    if coalesce(trim(v_row.block), '') = '' then
      raise exception 'Set this Principal''s block first.';
    end if;
    v_charge := coalesce(public.staff_office_key('', 'BPOs', v_row.block, ''), 'BPO:' || v_row.block);
  end if;
  update public.staff set second_charge = v_charge where id = v_row.id;
  perform public._audit(v_actor, 'set_block_charge', v_email, case when p_on then v_charge else 'cleared' end);
  return jsonb_build_object('message', case when p_on then 'Also made Block Project Officer for ' || v_row.block || '.' else 'BPO charge ended.' end);
end;
$function$;
CREATE OR REPLACE FUNCTION public.admin_set_member_block(p_email text, p_block text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_actor text := public._require_admin();
  v_email text := lower(trim(coalesce(p_email, '')));
  v_blk text := public.canonical_block(coalesce(p_block, ''));
begin
  update public.staff set block = v_blk where lower(trim(email)) = v_email;
  if not found then raise exception 'Person not found.'; end if;
  perform public._audit(v_actor, 'set_block', v_email, v_blk);
  return jsonb_build_object('message', case when v_blk = '' then 'Block cleared.' else 'Block set to ' || v_blk || '.' end);
end;
$function$;
CREATE OR REPLACE FUNCTION public.admin_set_member_group(p_email text, p_group text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_actor text := public._require_admin();
  v_email text := lower(trim(coalesce(p_email, '')));
  v_grp text := trim(coalesce(p_group, ''));
  v_row public.staff%rowtype;
begin
  select * into v_row from public.staff where lower(trim(email)) = v_email order by added_at asc limit 1;
  if v_row.id is null then raise exception 'Person not found.'; end if;
  update public.staff set group_name = v_grp where id = v_row.id;
  perform public._sync_user_groups_for_email(v_email, v_grp, v_row.role);
  perform public._audit(v_actor, 'set_group', v_email, coalesce(v_row.group_name, '') || ' -> ' || v_grp);
  return jsonb_build_object('message', 'Group changed to ' || v_grp || '.');
end;
$function$;
CREATE OR REPLACE FUNCTION public.admin_set_office_head(p_email text, p_on boolean)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_actor text := public._require_admin();
  v_email text := lower(trim(coalesce(p_email, '')));
  v_row public.staff%rowtype;
  v_office text := '';
begin
  select * into v_row from public.staff where lower(trim(email)) = v_email order by added_at asc limit 1;
  if v_row.id is null then raise exception 'Person not found.'; end if;
  if p_on then
    if v_row.group_name = 'DIET' then
      v_office := 'DIET';
    else
      v_office := coalesce(public.staff_office_key(v_row.role, v_row.group_name, v_row.block, v_row.udise), '');
    end if;
    if v_office = '' then
      raise exception 'Set this person''s block or UDISE code first so the system knows their office.';
    end if;
  end if;
  update public.staff set office_head_of = v_office where id = v_row.id;
  perform public._audit(v_actor, 'set_office_head', v_email, case when p_on then v_office else 'cleared' end);
  return jsonb_build_object('message', case when p_on then 'Made Office Head (' || public._office_label(v_office) || ').' else 'Office Head ended.' end);
end;
$function$;
CREATE OR REPLACE FUNCTION public.admin_update_person(p_email text, p_name text, p_meta jsonb DEFAULT '{}'::jsonb, p_block text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_actor text := public._require_admin();
  v_email text := lower(trim(coalesce(p_email, '')));
  v_row public.staff%rowtype;
  v_desig text := trim(coalesce(p_meta->>'designation', ''));
  v_mobile text := public.mobile_key(coalesce(p_meta->>'mobile', ''));
  v_school text := trim(coalesce(p_meta->>'school', ''));
  v_udise text := public.udise_key(coalesce(p_meta->>'udise', ''));
  v_blk text;
begin
  select * into v_row from public.staff where lower(trim(email)) = v_email order by added_at asc limit 1;
  if v_row.id is null then
    raise exception 'Person not found: %', v_email;
  end if;
  v_blk := case when p_block is null then v_row.block else public.canonical_block(p_block) end;

  update public.staff set
    name = coalesce(nullif(trim(p_name), ''), name),
    designation = v_desig,
    mobile = case when trim(coalesce(p_meta->>'mobile', '')) = '' then '' else coalesce(nullif(v_mobile, ''), trim(p_meta->>'mobile')) end,
    school = v_school,
    udise = v_udise,
    block = v_blk
  where id = v_row.id;

  perform public._audit(v_actor, 'update_person', v_email, coalesce(nullif(trim(p_name), ''), v_row.name));
  return jsonb_build_object('message', 'Details updated.');
end;
$function$;
CREATE OR REPLACE FUNCTION public.can_save_document(p_doc_id uuid)
 RETURNS boolean
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_email text := public.current_user_email();
  d record;
  v_recv_keys text[];
begin
  if not public.can_view_document(p_doc_id) then return false; end if;
  if public.is_role_holder() then return true; end if;

  select * into d from public.documents where id = p_doc_id;
  if not found or d.is_unsigned then return false; end if;

  if d.uploaded_by = auth.uid() or lower(coalesce(d.uploaded_by_email, '')) = v_email then
    return true;
  end if;
  if d.status = 'Published' and d.visibility = 'All users' then
    return true;
  end if;

  v_recv_keys := public.user_receive_keys(v_email);
  if array_length(v_recv_keys, 1) > 0 and exists (
    select 1 from public.letter_deliveries ld
    where ld.document_id = coalesce(d.enclosure_of, d.id)
      and public.delivery_matches_keys(ld.offices, v_recv_keys)
  ) then
    return true;
  end if;

  if exists (
    select 1 from public.despatch_register dr
    where dr.document_id = p_doc_id
      and public.keeps_office_registers(dr.office, v_email)
  ) then
    return true;
  end if;

  return false;
end;
$function$;
CREATE OR REPLACE FUNCTION public.can_upload_document()
 RETURNS boolean
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_email text := lower(trim(coalesce(public.current_user_email(), '')));
begin
  if v_email = '' or v_email like 'no-email:%' then
    return false;
  end if;
  if public.is_admin() or public.is_role_holder() then
    return true;
  end if;
  return exists (
    select 1
    from public.staff s
    where lower(trim(s.email)) = v_email
      and (coalesce(trim(s.role), '') <> '' or coalesce(trim(s.group_name), '') <> '')
  );
end;
$function$;
CREATE OR REPLACE FUNCTION public.can_view_document(p_doc_id uuid)
 RETURNS boolean
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_email text := public.current_user_email();
  v_uid uuid := auth.uid();
  d record;
  v_office text;
  v_aud text[];
  v_allowed text;
  v_in_window boolean;
  v_is_head boolean;
  v_tags text[];
  v_recv_keys text[];
  v_target_doc uuid;
begin
  if v_uid is null then return false; end if;
  if public.is_role_holder() then return true; end if;

  select * into d from public.documents where id = p_doc_id;
  if not found then return false; end if;

  v_office := coalesce(nullif(trim(d.office), ''), 'DIET');
  v_is_head := public.is_office_head_of(v_email, v_office);

  if d.uploaded_by = v_uid
     or lower(coalesce(d.uploaded_by_email, '')) = v_email
     or v_is_head then
    return true;
  end if;

  if d.is_unsigned then
    return public.keeps_office_registers(v_office, v_email)
      and exists (select 1 from public.letters_to_sign lts where lts.document_id = p_doc_id);
  end if;

  if exists (
    select 1 from public.document_shares ds
    join public.user_groups ug on ug.group_id = ds.group_id
    where ds.document_id = p_doc_id and ug.user_id = v_uid
  ) then
    return true;
  end if;

  if exists (
    select 1 from public.letter_actions la
    where la.document_id = p_doc_id
      and lower(coalesce(la.assignee_email, '')) = v_email
  ) then
    return true;
  end if;

  v_in_window := (d.visible_from is null or d.visible_from <= now())
                 and (d.visible_until is null or d.visible_until >= now());

  v_target_doc := coalesce(d.enclosure_of, d.id);
  v_recv_keys := public.user_receive_keys(v_email);
  if array_length(v_recv_keys, 1) > 0 and exists (
    select 1 from public.letter_deliveries ld
    where ld.document_id = v_target_doc
      and public.delivery_matches_keys(ld.offices, v_recv_keys)
  ) then
    return true;
  end if;

  if d.status <> 'Published' or not v_in_window or not public.is_registered_staff() then
    return false;
  end if;

  if d.visibility = 'All users' then
    return true;
  end if;

  v_aud := public.parse_csv_list(d.audience);
  if array_length(v_aud, 1) is null then
    v_aud := case when v_office = 'DIET' then array['DIET'] else array['Own office'] end;
  end if;

  if 'Own office' = any(v_aud) and public.is_in_office(v_email, v_office) then
    v_allowed := lower(trim(coalesce(array_to_string(d.office_staff_allowed, ','), '')));
    if v_allowed = '' then
      return true;
    elsif v_allowed <> 'head only' then
      if exists (
        select 1 from unnest(d.office_staff_allowed) e
        where lower(trim(e)) = v_email
      ) then
        return true;
      end if;
    end if;
  end if;

  v_tags := public.user_audience_tags(v_email);
  if exists (
    select 1 from unnest(v_aud) a
    where lower(trim(a)) = any(select lower(trim(t)) from unnest(v_tags) t)
  ) then
    return true;
  end if;

  return false;
end;
$function$;
CREATE OR REPLACE FUNCTION public.canonical_block(v text)
 RETURNS text
 LANGUAGE sql
 STABLE
 SET search_path TO 'public'
AS $function$
  select b.name
  from public.blocks b
  where lower(trim(b.name)) = lower(trim(coalesce(v, '')))
  limit 1;
$function$;
CREATE OR REPLACE FUNCTION public.charge_holder_exists(p_office text)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select exists (
    select 1 from public.staff s
    where trim(coalesce(s.second_charge, '')) = p_office
      and public.user_second_charge(s.email) = p_office
  );
$function$;
CREATE OR REPLACE FUNCTION public.cluster_chain_above(p_udise text)
 RETURNS text[]
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_cur text := public.udise_key(p_udise);
  v_next text;
  v_out text[] := '{}';
  v_steps integer := 0;
begin
  if v_cur = '' then return v_out; end if;
  if public.is_hostel_key(v_cur) then
    select public.udise_key(s.udise) into v_next
    from public.staff s
    where trim(coalesce(s.group_name, '')) = 'KGBV Wardens'
      and substr(public.hostel_key(s.udise), 8) = v_cur
    limit 1;
    if coalesce(v_next, '') <> '' then
      v_out := array_append(v_out, v_next);
      v_cur := v_next;
    end if;
  end if;

  while v_cur <> '' and v_steps < 5 loop
    v_steps := v_steps + 1;
    select coalesce(
      nullif(public.udise_key(sc.reports_to), ''),
      (select nullif(public.udise_key(st.reports_to_udise), '')
       from public.staff st
       where public.udise_key(st.udise) = v_cur
         and trim(coalesce(st.group_name, '')) in ('GSSS','GHS','GMS','CGPS','GPS')
       limit 1)
    ) into v_next
    from public.schools sc
    where public.udise_key(sc.udise_code) = v_cur
    limit 1;

    -- Fallback when schools table is empty and only staff holds reports_to_udise
    if v_next is null or v_next = '' then
      select nullif(public.udise_key(st.reports_to_udise), '') into v_next
      from public.staff st
      where public.udise_key(st.udise) = v_cur
        and trim(coalesce(st.group_name, '')) in ('GSSS','GHS','GMS','CGPS','GPS')
        and trim(coalesce(st.reports_to_udise, '')) <> ''
      limit 1;
    end if;

    if v_next is null or v_next = '' or v_next = v_cur or v_next = any(v_out) then
      exit;
    end if;
    v_out := array_append(v_out, v_next);
    v_cur := v_next;
  end loop;
  return v_out;
end;
$function$;
CREATE OR REPLACE FUNCTION public.current_staff_head_info()
 RETURNS TABLE(office text, offices text[], grp text, blk text, school text, udise text, word text, src text)
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_email text := public.current_user_email();
  v_grp text;
  v_blk text;
  v_sch text;
  v_u text;
  v_desig text;
  v_role text;
  v_own text;
  v_second text;
  v_is_head boolean := false;
begin
  select trim(coalesce(s.group_name,'')), coalesce(public.canonical_block(s.block), trim(coalesce(s.block,''))),
         trim(coalesce(s.school,'')), public.udise_key(s.udise),
         coalesce(s.designation,''), trim(coalesce(s.role,'')),
         public.staff_office_key(s.role, s.group_name, s.block, s.udise)
    into v_grp, v_blk, v_sch, v_u, v_desig, v_role, v_own
  from public.staff s
  where lower(trim(s.email)) = v_email and public.is_valid_email(s.email)
  limit 1;

  if v_own is null or v_own in ('', 'DIET') or v_role <> '' or public.is_hostel_key(v_own) then
    return;
  end if;

  if public.is_office_head_of(v_email, v_own) then
    v_is_head := true;
  elsif not public.office_has_head(v_own) then
    if v_grp in ('GSSS','GHS','GMS','CGPS','GPS')
       and (trim(v_desig) = ''
            or public.is_head_designation(v_grp, v_desig)
            or (v_desig ~* '\y(principal|head[[:space:]]*-?[[:space:]]*(master|mistress|teacher)|in-?[[:space:]]?charge|hm|cht)\y'
                and v_desig !~* '\y(vice|deputy|asst|assistant)\y')) then
      v_is_head := true;
    elsif v_grp in ('BPOs','BEEOs') and public.heads_block_office(v_email) then
      v_is_head := true;
    end if;
  end if;

  if not v_is_head then return; end if;

  v_second := public.user_second_charge(v_email);
  return query select
    v_own,
    case when v_second <> '' then array[v_own, v_second] else array[v_own] end,
    v_grp,
    v_blk,
    case when v_own like 'SCHOOL:%' then v_sch else '' end,
    case when v_own like 'SCHOOL:%' then v_u else '' end,
    case when v_own like 'SCHOOL:%' then 'school' else 'office' end,
    case when v_own like 'SCHOOL:%' then 'School head' else 'Office head' end;
end;
$function$;
CREATE OR REPLACE FUNCTION public.current_user_email()
 RETURNS text
 LANGUAGE sql
 STABLE
AS $function$
  select lower(trim(coalesce(auth.jwt() ->> 'email', '')));
$function$;
CREATE OR REPLACE FUNCTION public.current_user_offices()
 RETURNS text[]
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_email text := public.current_user_email();
  v_out text[] := '{}';
  v_off text;
  v_second text;
  r record;
begin
  if v_email = '' then return '{}'; end if;
  for r in
    select role, group_name, block, udise
    from public.staff
    where lower(trim(email)) = v_email and public.is_valid_email(email)
  loop
    v_off := public.staff_office_key(r.role, r.group_name, r.block, r.udise);
    if v_off <> '' then v_out := array_append(v_out, v_off); end if;
  end loop;
  v_second := public.user_second_charge(v_email);
  if v_second <> '' then v_out := array_append(v_out, v_second); end if;
  select coalesce(array_agg(distinct x), '{}') into v_out from unnest(v_out) x where x <> '';
  return v_out;
end;
$function$;
CREATE OR REPLACE FUNCTION public.delete_directory_entry(p_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_email_me text := lower(trim(public.current_user_email()));
  v_is_mgr boolean := public.is_admin() or public.is_role_manager();
  v_me public.staff%rowtype;
  v_row public.directory_entries%rowtype;
begin
  select * into v_me from public.staff where lower(trim(email)) = v_email_me order by added_at asc limit 1;
  if not v_is_mgr and coalesce(v_me.group_name, '') <> 'DEOs' then
    raise exception 'Only DEOs and Administrators can edit the directory.';
  end if;
  select * into v_row from public.directory_entries where id = p_id;
  if v_row.id is null then raise exception 'Entry not found.'; end if;
  if not v_is_mgr and lower(trim(coalesce(v_row.block, ''))) <> lower(trim(coalesce(v_me.block, ''))) then
    raise exception 'You can only remove entries from your own block.';
  end if;
  delete from public.directory_entries where id = p_id;
  delete from public.staff where lower(trim(email)) = lower(trim(coalesce(v_row.email, ''))) and source = 'Directory';
  perform public._audit(v_email_me, 'delete_directory_entry', coalesce(v_row.email, ''), coalesce(v_row.name, ''));
  return public.get_directory_data() || jsonb_build_object('message', 'Entry removed.');
end;
$function$;
CREATE OR REPLACE FUNCTION public.delete_school_group(p_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_email text := lower(trim(public.current_user_email()));
  v_is_admin boolean := public.is_admin() or public.is_role_manager();
  v_me public.staff%rowtype;
  v_office_key text;
  v_own jsonb;
begin
  select * into v_me from public.staff where lower(trim(email)) = v_email order by added_at asc limit 1;
  v_office_key := case
    when v_is_admin or coalesce(v_me.group_name, '') = 'DIET' then 'DIET'
    when coalesce(v_me.second_charge, '') <> '' then v_me.second_charge
    else coalesce(public.staff_office_key(v_me.role, v_me.group_name, v_me.block, v_me.udise), '')
  end;
  update public.school_groups set deleted_at = now() where id = p_id and office = v_office_key;
  select coalesce(jsonb_agg(jsonb_build_object(
    'id', g.id::text, 'name', g.name, 'line', 'Group: ' || g.name, 'schools', g.school_udises
  ) order by lower(g.name)), '[]'::jsonb)
  into v_own from public.school_groups g where g.deleted_at is null and g.office = v_office_key;
  return jsonb_build_object('own', v_own, 'message', 'Group deleted.');
end;
$function$;
CREATE OR REPLACE FUNCTION public.delivery_matches_keys(p_delivery_keys text[], p_user_keys text[])
 RETURNS boolean
 LANGUAGE sql
 IMMUTABLE
AS $function$
  select exists (
    select 1
    from unnest(coalesce(p_user_keys, '{}')) uk
    where upper(trim(uk)) = any(select upper(trim(dk)) from unnest(coalesce(p_delivery_keys, '{}')) dk)
      and (
        upper(trim(uk)) like 'SCHOOL:%'
        or not exists (
          select 1 from unnest(coalesce(p_user_keys, '{}')) uk2
          where ('-' || upper(trim(uk2))) = any(select upper(trim(dk2)) from unnest(coalesce(p_delivery_keys, '{}')) dk2)
        )
      )
  );
$function$;
CREATE OR REPLACE FUNCTION public.doc_add_enclosure(p_payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_email text := lower(trim(coalesce(public.current_user_email(), '')));
  v_is_admin boolean := public.is_admin() or public.is_role_manager();
  v_role text := coalesce(public.user_staff_role(v_email), '');
  v_parent_id uuid := nullif(trim(coalesce(p_payload->>'parentId', '')), '')::uuid;
  v_parent public.documents%rowtype;
  v_r2_key text := trim(coalesce(p_payload->>'r2Key', ''));
  v_file_name text := trim(coalesce(p_payload->>'fileName', 'Enclosure'));
  v_title text := coalesce(nullif(trim(p_payload->>'title'), ''), v_file_name);
  v_mime text := coalesce(nullif(trim(p_payload->>'mimeType'), ''), 'application/octet-stream');
  v_size bigint := nullif(p_payload->>'sizeBytes', '')::bigint;
  v_id uuid;
  v_allowed boolean := false;
begin
  select * into v_parent from public.documents where id = v_parent_id;
  if v_parent.id is null then
    raise exception 'Parent document not found.';
  end if;
  if v_parent.enclosure_of is not null then
    raise exception 'Enclosures cannot be added inside another enclosure.';
  end if;
  if v_r2_key = '' then
    raise exception 'Enclosure file upload did not complete.';
  end if;

  v_allowed := v_is_admin
    or v_role = 'Publisher'
    or lower(trim(coalesce(v_parent.uploaded_by_email, ''))) = v_email
    or public.is_office_head_of(v_email, coalesce(nullif(trim(v_parent.office), ''), 'DIET'));

  if not v_allowed then
    raise exception 'You do not have permission to add enclosures to this document.';
  end if;

  insert into public.documents (
    title, category, file_name, mime_type, r2_key, size_bytes,
    visibility, status, uploaded_by, uploaded_by_email,
    audience, office, office_staff_allowed, private_set_by, enclosure_of, needs_review, is_unsigned
  ) values (
    v_title, coalesce(v_parent.category, 'Miscellaneous'), v_file_name, v_mime, v_r2_key, v_size,
    v_parent.visibility, v_parent.status, auth.uid(), v_email,
    v_parent.audience, v_parent.office, v_parent.office_staff_allowed, v_parent.private_set_by,
    v_parent.id, false, false
  )
  returning id into v_id;

  perform public._audit(v_email, 'add_enclosure', v_id::text, 'parent=' || v_parent.id::text || ' ' || v_file_name);
  return jsonb_build_object('id', v_id::text, 'message', 'Added enclosure: ' || v_file_name || '.');
end;
$function$;
CREATE OR REPLACE FUNCTION public.doc_delete(p_doc_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_email text := lower(trim(coalesce(public.current_user_email(), '')));
  v_is_admin boolean := public.is_admin() or public.is_role_manager();
  v_role text := coalesce(public.user_staff_role(v_email), '');
  v_doc public.documents%rowtype;
  v_stop text;
  v_allowed boolean;
  v_files jsonb;
begin
  select * into v_doc from public.documents where id = p_doc_id;
  if v_doc.id is null then
    raise exception 'Document not found.';
  end if;

  v_allowed := v_is_admin
    or v_role = 'Publisher'
    or public.is_office_head_of(v_email, coalesce(nullif(trim(v_doc.office), ''), 'DIET'))
    or (lower(trim(coalesce(v_doc.uploaded_by_email, ''))) = v_email and coalesce(v_doc.status, 'Draft') <> 'Published');

  if not v_allowed then
    raise exception 'You do not have permission to delete this document.';
  end if;

  if not v_is_admin then
    v_stop := coalesce(public.document_delete_stop(v_doc.id), '');
    if v_stop <> '' then
      raise exception '%', v_stop;
    end if;
  end if;

  select coalesce(jsonb_agg(jsonb_build_object('r2_key', r2_key, 'file_name', file_name, 'kind', kind)), '[]'::jsonb)
  into v_files
  from (
    select v_doc.r2_key as r2_key, v_doc.file_name as file_name, 'main' as kind
    union all
    select e.r2_key, e.file_name, 'enclosure' from public.documents e where e.enclosure_of = v_doc.id
    union all
    select o.r2_key, o.file_name, 'replaced' from public.document_old_files o where o.document_id = v_doc.id
  ) f;

  insert into public.deleted_records (original_doc_id, folder_label, deleted_by, record_json, files_json)
  values (
    v_doc.id,
    coalesce(nullif(trim(v_doc.serial_no), ''), v_doc.id::text) || ' - ' || left(v_doc.title, 80),
    v_email,
    to_jsonb(v_doc),
    v_files
  );

  update public.category_requests set document_id = null where document_id = v_doc.id or document_id in (select id from public.documents where enclosure_of = v_doc.id);
  delete from public.document_likes where document_id = v_doc.id or document_id in (select id from public.documents where enclosure_of = v_doc.id);
  delete from public.document_old_files where document_id = v_doc.id or document_id in (select id from public.documents where enclosure_of = v_doc.id);
  delete from public.documents where enclosure_of = v_doc.id;
  delete from public.documents where id = v_doc.id;

  perform public._audit(v_email, 'delete_document', v_doc.id::text, v_doc.title);
  return jsonb_build_object('message', 'Deleted "' || v_doc.title || '". A record was archived for Administrators.');
end;
$function$;
CREATE OR REPLACE FUNCTION public.doc_save(p_payload jsonb, p_is_office boolean DEFAULT false)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_email text := lower(trim(coalesce(public.current_user_email(), '')));
  v_uid uuid := auth.uid();
  v_is_admin boolean := public.is_admin() or public.is_role_manager();
  v_role text := coalesce(public.user_staff_role(v_email), '');
  v_can_publish boolean := v_is_admin or v_role = 'Publisher';
  v_head record;
  v_office text := 'DIET';
  v_title text := trim(coalesce(p_payload->>'title', ''));
  v_r2_key text := trim(coalesce(p_payload->>'r2Key', ''));
  v_file_name text := trim(coalesce(p_payload->>'fileName', ''));
  v_new_name text := trim(coalesce(p_payload->>'newFileName', ''));
  v_mime text := coalesce(nullif(trim(p_payload->>'mimeType'), ''), 'application/octet-stream');
  v_size bigint := nullif(p_payload->>'sizeBytes', '')::bigint;
  v_ext text := '';
  v_cat text := trim(coalesce(p_payload->>'category', ''));
  v_new_cat_req text := trim(coalesce(p_payload->>'newCategoryRequest', ''));
  v_ref text := trim(coalesce(p_payload->>'referenceNumber', ''));
  v_issue_date timestamptz := public._parse_ist_ts(p_payload->>'issueDate');
  v_desc text := trim(coalesce(p_payload->>'description', ''));
  v_to text := trim(coalesce(p_payload->>'addressedTo', ''));
  v_sender text := trim(coalesce(p_payload->>'sender', ''));
  v_iv text := trim(coalesce(p_payload->>'intervention', ''));
  v_coord text := trim(coalesce(p_payload->>'coordinator', ''));
  v_coord_desig text := '';
  v_coord_phone text := '';
  v_coord_email text := '';
  v_vis text := trim(coalesce(p_payload->>'visibility', 'Private'));
  v_status text := trim(coalesce(p_payload->>'status', 'Draft'));
  v_vis_from timestamptz := public._parse_ist_ts(p_payload->>'visibleFrom');
  v_vis_until timestamptz := public._parse_ist_ts(p_payload->>'visibleUntil');
  v_audience text := 'DIET';
  v_office_allowed text[] := array[]::text[];
  v_priv jsonb := p_payload->'privacy';
  v_priv_who text := '';
  v_private_set_by text := '';
  v_serial text;
  v_id uuid;
  v_email_diary boolean := coalesce((p_payload->>'emailDiaryClerk')::boolean, false);
begin
  if not public.can_upload_document() then
    raise exception 'Your account does not have permission to upload documents.';
  end if;
  if v_title = '' then
    raise exception 'Enter the subject / title.';
  end if;
  if v_r2_key = '' then
    raise exception 'File upload did not complete (missing R2 key).';
  end if;
  if v_size is not null and v_size > 10 * 1024 * 1024 then
    raise exception 'Maximum file size is 10 MB.';
  end if;

  -- Preserve original extension when custom File Name is typed
  if v_new_name <> '' then
    if position('.' in v_file_name) > 0 then
      v_ext := '.' || lower(regexp_replace(v_file_name, '^.*\.', ''));
    end if;
    if v_ext <> '' and lower(right(v_new_name, length(v_ext))) <> v_ext then
      v_file_name := v_new_name || v_ext;
    else
      v_file_name := v_new_name;
    end if;
  end if;

  if v_new_cat_req <> '' then
    v_cat := 'Miscellaneous';
  elsif v_cat = '' then
    raise exception 'Choose a category.';
  end if;

  -- Determine office, visibility, status, and audience rules
  if p_is_office then
    select * into v_head from public.current_staff_head_info() limit 1;
    if v_head.office is null or v_head.office = '' then
      raise exception 'Only an Office Head can upload here.';
    end if;
    v_office := v_head.office;
    if v_vis <> 'All users' then
      v_vis := 'Private';
    end if;
    if v_status <> 'Published' then
      v_status := 'Draft';
    end if;
    if v_vis = 'Private' then
      v_priv_who := trim(coalesce(v_priv->>'who', 'staff'));
      if v_priv_who = 'head' then
        v_audience := 'Own office';
        v_office_allowed := array['Head only'];
      elsif v_priv_who = 'chosen' then
        v_audience := 'Own office';
        select coalesce(array_agg(lower(trim(x))), array[]::text[])
          into v_office_allowed
        from jsonb_array_elements_text(coalesce(v_priv->'emails', '[]'::jsonb)) as x
        where trim(x) <> '';
      else
        if v_office = 'DIET' then
          v_audience := 'DIET';
        else
          v_audience := 'Own office';
        end if;
        v_office_allowed := array[]::text[];
      end if;
      v_private_set_by := '';
    else
      v_audience := '';
      v_office_allowed := array[]::text[];
    end if;
  else
    v_office := 'DIET';
    if not v_can_publish then
      -- Uploader role always creates Private Draft for review
      v_vis := 'Private';
      v_status := 'Draft';
      v_audience := 'DIET';
      v_vis_from := null;
      v_vis_until := null;
    else
      if v_vis <> 'All users' then
        v_vis := 'Private';
      end if;
      if v_status <> 'Published' then
        v_status := 'Draft';
      end if;
      if v_vis = 'Private' then
        select coalesce(string_agg(trim(x), ', '), '')
          into v_audience
        from jsonb_array_elements_text(coalesce(p_payload->'audience', '[]'::jsonb)) as x
        where trim(x) <> '';
        if v_audience = '' then
          v_audience := 'DIET';
        end if;
        v_private_set_by := v_email;
      else
        v_audience := '';
      end if;
    end if;
  end if;

  -- Lookup coordinator contact info if supplied
  if v_coord <> '' then
    select coalesce(s.designation, ''), coalesce(s.mobile, ''),
           case when lower(s.email) like 'no-email:%' then '' else coalesce(s.email, '') end
      into v_coord_desig, v_coord_phone, v_coord_email
    from public.staff s
    where lower(trim(s.name)) = lower(v_coord)
    order by added_at asc
    limit 1;
  elsif v_iv <> '' then
    select coalesce(r.coordinator, ''), coalesce(r.designation, ''), coalesce(r.phone, ''), coalesce(r.email, '')
      into v_coord, v_coord_desig, v_coord_phone, v_coord_email
    from public.interventions_resolved r
    where lower(trim(r.name)) = lower(v_iv)
    limit 1;
  end if;

  v_serial := public._next_doc_serial();

  insert into public.documents (
    serial_no, title, category, reference_number, issue_date, description,
    file_name, mime_type, r2_key, size_bytes,
    visibility, status, uploaded_by, uploaded_by_email,
    visible_from, visible_until, needs_review,
    addressed_to, sender, intervention,
    coordinator, coordinator_designation, coordinator_phone, coordinator_email,
    audience, office, office_staff_allowed, private_set_by, is_unsigned
  ) values (
    v_serial, v_title, v_cat, v_ref, v_issue_date, v_desc,
    v_file_name, v_mime, v_r2_key, v_size,
    v_vis, v_status, v_uid, v_email,
    v_vis_from, v_vis_until, (v_status = 'Draft' or v_new_cat_req <> ''),
    v_to, v_sender, v_iv,
    v_coord, v_coord_desig, v_coord_phone, v_coord_email,
    v_audience, v_office, coalesce(v_office_allowed, array[]::text[]), v_private_set_by, false
  )
  returning id into v_id;

  if v_new_cat_req <> '' then
    insert into public.category_requests (requested_by, category_asked_for, document_id, document_title, status)
    values (v_email, v_new_cat_req, v_id, v_title, 'Pending');
  end if;

  if v_email_diary and v_office = 'DIET' then
    insert into public.diary_register (
      office, year, received_on, mode, document_id, serial_no,
      letter_no, letter_dated, from_office, subject, marked_to, entered_by
    ) values (
      'DIET', extract(year from now() at time zone 'Asia/Kolkata')::int, now(), 'Website',
      v_id, v_serial, v_ref, v_issue_date, v_sender, v_title, v_coord, v_email
    );
  end if;

  perform public._audit(v_email, 'upload_document', v_id::text, '#' || v_serial || ' ' || v_title);
  return jsonb_build_object(
    'id', v_id::text,
    'serial', v_serial,
    'message', 'Uploaded document #' || v_serial || ': "' || v_title || '".' ||
      case when v_new_cat_req <> '' then ' Category request for "' || v_new_cat_req || '" sent to Administrator.' else '' end ||
      case when coalesce((p_payload->>'emailCoordinator')::boolean, false) and v_coord <> '' then ' (Coordinator saved; automatic action assignment emails activate in Step 10.)' else '' end
  );
end;
$function$;
CREATE OR REPLACE FUNCTION public.doc_toggle_like(p_doc_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_email text := lower(trim(coalesce(public.current_user_email(), '')));
  v_liked boolean := false;
  v_count int := 0;
begin
  if v_email = '' then
    raise exception 'Sign in first.';
  end if;
  if not (public.is_admin() or public.is_role_holder() or public.can_view_document(p_doc_id)) then
    raise exception 'Document not found or access denied.';
  end if;
  if exists (select 1 from public.document_likes where document_id = p_doc_id and lower(trim(liked_by)) = v_email) then
    delete from public.document_likes where document_id = p_doc_id and lower(trim(liked_by)) = v_email;
    v_liked := false;
  else
    insert into public.document_likes (document_id, liked_by) values (p_doc_id, v_email);
    v_liked := true;
  end if;
  select count(*)::int into v_count from public.document_likes where document_id = p_doc_id;
  return jsonb_build_object('liked', v_liked, 'count', v_count);
end;
$function$;
CREATE OR REPLACE FUNCTION public.doc_update_metadata(p_doc_id uuid, p_fields jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_email text := lower(trim(coalesce(public.current_user_email(), '')));
  v_is_admin boolean := public.is_admin() or public.is_role_manager();
  v_role text := coalesce(public.user_staff_role(v_email), '');
  v_can_publish boolean := v_is_admin or v_role = 'Publisher';
  v_doc public.documents%rowtype;
  v_office text;
  v_is_head boolean;
  v_allowed boolean;
  v_new_cat_req text := trim(coalesce(p_fields->>'newCategoryRequest', ''));
  v_cat text := trim(coalesce(p_fields->>'category', ''));
  v_fname text := trim(coalesce(p_fields->>'fileName', ''));
  v_ext text := '';
  v_new_r2 text := trim(coalesce(p_fields->>'r2Key', ''));
  v_new_mime text := trim(coalesce(p_fields->>'mimeType', ''));
  v_new_size bigint := nullif(p_fields->>'sizeBytes', '')::bigint;
  v_new_orig_name text := trim(coalesce(p_fields->>'uploadedFileName', ''));
  v_coord text := case when p_fields ? 'coordinator' then trim(coalesce(p_fields->>'coordinator', '')) else null end;
  v_coord_desig text := '';
  v_coord_phone text := '';
  v_coord_email text := '';
  v_pub jsonb := p_fields->'publishing';
begin
  select * into v_doc from public.documents where id = p_doc_id;
  if v_doc.id is null then
    raise exception 'Document not found.';
  end if;
  v_office := coalesce(nullif(trim(v_doc.office), ''), 'DIET');
  v_is_head := public.is_office_head_of(v_email, v_office);
  v_allowed := v_can_publish or v_is_head or lower(trim(coalesce(v_doc.uploaded_by_email, ''))) = v_email;
  if not v_allowed then
    raise exception 'You do not have permission to edit this document.';
  end if;

  if v_new_r2 <> '' then
    if coalesce(public.document_replace_stop(v_doc.id), '') <> '' then
      raise exception '%', public.document_replace_stop(v_doc.id);
    end if;
    if coalesce(v_doc.r2_key, '') <> '' or coalesce(v_doc.legacy_drive_file_id, '') <> '' then
      insert into public.document_old_files (document_id, r2_key, legacy_drive_file_id, file_name, mime_type, size_bytes, replaced_by)
      values (v_doc.id, v_doc.r2_key, v_doc.legacy_drive_file_id, v_doc.file_name, v_doc.mime_type, v_doc.size_bytes, v_email);
    end if;
  end if;

  if v_new_cat_req <> '' then
    v_cat := 'Miscellaneous';
  end if;

  if v_fname <> '' then
    if v_new_orig_name <> '' and position('.' in v_new_orig_name) > 0 then
      v_ext := '.' || lower(regexp_replace(v_new_orig_name, '^.*\.', ''));
    elsif position('.' in coalesce(v_doc.file_name, '')) > 0 then
      v_ext := '.' || lower(regexp_replace(v_doc.file_name, '^.*\.', ''));
    end if;
    if v_ext <> '' and lower(right(v_fname, length(v_ext))) <> v_ext then
      v_fname := v_fname || v_ext;
    end if;
  elsif v_new_orig_name <> '' then
    v_fname := v_new_orig_name;
  end if;

  if v_coord is not null and v_coord <> '' then
    select coalesce(s.designation, ''), coalesce(s.mobile, ''),
           case when lower(s.email) like 'no-email:%' then '' else coalesce(s.email, '') end
      into v_coord_desig, v_coord_phone, v_coord_email
    from public.staff s where lower(trim(s.name)) = lower(v_coord) order by added_at asc limit 1;
  end if;

  update public.documents set
    title = coalesce(nullif(trim(p_fields->>'title'), ''), title),
    category = case when v_cat <> '' then v_cat else category end,
    reference_number = case when p_fields ? 'referenceNumber' then trim(coalesce(p_fields->>'referenceNumber', '')) else reference_number end,
    issue_date = case when p_fields ? 'issueDate' then public._parse_ist_ts(p_fields->>'issueDate') else issue_date end,
    description = case when p_fields ? 'description' then trim(coalesce(p_fields->>'description', '')) else description end,
    alternate_link = case when p_fields ? 'alternateUrl' then trim(coalesce(p_fields->>'alternateUrl', '')) else alternate_link end,
    file_name = case when v_fname <> '' then v_fname else file_name end,
    addressed_to = case when p_fields ? 'addressedTo' then trim(coalesce(p_fields->>'addressedTo', '')) else addressed_to end,
    sender = case when p_fields ? 'sender' then trim(coalesce(p_fields->>'sender', '')) else sender end,
    intervention = case when p_fields ? 'intervention' then trim(coalesce(p_fields->>'intervention', '')) else intervention end,
    coordinator = case when v_coord is null then coordinator else v_coord end,
    coordinator_designation = case when v_coord is null then coordinator_designation else v_coord_desig end,
    coordinator_phone = case when v_coord is null then coordinator_phone else v_coord_phone end,
    coordinator_email = case when v_coord is null then coordinator_email else v_coord_email end,
    visible_from = case when (v_can_publish or v_is_head) and p_fields ? 'visibleFrom' then public._parse_ist_ts(p_fields->>'visibleFrom') else visible_from end,
    visible_until = case when (v_can_publish or v_is_head) and p_fields ? 'visibleUntil' then public._parse_ist_ts(p_fields->>'visibleUntil') else visible_until end,
    r2_key = case when v_new_r2 <> '' then v_new_r2 else r2_key end,
    mime_type = case when v_new_r2 <> '' and v_new_mime <> '' then v_new_mime else mime_type end,
    size_bytes = case when v_new_r2 <> '' then v_new_size else size_bytes end
  where id = v_doc.id;

  if v_new_cat_req <> '' then
    insert into public.category_requests (requested_by, category_asked_for, document_id, document_title, status)
    values (v_email, v_new_cat_req, v_doc.id, coalesce(nullif(trim(p_fields->>'title'), ''), v_doc.title), 'Pending');
  end if;

  if v_pub is not null and jsonb_typeof(v_pub) = 'object' and (v_can_publish or v_is_head) then
    perform public.doc_update_status(
      v_doc.id,
      coalesce(v_pub->>'visibility', v_doc.visibility),
      coalesce(v_pub->>'status', v_doc.status),
      v_pub->'privacy'
    );
  end if;

  perform public._audit(v_email, 'edit_document', v_doc.id::text, case when v_new_r2 <> '' then 'replaced file' else 'metadata updated' end);
  return jsonb_build_object('message', 'Document updated.');
end;
$function$;
CREATE OR REPLACE FUNCTION public.doc_update_status(p_doc_id uuid, p_visibility text, p_status text, p_privacy jsonb DEFAULT NULL::jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_email text := lower(trim(coalesce(public.current_user_email(), '')));
  v_is_admin boolean := public.is_admin() or public.is_role_manager();
  v_role text := coalesce(public.user_staff_role(v_email), '');
  v_can_publish boolean := v_is_admin or v_role = 'Publisher';
  v_doc public.documents%rowtype;
  v_office text;
  v_is_head boolean;
  v_vis text := case when p_visibility = 'All users' then 'All users' else 'Private' end;
  v_status text := case when p_status = 'Published' then 'Published' else 'Draft' end;
  v_aud text;
  v_allowed text[];
  v_set_by text;
  v_who text;
  v_groups_txt text := '';
begin
  select * into v_doc from public.documents where id = p_doc_id;
  if v_doc.id is null then
    raise exception 'Document not found.';
  end if;
  v_office := coalesce(nullif(trim(v_doc.office), ''), 'DIET');
  v_is_head := public.is_office_head_of(v_email, v_office);
  if not (v_can_publish or v_is_head) then
    raise exception 'Only a Publisher, Administrator, or the Office Head can change visibility or publishing status.';
  end if;

  if not v_can_publish and v_vis = 'All users' and coalesce(trim(v_doc.private_set_by), '') <> ''
     and lower(trim(v_doc.private_set_by)) <> v_email then
    raise exception 'DIET made this document private. Only an Administrator or Publisher can open it to all users.';
  end if;

  v_aud := v_doc.audience;
  v_allowed := coalesce(v_doc.office_staff_allowed, array[]::text[]);
  v_set_by := v_doc.private_set_by;

  if v_vis = 'All users' then
    v_aud := '';
    v_allowed := array[]::text[];
    v_set_by := '';
  elsif p_privacy is not null and jsonb_typeof(p_privacy) = 'object' then
    v_who := trim(coalesce(p_privacy->>'who', 'staff'));
    if p_privacy ? 'groups' and jsonb_typeof(p_privacy->'groups') = 'array' then
      select coalesce(string_agg(trim(x), ', '), '')
        into v_groups_txt
      from jsonb_array_elements_text(p_privacy->'groups') as x
      where trim(x) <> '';
    end if;

    if v_who = 'head' then
      v_aud := trim(both ',' from concat_ws(', ', 'Own office', nullif(v_groups_txt, '')));
      v_allowed := array['Head only'];
    elsif v_who = 'chosen' then
      v_aud := trim(both ',' from concat_ws(', ', 'Own office', nullif(v_groups_txt, '')));
      select coalesce(array_agg(lower(trim(x))), array[]::text[])
        into v_allowed
      from jsonb_array_elements_text(coalesce(p_privacy->'emails', '[]'::jsonb)) as x
      where trim(x) <> '';
    else
      if v_office = 'DIET' then
        v_aud := trim(both ',' from concat_ws(', ', 'DIET', nullif(v_groups_txt, '')));
      else
        v_aud := trim(both ',' from concat_ws(', ', 'Own office', nullif(v_groups_txt, '')));
      end if;
      v_allowed := array[]::text[];
    end if;

    if v_can_publish then
      v_set_by := v_email;
    end if;
  end if;

  update public.documents set
    visibility = v_vis,
    status = v_status,
    audience = v_aud,
    office_staff_allowed = v_allowed,
    private_set_by = v_set_by,
    needs_review = case when v_status = 'Published' then false else needs_review end
  where id = v_doc.id;

  -- Keep child enclosures aligned on visibility & status when parent changes
  if v_doc.enclosure_of is null then
    update public.documents set
      visibility = v_vis,
      status = v_status,
      audience = v_aud,
      office_staff_allowed = v_allowed,
      private_set_by = v_set_by
    where enclosure_of = v_doc.id;
  end if;

  perform public._audit(v_email, 'status_document', v_doc.id::text, v_status || ' / ' || v_vis);
  return jsonb_build_object('message', 'Saved: ' || v_status || ' (' || v_vis || ').');
end;
$function$;
CREATE OR REPLACE FUNCTION public.document_delete_stop(p_doc_id uuid)
 RETURNS text
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  d record;
  v_parent_stop text;
begin
  select id, lower(trim(coalesce(uploaded_by_email, ''))) as uploader, enclosure_of
    into d
  from public.documents where id = p_doc_id;
  if not found then return 'Document not found.'; end if;

  if exists (
    select 1 from public.letter_actions la
    where la.document_id = p_doc_id and la.assignee_type = 'New letter'
  ) then
    return 'This letter was sent for review, so it stays in the record. An Administrator can delete it.';
  end if;

  if exists (
    select 1 from public.letter_actions la
    where la.document_id = p_doc_id
      and (
        la.assignee_type in ('Own reply', 'School reply', 'Office reply')
        or coalesce(la.status, '') not in ('Closed', 'Unassigned', 'Assigned', 'Returned', 'Open', 'Not my subject')
        or exists (
          select 1 from jsonb_array_elements(coalesce(la.history, '[]'::jsonb)) elem
          where (jsonb_typeof(elem->'docs') = 'array' and jsonb_array_length(elem->'docs') > 0)
             or coalesce(elem->>'what', '') like 'Action taken%'
        )
      )
  ) then
    return 'This letter already has action or a reply, so it stays in the record. An Administrator can delete it.';
  end if;

  if exists (
    select 1 from public.letter_actions la
    where exists (
      select 1 from jsonb_array_elements(coalesce(la.history, '[]'::jsonb)) elem
      where (jsonb_typeof(elem->'docs') = 'array' and elem->'docs' ? p_doc_id::text
             and not exists (select 1 from public.documents u where u.id = p_doc_id and u.is_unsigned))
    )
  ) then
    return 'This is part of the action taken on a letter, so it stays in the record. An Administrator can delete it.';
  end if;

  if exists (
    select 1 from public.letter_actions la
    where exists (
      select 1 from jsonb_array_elements(coalesce(la.history, '[]'::jsonb)) elem
      where jsonb_typeof(elem->'linked') = 'array' and elem->'linked' ? p_doc_id::text
    )
  ) then
    return 'This document is attached to another letter, so it stays in the record. An Administrator can delete it.';
  end if;

  if exists (
    select 1 from public.documents ch
    where ch.enclosure_of = p_doc_id
      and lower(trim(coalesce(ch.uploaded_by_email, ''))) <> d.uploader
  ) then
    return 'Someone else has added an enclosure to it. An Administrator can delete it.';
  end if;

  if d.enclosure_of is not null then
    v_parent_stop := public.document_delete_stop(d.enclosure_of);
    if v_parent_stop <> '' and v_parent_stop not like 'Someone else%' then
      return 'The letter it was enclosed with already has action or a reply, so it stays in the record. An Administrator can delete it.';
    end if;
  end if;

  return '';
end;
$function$;
CREATE OR REPLACE FUNCTION public.document_has_reply(p_doc_id uuid)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  with target as (
    select p_doc_id as id
    union
    select enclosure_of from public.documents where id = p_doc_id and enclosure_of is not null
  )
  select exists (
    select 1 from public.letter_actions la
    join target t on la.document_id = t.id
    where exists (
      select 1 from jsonb_array_elements(coalesce(la.history, '[]'::jsonb)) elem
      where (jsonb_typeof(elem->'docs') = 'array' and jsonb_array_length(elem->'docs') > 0)
         or (coalesce(elem->>'what', '') like 'Action taken%'
             and jsonb_typeof(elem->'linked') = 'array'
             and jsonb_array_length(elem->'linked') > 0)
    )
  );
$function$;
CREATE OR REPLACE FUNCTION public.document_replace_stop(p_doc_id uuid)
 RETURNS text
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  d record;
  v_email text := public.current_user_email();
  v_can_publish boolean;
begin
  select id, status, office, uploaded_by, uploaded_by_email, is_unsigned
    into d
  from public.documents where id = p_doc_id;
  if not found then return 'Document not found.'; end if;

  if d.is_unsigned then
    return 'This letter waits for its signed copy, which is added with "Upload signed letter".';
  end if;
  if public.is_waiting_document(p_doc_id) then
    return 'This letter is waiting for approval, so its file cannot be replaced here.';
  end if;
  if exists (select 1 from public.despatch_register dr where dr.document_id = p_doc_id) then
    return 'This letter is in the despatch register. Its final copy is added with "Record issue" or "Upload final letter".';
  end if;
  if public.document_has_reply(p_doc_id) then
    return 'A reply to this letter has already been written, so its file cannot be replaced. Upload the right file as a new document.';
  end if;

  v_can_publish := public.is_role_manager() or public.is_office_head_of(v_email, d.office);
  if v_can_publish then return ''; end if;

  if d.status = 'Published' then
    return 'This document is published. Ask a Publisher, an Administrator or your Office Head to replace its file.';
  end if;
  if public.document_delete_stop(p_doc_id) <> '' then
    return 'This letter already has action. Ask a Publisher, an Administrator or your Office Head to replace its file.';
  end if;
  return '';
end;
$function$;
CREATE OR REPLACE FUNCTION public.enforce_document_rights()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_email text := public.current_user_email();
  v_mgr boolean := public.is_role_manager();
  v_head boolean := public.is_office_head_of(v_email, old.office);
begin
  if auth.uid() is null then return new; end if;

  if (old.status <> 'Published' and new.status = 'Published')
     or (old.visibility <> 'All users' and new.visibility = 'All users') then
    if public.is_waiting_document(old.id) then
      raise exception 'This letter is waiting for approval or its signed copy. It cannot be published or opened to all users yet.';
    end if;
  end if;

  if v_mgr then return new; end if;

  if new.office is distinct from old.office
     or new.uploaded_by is distinct from old.uploaded_by
     or lower(coalesce(new.uploaded_by_email, '')) is distinct from lower(coalesce(old.uploaded_by_email, '')) then
    raise exception 'Only a Publisher or Administrator can change the owning office or uploader of a document.';
  end if;

  if not v_head then
    if new.status is distinct from old.status
       or new.visibility is distinct from old.visibility
       or new.audience is distinct from old.audience
       or new.office_staff_allowed is distinct from old.office_staff_allowed
       or new.visible_from is distinct from old.visible_from
       or new.visible_until is distinct from old.visible_until
       or new.private_set_by is distinct from old.private_set_by then
      raise exception 'Only a Publisher, Administrator or your Office Head can change publication status, visibility or sharing.';
    end if;
    return new;
  end if;

  if old.visibility <> 'All users' and new.visibility = 'All users' then
    if coalesce(trim(old.private_set_by), '') <> 'Office' then
      raise exception 'DIET made this document private. Only an Administrator or Publisher can open it to all users.';
    end if;
    if public.has_role_private_ancestor(old.id) then
      raise exception 'This belongs to a letter that DIET made private. Only an Administrator or Publisher can open it to all users.';
    end if;
    new.private_set_by := '';
  elsif old.visibility = 'All users' and new.visibility <> 'All users' then
    new.private_set_by := 'Office';
  end if;
  return new;
end;
$function$;
CREATE OR REPLACE FUNCTION public.get_change_stamp()
 RETURNS text
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select concat_ws('|',
    coalesce((select max(added_at)::text from public.staff), ''),
    coalesce((select count(*)::text from public.schools), '0'),
    coalesce((select count(*)::text from public.categories), '0'),
    coalesce((select count(*)::text from public.interventions), '0'),
    coalesce((select max(requested_at)::text from public.category_requests), ''),
    coalesce((select max(updated_at)::text from public.directory_entries), ''),
    coalesce((select max(uploaded_at)::text from public.documents), ''),
    coalesce((select max(updated_at)::text from public.teachers_to_add), ''),
    coalesce((select count(*)::text || ':' || coalesce(max(coalesce(reviewed_at, action_at, assigned_at))::text, '') from public.letter_actions), '0'),
    coalesce((select count(*)::text || ':' || coalesce(max(entered_at)::text, '') from public.diary_register), '0'),
    coalesce((select count(*)::text || ':' || coalesce(max(coalesce(issued_at, allotted_at))::text, '') from public.despatch_register), '0'),
    coalesce((select count(*)::text || ':' || coalesce(max(coalesce(signed_at, recorded_at))::text, '') from public.letters_to_sign), '0'),
    coalesce((select count(*)::text || ':' || coalesce(max(saved_at)::text, '') from public.saved_letters), '0'),
    coalesce((select count(*)::text || ':' || coalesce(max(delivered_at)::text, '') from public.letter_deliveries), '0')
  );
$function$;
CREATE OR REPLACE FUNCTION public.get_directory_data()
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_email text := lower(trim(public.current_user_email()));
  v_is_mgr boolean := public.is_admin() or public.is_role_manager();
  v_me public.staff%rowtype;
  v_blocks jsonb;
  v_entries jsonb;
begin
  select * into v_me from public.staff where lower(trim(email)) = v_email order by added_at asc limit 1;
  if not v_is_mgr and coalesce(v_me.group_name, '') <> 'DEOs' then
    raise exception 'Only DEOs and Administrators can open the directory.';
  end if;
  select coalesce(jsonb_agg(name order by name), '[]'::jsonb) into v_blocks from public.blocks;

  select coalesce(jsonb_agg(jsonb_build_object(
    'id', d.id::text,
    'group', coalesce(d.group_name, ''),
    'name', coalesce(d.name, ''),
    'office', coalesce(d.school_or_office, ''),
    'block', coalesce(d.block, ''),
    'udise', coalesce(d.udise_code, ''),
    'mobile', coalesce(d.mobile, ''),
    'email', coalesce(d.email, ''),
    'status', coalesce(d.status, 'Active'),
    'enteredBy', coalesce(d.entered_by, ''),
    'updatedAt', to_char(d.updated_at at time zone 'Asia/Kolkata', 'DD Mon YYYY')
  ) order by lower(coalesce(d.block, '')), lower(coalesce(d.group_name, '')), lower(coalesce(d.name, ''))), '[]'::jsonb)
  into v_entries
  from public.directory_entries d
  where v_is_mgr or lower(trim(coalesce(d.block, ''))) = lower(trim(coalesce(v_me.block, '')));

  return jsonb_build_object(
    'groups', '["BEEOs","BPOs","GSSS","GHS","GMS","CGPS","GPS"]'::jsonb,
    'blocks', v_blocks,
    'isManager', v_is_mgr,
    'myBlock', coalesce(v_me.block, ''),
    'entries', v_entries
  );
end;
$function$;
CREATE OR REPLACE FUNCTION public.get_file_access_info(p_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_email text := lower(trim(coalesce(public.current_user_email(), '')));
  v_doc public.documents%rowtype;
  v_old public.document_old_files%rowtype;
  v_can boolean := false;
begin
  select * into v_doc from public.documents where id = p_id;
  if v_doc.id is not null then
    if coalesce(v_doc.is_unsigned, false) and not public.is_admin() then
      return jsonb_build_object('found', false);
    end if;
    v_can := public.is_admin()
      or public.is_role_holder()
      or public.is_office_head_of(v_email, coalesce(nullif(trim(v_doc.office), ''), 'DIET'))
      or lower(trim(coalesce(v_doc.uploaded_by_email, ''))) = v_email
      or public._doc_delivered_to_user(v_doc.id, v_email)
      or public._doc_linked_to_user_action(v_doc.id, v_email)
      or (v_doc.enclosure_of is not null and (
            public._doc_delivered_to_user(v_doc.enclosure_of, v_email)
            or public._doc_linked_to_user_action(v_doc.enclosure_of, v_email)
            or public.can_view_document(v_doc.enclosure_of)
          ))
      or public.can_view_document(v_doc.id);
    if not v_can then
      return jsonb_build_object('found', false);
    end if;
    return jsonb_build_object(
      'found', true,
      'source', 'document',
      'r2_key', coalesce(v_doc.r2_key, ''),
      'title', coalesce(v_doc.title, ''),
      'name', coalesce(nullif(trim(v_doc.file_name), ''), v_doc.title, 'document'),
      'mime_type', coalesce(nullif(trim(v_doc.mime_type), ''), 'application/octet-stream'),
      'legacy_drive_file_id', coalesce(v_doc.legacy_drive_file_id, ''),
      'can_save', not coalesce(v_doc.is_unsigned, false)
    );
  end if;

  select * into v_old from public.document_old_files where id = p_id;
  if v_old.id is not null then
    v_can := public.is_admin()
      or public.is_role_holder()
      or exists (
        select 1 from public.documents pd
        where pd.id = v_old.document_id
          and (
            public.is_office_head_of(v_email, coalesce(nullif(trim(pd.office), ''), 'DIET'))
            or lower(trim(coalesce(pd.uploaded_by_email, ''))) = v_email
            or public._doc_linked_to_user_action(pd.id, v_email)
          )
      )
      or public.can_view_document(v_old.document_id);
    if not v_can then
      return jsonb_build_object('found', false);
    end if;
    return jsonb_build_object(
      'found', true,
      'source', 'old_file',
      'r2_key', coalesce(v_old.r2_key, ''),
      'title', coalesce(v_old.file_name, 'Earlier file'),
      'name', coalesce(nullif(trim(v_old.file_name), ''), 'earlier-file'),
      'mime_type', coalesce(nullif(trim(v_old.mime_type), ''), 'application/octet-stream'),
      'legacy_drive_file_id', coalesce(v_old.legacy_drive_file_id, ''),
      'can_save', true
    );
  end if;

  return jsonb_build_object('found', false);
end;
$function$;
CREATE OR REPLACE FUNCTION public.get_members_page_data()
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_email text := lower(trim(public.current_user_email()));
  v_is_admin boolean := public.is_admin() or public.is_role_manager();
  v_me_row public.staff%rowtype;
  v_head record;
  v_school_staff jsonb := null;
  v_cats jsonb;
  v_blocks jsonb;
  v_ivs text[];
  v_ivs_json jsonb;
  v_staff_list jsonb;
  v_waiting_list jsonb;
  v_role text := coalesce(public.user_staff_role(v_email), '');
  v_can_dir boolean;
  v_office_label text;
  v_office_obj jsonb := null;
  v_office_docs jsonb := '{}'::jsonb;
  v_docs jsonb := '[]'::jsonb;
  v_manage_can jsonb := '{}'::jsonb;
  v_like_counts jsonb := '{}'::jsonb;
  v_like_mine jsonb := '{}'::jsonb;
  v_coords jsonb := '[]'::jsonb;
  v_clerks jsonb := jsonb_build_object('diary', '[]'::jsonb, 'despatch', '[]'::jsonb);
  v_head_office text := '';
  v_head_offices text[] := public._user_head_offices(v_email);
  v_trails_obj jsonb;
begin
  select * into v_me_row from public.staff where lower(trim(email)) = v_email order by added_at asc limit 1;
  if v_me_row.id is null and not v_is_admin then
    raise exception 'Your account is not registered with DIET Chamba.';
  end if;

  select coalesce(jsonb_agg(name order by name), '[]'::jsonb) into v_cats from public.categories;
  select coalesce(jsonb_agg(name order by name), '[]'::jsonb) into v_blocks from public.blocks;
  select coalesce(jsonb_agg(jsonb_build_object(
    'name', r.name, 'coordinator', coalesce(r.coordinator, ''), 'designation', coalesce(r.designation, ''),
    'phone', coalesce(r.phone, ''), 'email', coalesce(r.email, '')
  ) order by lower(r.name)), '[]'::jsonb) into v_ivs_json from public.interventions_resolved r;

  v_can_dir := v_is_admin or coalesce(v_me_row.group_name, '') = 'DEOs';
  v_head_office := trim(coalesce(v_me_row.office_head_of, ''));
  v_trails_obj := public._build_letter_trails(v_email, v_is_admin);

  select * into v_head from public.current_staff_head_info() limit 1;
  if v_head.office is not null and v_head.office <> 'DIET' then
    select coalesce(array_agg(name order by lower(name)), array[]::text[]) into v_ivs from public.interventions;

    select coalesce(jsonb_agg(jsonb_build_object(
      'email', s.email, 'name', coalesce(s.name, s.email), 'designation', coalesce(s.designation, ''),
      'mobile', coalesce(s.mobile, ''), 'interventions', coalesce(public._split_interventions(s.school_interventions), array[]::text[]),
      'canRemove', lower(trim(s.email)) <> v_email and public.is_added_by_head(s.source)
    ) order by lower(coalesce(nullif(trim(s.name), ''), s.email))), '[]'::jsonb)
    into v_staff_list
    from public.staff s
    where lower(trim(s.email)) not like 'no-email:%'
      and (
        (coalesce(v_head.udise, '') <> '' and public.udise_key(s.udise) = public.udise_key(v_head.udise))
        or (v_head.office like 'BPO:%' and s.group_name = 'BPOs' and lower(trim(coalesce(s.block, ''))) = lower(trim(coalesce(v_head.blk, ''))))
        or (v_head.office like 'BEEO:%' and s.group_name = 'BEEOs' and lower(trim(coalesce(s.block, ''))) = lower(trim(coalesce(v_head.blk, ''))))
      );

    if coalesce(v_head.udise, '') <> '' then
      select coalesce(jsonb_agg(jsonb_build_object(
        'name', t.name, 'designation', coalesce(t.designation, ''), 'mobile', coalesce(t.mobile, ''), 'email', coalesce(t.email, '')
      ) order by lower(t.name)), '[]'::jsonb)
      into v_waiting_list
      from public.teachers_to_add t
      where public.udise_key(t.udise_code) = public.udise_key(v_head.udise)
        and not exists (
          select 1 from public.staff s where public.udise_key(s.udise) = public.udise_key(v_head.udise)
            and ((coalesce(trim(t.national_code), '') <> '' and trim(coalesce(s.national_code, '')) = trim(t.national_code)) or public.same_name(s.name, t.name))
        );
    else
      v_waiting_list := '[]'::jsonb;
    end if;

    v_school_staff := jsonb_build_object(
      'word', coalesce(nullif(v_head.word, ''), 'school'),
      'school', coalesce(nullif(v_head.school, ''), public._office_label_full(v_head.office)),
      'both', coalesce(array_length(v_head.offices, 1), 0) > 1,
      'interventions', to_jsonb(v_ivs),
      'staff', v_staff_list,
      'waiting', v_waiting_list
    );
  end if;

  if v_head_office <> '' then
    if v_head_office = 'DIET' then
      select coalesce(jsonb_agg(jsonb_build_object(
        'name', s.name, 'designation', s.designation, 'phone', s.phone, 'email', s.email
      ) order by lower(s.name)), '[]'::jsonb)
      into v_coords
      from (
        select distinct on (lower(trim(name)))
          trim(name) as name, coalesce(designation, '') as designation, coalesce(mobile, '') as phone,
          case when lower(email) like 'no-email:%' then '' else coalesce(email, '') end as email
        from public.staff where trim(coalesce(name, '')) <> '' and coalesce(group_name, '') in ('DIET', '')
        order by lower(trim(name)), added_at asc
      ) s;
      select jsonb_build_object(
        'diary', coalesce((select jsonb_agg(jsonb_build_object('name', coalesce(nullif(trim(s.name), ''), s.email), 'email', lower(trim(s.email))))
          from public.staff s where s.group_name = 'DIET' and lower(trim(s.email)) not like 'no-email:%' and lower(coalesce(s.designation, '')) like '%diary%'), '[]'::jsonb),
        'despatch', '[]'::jsonb
      ) into v_clerks;
    end if;

    v_office_obj := jsonb_build_object(
      'name', public._office_label_full(v_head_office),
      'isDiet', v_head_office = 'DIET',
      'categories', v_cats,
      'interventions', v_ivs_json,
      'coordinators', v_coords,
      'clerks', v_clerks,
      'staff', coalesce((
        select jsonb_agg(jsonb_build_object(
          'email', lower(trim(s.email)), 'name', coalesce(nullif(trim(s.name), ''), s.email), 'designation', coalesce(s.designation, '')
        ) order by lower(coalesce(nullif(trim(s.name), ''), s.email)))
        from public.staff s
        where lower(trim(s.email)) not like 'no-email:%' and lower(trim(s.email)) <> v_email
          and ((v_head_office = 'DIET' and coalesce(s.group_name, '') = 'DIET')
               or (v_head_office <> 'DIET' and public.staff_office_key(s.role, s.group_name, s.block, s.udise) = v_head_office))
      ), '[]'::jsonb)
    );

    select coalesce(jsonb_object_agg(d.id::text, jsonb_build_object(
      'status', coalesce(nullif(trim(d.status), ''), 'Draft'),
      'visibility', coalesce(nullif(trim(d.visibility), ''), 'Private'),
      'who', case
        when array_length(coalesce(d.office_staff_allowed, array[]::text[]), 1) is null
             and (d.audience is null or d.audience like '%Own office%' or d.audience like '%DIET%') then 'staff'
        when d.office_staff_allowed = array['Head only'] then 'head'
        when coalesce(array_length(d.office_staff_allowed, 1), 0) > 0 then 'chosen'
        else 'groups'
      end,
      'emails', to_jsonb(coalesce(array_remove(d.office_staff_allowed, 'Head only'), array[]::text[])),
      'groups', to_jsonb(public.parse_csv_list(d.audience)),
      'locked', coalesce(trim(d.private_set_by), '') <> '' and not (v_is_admin or lower(trim(d.private_set_by)) = v_email),
      'period', public._window_text(d.visible_from, d.visible_until)
    )), '{}'::jsonb)
    into v_office_docs
    from public.documents d
    where coalesce(nullif(trim(d.office), ''), 'DIET') = any(v_head_offices);
  end if;

  -- Visible documents including delivered letters (letter_deliveries) & action-linked letters
  select coalesce(jsonb_agg(jsonb_build_object(
    'id', d.id::text,
    'serial', coalesce(d.serial_no, ''),
    'title', coalesce(d.title, ''),
    'category', coalesce(d.category, ''),
    'referenceNumber', coalesce(d.reference_number, ''),
    'issueDate', case when d.issue_date is not null then to_char(d.issue_date at time zone 'Asia/Kolkata', 'DD-MM-YYYY') else '' end,
    'issueDateIso', case when d.issue_date is not null then to_char(d.issue_date at time zone 'Asia/Kolkata', 'YYYY-MM-DD') else '' end,
    'description', coalesce(d.description, ''),
    'intervention', coalesce(d.intervention, ''),
    'coordinator', coalesce(d.coordinator, ''),
    'addressedTo', coalesce(d.addressed_to, ''),
    'sender', coalesce(d.sender, ''),
    'office', public._office_label_full(coalesce(nullif(trim(d.office), ''), 'DIET')),
    'visibility', coalesce(nullif(trim(d.visibility), ''), 'Private'),
    'status', coalesce(nullif(trim(d.status), ''), 'Draft'),
    'isPublic', coalesce(d.visibility, 'Private') = 'All users',
    'unsigned', case when coalesce(d.is_unsigned, false) then 'new' else '' end,
    'waiting', public.is_waiting_document(d.id),
    'received', public._doc_delivered_to_user(d.id, v_email),
    'through', coalesce((
      select public._office_label_full(ld.forwarded_by_office)
      from public.letter_deliveries ld
      where ld.document_id = d.id and ld.offices && public._user_office_keys(v_email)
      order by ld.delivered_at desc limit 1
    ), ''),
    'charge', case when public._doc_delivered_to_user(d.id, v_email) then coalesce((
      select public._office_label_full(ok) from public.letter_deliveries ld, unnest(ld.offices) ok
      where ld.document_id = d.id and ok = any(public._user_office_keys(v_email)) limit 1
    ), '') else '' end,
    'altUrl', coalesce(d.alternate_link, ''),
    'uploadedBy', public._staff_name(d.uploaded_by_email),
    'uploaderEmail', coalesce(d.uploaded_by_email, ''),
    'uploadedAt', to_char(d.uploaded_at at time zone 'Asia/Kolkata', 'DD Mon YYYY HH24:MI'),
    'uploadedAtIso', to_char(d.uploaded_at at time zone 'Asia/Kolkata', 'YYYY-MM-DD'),
    'viewUrl', case when coalesce(d.is_unsigned, false) then '' else 'https://drive.google.com/file/d/' || d.id::text || '/view' end,
    'downloadUrl', case when coalesce(d.is_unsigned, false) then '' else 'https://drive.google.com/uc?export=download&id=' || d.id::text end,
    'enclosures', coalesce((
      select jsonb_agg(jsonb_build_object(
        'id', e.id::text, 'no', 'E' || e.rn::text, 'title', coalesce(e.title, e.file_name, 'Enclosure'),
        'url', 'https://drive.google.com/file/d/' || e.id::text || '/view',
        'visibility', coalesce(nullif(trim(e.visibility), ''), 'Private')
      ) order by e.rn)
      from (
        select e2.*, row_number() over (order by e2.uploaded_at asc, e2.id asc) as rn
        from public.documents e2
        where e2.enclosure_of = d.id and (v_is_admin or public.can_view_document(e2.id) or public._doc_delivered_to_user(d.id, v_email))
      ) e
    ), '[]'::jsonb),
    'assigned', coalesce((
      select jsonb_agg(t) from jsonb_array_elements(coalesce(v_trails_obj->'trails'->d.id::text, '[]'::jsonb)) t
      where coalesce((t->>'assigned')::boolean, false)
    ), '[]'::jsonb),
    'finished', coalesce((
      select jsonb_agg(t) from jsonb_array_elements(coalesce(v_trails_obj->'trails'->d.id::text, '[]'::jsonb)) t
      where not coalesce((t->>'assigned')::boolean, false)
    ), '[]'::jsonb),
    'trail', '[]'::jsonb
  ) order by d.uploaded_at desc), '[]'::jsonb)
  into v_docs
  from public.documents d
  where d.enclosure_of is null
    and not ((v_trails_obj->'uploads') ? d.id::text)
    and (
      v_is_admin
      or (coalesce(nullif(trim(d.office), ''), 'DIET') = any(v_head_offices))
      or public._doc_delivered_to_user(d.id, v_email)
      or public._doc_linked_to_user_action(d.id, v_email)
      or (not coalesce(d.is_unsigned, false) and public.can_view_document(d.id))
    );

  select coalesce(jsonb_object_agg(d.id::text, jsonb_build_object(
    'edit', true,
    'publish', v_is_admin or (coalesce(nullif(trim(d.office), ''), 'DIET') = any(v_head_offices)),
    'remove', v_is_admin or coalesce(public.document_delete_stop(d.id), '') = '',
    'stop', coalesce(public.document_delete_stop(d.id), ''),
    'withWhom', '',
    'noReplace', coalesce(public.document_replace_stop(d.id), ''),
    'more', public._doc_admin_json(d)
  )), '{}'::jsonb)
  into v_manage_can
  from public.documents d
  where v_is_admin
     or (coalesce(nullif(trim(d.office), ''), 'DIET') = any(v_head_offices))
     or lower(trim(coalesce(d.uploaded_by_email, ''))) = v_email;

  select coalesce(jsonb_object_agg(document_id::text, cnt), '{}'::jsonb) into v_like_counts
  from (select document_id, count(*)::int as cnt from public.document_likes group by document_id) lc;
  select coalesce(jsonb_object_agg(document_id::text, true), '{}'::jsonb) into v_like_mine
  from public.document_likes where lower(trim(liked_by)) = v_email;

  v_office_label := case
    when coalesce(v_me_row.school, '') <> '' then v_me_row.school
    when coalesce(v_me_row.group_name, '') <> '' then v_me_row.group_name || case when coalesce(v_me_row.block, '') <> '' then ' (' || v_me_row.block || ')' else '' end
    else 'DIET Chamba'
  end;

  return jsonb_build_object(
    'stamp', public.get_change_stamp(),
    'email', v_email,
    'role', v_role,
    'groups', case when coalesce(v_me_row.group_name, '') <> '' then jsonb_build_array(v_me_row.group_name) else '[]'::jsonb end,
    'me', jsonb_build_object(
      'name', coalesce(nullif(trim(v_me_row.name), ''), v_email),
      'role', v_role,
      'designation', coalesce(v_me_row.designation, ''),
      'office', v_office_label,
      'head', v_head_office <> ''
    ),
    'categories', v_cats,
    'blocks', v_blocks,
    'documents', v_docs,
    'canAssign', v_is_admin or array_length(v_head_offices, 1) > 0,
    'canEditDirectory', v_can_dir,
    'office', v_office_obj,
    'officeDocs', v_office_docs,
    'manage', jsonb_build_object(
      'can', v_manage_can,
      'trails', coalesce(v_trails_obj->'trails', '{}'::jsonb),
      'likes', jsonb_build_object('counts', v_like_counts, 'mine', v_like_mine),
      'lists', jsonb_build_object('categories', v_cats, 'interventions', v_ivs_json, 'coordinators', v_coords, 'clerks', v_clerks)
    ),
    'schoolStaff', v_school_staff
  );
end;
$function$;
CREATE OR REPLACE FUNCTION public.get_my_letters_summary()
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_email text := lower(trim(public.current_user_email()));
  v_is_admin boolean := public.is_admin() or public.is_role_manager();
  v_role text := coalesce(public.user_staff_role(v_email), '');
  v_is_mgr boolean := v_is_admin or v_role = 'Publisher';
  v_is_clerk boolean := public.is_diet_clerk(v_email);
  v_me public.staff%rowtype;
  v_blocks jsonb;
  v_cats jsonb;
  v_sg jsonb := null;
  v_top jsonb := null;
  v_office_key text := '';
  v_head_offices text[] := public._user_head_offices(v_email);
  v_all_offices text[] := public._user_office_keys(v_email);
  v_items jsonb := '[]'::jsonb;
  v_owed jsonb := '[]'::jsonb;
  v_diary jsonb := '[]'::jsonb;
  v_register jsonb := '[]'::jsonb;
  v_offices_reg jsonb := '[]'::jsonb;
  v_to_sign jsonb := '[]'::jsonb;
  v_saved jsonb := '[]'::jsonb;
  v_unsigned_copies jsonb := '[]'::jsonb;
  v_forms jsonb := '[]'::jsonb;
  v_coords jsonb := '[]'::jsonb;
  v_reviewers jsonb := '[]'::jsonb;
  v_desp_clerks jsonb := '[]'::jsonb;
  v_my_heads jsonb := '[]'::jsonb;
  v_trackable jsonb := '[]'::jsonb;
  v_copy_to jsonb := '[]'::jsonb;
  v_ai_senders jsonb := '[]'::jsonb;
  v_ai_me jsonb := '[]'::jsonb;
  v_assign jsonb := null;
  v_primary_head text := '';
  v_second_head text := '';
  v_school_people jsonb := '[]'::jsonb;
  v_second_people jsonb := '[]'::jsonb;
  v_primary_word text := 'school';
  v_second_word text := 'office';
  v_off_key text;
  v_off_diary jsonb;
  v_off_reg jsonb;
  v_off_enter jsonb;
begin
  select * into v_me from public.staff where lower(trim(email)) = v_email order by added_at asc limit 1;
  select coalesce(jsonb_agg(name order by name), '[]'::jsonb) into v_blocks from public.blocks;
  select coalesce(jsonb_agg(name order by name), '[]'::jsonb) into v_cats from public.categories;

  -- Addressees from public.addressees (15 rows seeded)
  select coalesce(jsonb_agg(jsonb_build_object(
    'name', a.office,
    'action', coalesce(a.for_necessary_action, false),
    'block', coalesce(a.by_block, false)
  ) order by coalesce(a.sort_order, 999), lower(a.office)), '[]'::jsonb)
  into v_copy_to
  from public.addressees a;

  -- Coordinators (DIET staff + named coordinators)
  select coalesce(jsonb_agg(jsonb_build_object(
    'value', s.name,
    'name', s.name,
    'designation', s.designation,
    'phone', s.phone,
    'email', s.email,
    'interventions', '[]'::jsonb
  ) order by lower(s.name)), '[]'::jsonb)
  into v_coords
  from (
    select distinct on (lower(trim(name)))
      trim(name) as name,
      coalesce(designation, '') as designation,
      coalesce(mobile, '') as phone,
      case when lower(email) like 'no-email:%' then '' else lower(trim(coalesce(email, ''))) end as email
    from public.staff
    where trim(coalesce(name, '')) <> ''
      and coalesce(group_name, '') in ('DIET', '')
      and lower(trim(email)) not like 'no-email:%'
    order by lower(trim(name)), added_at asc
  ) s;

  -- Reviewers (Administrators & Publishers)
  select coalesce(jsonb_agg(jsonb_build_object(
    'value', lower(trim(s.email)),
    'name', coalesce(nullif(trim(s.name), ''), s.email),
    'designation', coalesce(s.designation, '')
  ) order by lower(coalesce(nullif(trim(s.name), ''), s.email))), '[]'::jsonb)
  into v_reviewers
  from public.staff s
  where s.role in ('Administrator', 'Publisher')
    and lower(trim(s.email)) not like 'no-email:%';

  -- Despatch clerks (DIET)
  select coalesce(jsonb_agg(jsonb_build_object(
    'name', coalesce(nullif(trim(s.name), ''), s.email),
    'email', lower(trim(s.email))
  )), '[]'::jsonb)
  into v_desp_clerks
  from public.staff s
  where s.group_name = 'DIET'
    and lower(trim(s.email)) not like 'no-email:%'
    and (lower(coalesce(s.designation, '')) like '%despatch%' or lower(coalesce(s.designation, '')) like '%dispatch%');

  -- My office heads (shown in print warning)
  select coalesce(jsonb_agg(coalesce(nullif(trim(s.name), ''), s.email)), '[]'::jsonb)
  into v_my_heads
  from public.staff s
  where lower(trim(s.email)) not like 'no-email:%'
    and s.office_head_of <> ''
    and s.office_head_of = any(v_all_offices);

  -- Assign config
  if v_is_mgr then
    v_assign := jsonb_build_object('mode', 'diet', 'word', 'office', 'people', v_coords);
  elsif array_length(v_head_offices, 1) > 0 then
    v_primary_head := v_head_offices[1];
    v_primary_word := case when v_primary_head like 'SCHOOL:%' then 'school' else 'office' end;
    select coalesce(jsonb_agg(jsonb_build_object(
      'value', lower(trim(s.email)),
      'name', coalesce(nullif(trim(s.name), ''), s.email),
      'designation', coalesce(s.designation, ''),
      'interventions', to_jsonb(public._split_interventions(s.school_interventions))
    ) order by lower(coalesce(nullif(trim(s.name), ''), s.email))), '[]'::jsonb)
    into v_school_people
    from public.staff s
    where lower(trim(s.email)) not like 'no-email:%'
      and lower(trim(s.email)) <> v_email
      and (
        (v_primary_head = 'DIET' and coalesce(s.group_name, '') = 'DIET')
        or (v_primary_head like 'SCHOOL:%' and public.udise_key(s.udise) = public.udise_key(substr(v_primary_head, 8)))
        or (v_primary_head like 'BPO:%' and s.group_name = 'BPOs' and lower(trim(coalesce(s.block, ''))) = lower(trim(substr(v_primary_head, 5))))
        or (v_primary_head like 'BEEO:%' and s.group_name = 'BEEOs' and lower(trim(coalesce(s.block, ''))) = lower(trim(substr(v_primary_head, 6))))
      );
    v_assign := jsonb_build_object('mode', 'school', 'word', v_primary_word, 'people', v_school_people);

    if array_length(v_head_offices, 1) > 1 then
      v_second_head := v_head_offices[2];
      v_second_word := case when v_second_head like 'SCHOOL:%' then 'school' else 'office' end;
      select coalesce(jsonb_agg(jsonb_build_object(
        'value', lower(trim(s.email)),
        'name', coalesce(nullif(trim(s.name), ''), s.email),
        'designation', coalesce(s.designation, ''),
        'interventions', to_jsonb(public._split_interventions(s.school_interventions))
      ) order by lower(coalesce(nullif(trim(s.name), ''), s.email))), '[]'::jsonb)
      into v_second_people
      from public.staff s
      where lower(trim(s.email)) not like 'no-email:%'
        and lower(trim(s.email)) <> v_email
        and (
          (v_second_head like 'BPO:%' and s.group_name = 'BPOs' and lower(trim(coalesce(s.block, ''))) = lower(trim(substr(v_second_head, 5))))
          or (v_second_head like 'BEEO:%' and s.group_name = 'BEEOs' and lower(trim(coalesce(s.block, ''))) = lower(trim(substr(v_second_head, 6))))
        );
      v_assign := v_assign || jsonb_build_object('second', jsonb_build_object('word', v_second_word, 'people', v_second_people));
    end if;
  end if;

  -- Visible letter_actions items
  select coalesce(jsonb_agg(public._letter_item_json(la, v_email, v_is_admin, v_is_mgr, v_is_clerk) order by la.assigned_at desc), '[]'::jsonb)
  into v_items
  from public.letter_actions la
  where v_is_mgr
     or v_is_admin
     or lower(trim(coalesce(la.assignee_email, ''))) = v_email
     or lower(trim(coalesce(la.assigned_by, ''))) = v_email
     or exists (
       select 1 from public.documents d
       where d.id = la.document_id
         and coalesce(nullif(trim(d.office), ''), 'DIET') = any(v_head_offices)
     );

  -- Letters where caller uploaded the doc and a missing enclosure was reported
  select coalesce(jsonb_agg(public._letter_item_json(la, v_email, v_is_admin, v_is_mgr, v_is_clerk)), '[]'::jsonb)
  into v_owed
  from public.letter_actions la
  join public.documents d on d.id = la.document_id
  where coalesce(la.receipt_issue, '') like '%Enclosure missing%'
    and lower(trim(coalesce(d.uploaded_by_email, ''))) = v_email;

  -- DIET registers (for managers and DIET clerks)
  if v_is_mgr or v_is_clerk then
    select coalesce(jsonb_agg(public._diary_row_json(dy) order by dy.entered_at desc), '[]'::jsonb)
    into v_diary
    from public.diary_register dy
    where coalesce(nullif(trim(dy.office), ''), 'DIET') = 'DIET';

    select coalesce(jsonb_agg(public._despatch_row_json(dr) order by dr.allotted_at desc), '[]'::jsonb)
    into v_register
    from public.despatch_register dr
    where coalesce(nullif(trim(dr.office), ''), 'DIET') = 'DIET';
  end if;

  -- Non-DIET office registers (for school heads, BPOs, BEEOs & their clerks)
  foreach v_off_key in array v_all_offices loop
    if v_off_key = 'DIET' then continue; end if;
    if not (v_off_key = any(v_head_offices) or public._is_office_clerk(v_email, v_off_key)) then continue; end if;

    select coalesce(jsonb_agg(public._diary_row_json(dy) order by dy.entered_at desc), '[]'::jsonb)
    into v_off_diary from public.diary_register dy where dy.office = v_off_key;

    select coalesce(jsonb_agg(public._despatch_row_json(dr) order by dr.allotted_at desc), '[]'::jsonb)
    into v_off_reg from public.despatch_register dr where dr.office = v_off_key;

    select coalesce(jsonb_agg(jsonb_build_object(
      'id', d.id::text,
      'serial', coalesce(d.serial_no, ''),
      'title', coalesce(d.title, ''),
      'reference', coalesce(d.reference_number, ''),
      'uploadedIso', to_char(d.uploaded_at at time zone 'Asia/Kolkata', 'YYYY-MM-DD')
    ) order by d.uploaded_at desc), '[]'::jsonb)
    into v_off_enter
    from public.documents d
    where d.enclosure_of is null
      and not coalesce(d.is_unsigned, false)
      and (d.office = v_off_key or exists (select 1 from public.letter_deliveries ld where ld.document_id = d.id and v_off_key = any(ld.offices)))
      and not exists (select 1 from public.diary_register dy where dy.document_id = d.id and dy.office = v_off_key);

    v_offices_reg := v_offices_reg || jsonb_build_array(jsonb_build_object(
      'office', v_off_key,
      'name', public._office_label_full(v_off_key),
      'diary', v_off_diary,
      'register', v_off_reg,
      'toEnter', v_off_enter
    ));
  end loop;

  -- Writer's own letters awaiting signed copy
  select coalesce(jsonb_agg(jsonb_build_object(
    'docId', lts.document_id::text,
    'title', coalesce(d.title, ''),
    'to', coalesce(d.addressed_to, ''),
    'serial', coalesce(d.serial_no, ''),
    'prefix', coalesce(lts.number_prefix, ''),
    'number', coalesce(lts.typed_number, ''),
    'dated', public._fmt_ist_date(coalesce(d.issue_date, lts.recorded_at)),
    'datedIso', to_char(coalesce(d.issue_date, lts.recorded_at) at time zone 'Asia/Kolkata', 'YYYY-MM-DD'),
    'upload', coalesce((lts.answers->>'upload')::boolean, false),
    'own', coalesce(lts.source, '') = 'plain'
  ) order by lts.recorded_at desc), '[]'::jsonb)
  into v_to_sign
  from public.letters_to_sign lts
  join public.documents d on d.id = lts.document_id
  where lts.signed_at is null
    and lower(trim(coalesce(lts.writer, ''))) = v_email;

  -- Saved drafts not yet printed
  select coalesce(jsonb_agg(jsonb_build_object(
    'key', sl.draft_key,
    'title', coalesce(nullif(sl.title, ''), 'Untitled draft'),
    'to', coalesce(sl.addressed_to, ''),
    'itemId', coalesce(sl.item_id::text, ''),
    'docId', coalesce(sl.document_id::text, ''),
    'at', to_char(sl.saved_at at time zone 'Asia/Kolkata', 'DD Mon YYYY HH24:MI')
  ) order by sl.saved_at desc), '[]'::jsonb)
  into v_saved
  from public.saved_letters sl
  where lower(trim(coalesce(sl.writer, ''))) = v_email;

  -- Unsigned copies list (Admins only)
  if v_is_admin then
    select coalesce(jsonb_agg(jsonb_build_object(
      'docId', lts.document_id::text,
      'title', coalesce(d.title, ''),
      'serial', coalesce(d.serial_no, ''),
      'writer', public._staff_name(lts.writer),
      'to', coalesce(d.addressed_to, ''),
      'dated', public._fmt_ist_date(coalesce(d.issue_date, lts.recorded_at))
    ) order by lts.recorded_at desc), '[]'::jsonb)
    into v_unsigned_copies
    from public.letters_to_sign lts
    join public.documents d on d.id = lts.document_id
    where lts.signed_at is null;
  end if;

  -- Letter Google Forms owned by user or Admin
  select coalesce(jsonb_agg(jsonb_build_object(
    'id', lf.form_id,
    'title', coalesce(lf.title, 'Form'),
    'url', coalesce(lf.link, ''),
    'answers', case when coalesce(lf.answers_id, '') <> '' then 'https://docs.google.com/spreadsheets/d/' || lf.answers_id else coalesce(lf.link, '') end,
    'at', public._fmt_ist_date(lf.created_at),
    'writer', public._staff_name(lf.writer)
  ) order by lf.created_at desc), '[]'::jsonb)
  into v_forms
  from public.letter_forms lf
  where v_is_admin or lower(trim(coalesce(lf.writer, ''))) = v_email;

  -- Trackable documents for DIET assign dropdown
  if v_is_mgr then
    select coalesce(jsonb_agg(jsonb_build_object(
      'id', d.id::text,
      'title', coalesce(d.title, ''),
      'reference', coalesce(d.reference_number, ''),
      'issueDate', public._fmt_ist_date(d.issue_date),
      'uploadedIso', to_char(d.uploaded_at at time zone 'Asia/Kolkata', 'YYYY-MM-DD'),
      'fromInbox', false
    ) order by d.uploaded_at desc), '[]'::jsonb)
    into v_trackable
    from (
      select * from public.documents
      where enclosure_of is null and not coalesce(is_unsigned, false)
      order by uploaded_at desc
      limit 300
    ) d;
  end if;

  -- Senders metadata (used for letterhead management + despatch number hints)
  foreach v_off_key in array v_all_offices loop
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

  -- School groups bootstrap
  if v_is_admin or coalesce(v_me.group_name, '') in ('DIET', 'BPOs', 'BEEOs', 'GSSS') then
    v_office_key := case
      when v_is_admin or coalesce(v_me.group_name, '') = 'DIET' then 'DIET'
      when coalesce(v_me.second_charge, '') <> '' then v_me.second_charge
      else public.staff_office_key(v_me.role, v_me.group_name, v_me.block, v_me.udise)
    end;
    if coalesce(v_me.group_name, '') = 'GSSS' and coalesce(v_me.second_charge, '') = '' and coalesce(v_me.udise, '') <> '' then
      v_top := jsonb_build_object(
        'kind', 'GSSS',
        'udise', public.udise_key(v_me.udise),
        'name', coalesce(nullif(v_me.school, ''), 'GSSS'),
        'ref', coalesce(nullif(v_me.school, ''), 'GSSS')
      );
    end if;
    v_sg := jsonb_build_object(
      'office', v_office_key,
      'block', coalesce(v_me.block, ''),
      'own', coalesce((
        select jsonb_agg(jsonb_build_object(
          'id', id::text, 'name', name, 'line', 'Group: ' || name, 'schools', school_udises
        ) order by lower(name))
        from public.school_groups where deleted_at is null and office = v_office_key
      ), '[]'::jsonb),
      'not', '[]'::jsonb,
      'top', v_top,
      'sign', jsonb_build_array(coalesce(nullif(v_me.name, ''), v_email), coalesce(v_me.designation, ''))
    );
  end if;

  return jsonb_build_object(
    'stamp', public.get_change_stamp(),
    'email', v_email,
    'isAdmin', v_is_admin,
    'isManager', v_is_mgr,
    'isClerk', v_is_clerk,
    'assign', v_assign,
    'looks', false,
    'canUseAi', false,
    'maxFiles', 6,
    'items', v_items,
    'owed', v_owed,
    'diary', v_diary,
    'register', v_register,
    'offices', v_offices_reg,
    'forms', v_forms,
    'savedLetters', v_saved,
    'unsignedCopies', v_unsigned_copies,
    'toSign', v_to_sign,
    'receiptProblems', '["Not my subject","Enclosure missing","Not signed","Not legible"]'::jsonb,
    'blocks', v_blocks,
    'categories', v_cats,
    'coordinators', v_coords,
    'reviewers', v_reviewers,
    'myHeads', v_my_heads,
    'aiSenders', v_ai_senders,
    'aiKinds', '["Reply to the letter","Directions / instructions to offices or schools","Request for information / data"]'::jsonb,
    'aiCopyTo', v_copy_to,
    'aiMe', v_ai_me,
    'kinds', '["Reply","Directions / circular","Reminder","Office order","Request for information","Other"]'::jsonb,
    'newKinds', '["Letter to an office","Letter to block / school officials","Request for information / data"]'::jsonb,
    'trackable', v_trackable,
    'priorities', '["Ordinary","Urgent","Most Immediate","Immediate","Time-bound"]'::jsonb,
    'diaryModes', '["Post","Hand","Email","WhatsApp","Portal","Website"]'::jsonb,
    'despatchModes', '["Post","Hand","Email","WhatsApp","Portal"]'::jsonb,
    'despatchClerks', v_desp_clerks,
    'schoolGroups', v_sg
  );
end;
$function$;
CREATE OR REPLACE FUNCTION public.get_school_groups_data()
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_email text := lower(trim(public.current_user_email()));
  v_is_admin boolean := public.is_admin() or public.is_role_manager();
  v_me public.staff%rowtype;
  v_office_key text;
  v_schools jsonb;
  v_own jsonb;
begin
  select * into v_me from public.staff where lower(trim(email)) = v_email order by added_at asc limit 1;
  v_office_key := case
    when v_is_admin or coalesce(v_me.group_name, '') = 'DIET' then 'DIET'
    when coalesce(v_me.second_charge, '') <> '' then v_me.second_charge
    else coalesce(public.staff_office_key(v_me.role, v_me.group_name, v_me.block, v_me.udise), '')
  end;

  select coalesce(jsonb_agg(jsonb_build_object(
    'udise', public.udise_key(s.udise_code),
    'name', s.school_name,
    'ref', s.school_name,
    'kind', coalesce(s.school_type, ''),
    'block', coalesce(s.block, ''),
    'up', coalesce(public.udise_key(s.reports_to), ''),
    'head', coalesce(s.head_name, ''),
    'mobile', coalesce(s.whatsapp_number, ''),
    'email', coalesce(s.email, ''),
    'signIn', exists (select 1 from public.staff st where public.udise_key(st.udise) = public.udise_key(s.udise_code) and lower(trim(st.email)) not like 'no-email:%'),
    'marks', array_remove(array[
      case when lower(coalesce(s.pm_shri, '')) = 'yes' then 'PMSHRI' end,
      case when lower(coalesce(s.cbse, '')) = 'yes' then 'CBSE' end,
      case when lower(coalesce(s.kgbv_hostel, '')) = 'yes' then 'KGBVSCHOOL' end
    ], null),
    'line', s.school_name || case when coalesce(s.block, '') <> '' then ', ' || s.block else '' end
  ) order by lower(coalesce(s.block, '')), lower(s.school_name)), '[]'::jsonb)
  into v_schools
  from public.schools s
  where v_is_admin or coalesce(v_me.group_name, '') = 'DIET'
     or lower(trim(coalesce(s.block, ''))) = lower(trim(coalesce(v_me.block, '')));

  select coalesce(jsonb_agg(jsonb_build_object(
    'id', g.id::text,
    'name', g.name,
    'line', 'Group: ' || g.name,
    'schools', g.school_udises
  ) order by lower(g.name)), '[]'::jsonb)
  into v_own
  from public.school_groups g
  where g.deleted_at is null and g.office = v_office_key;

  return jsonb_build_object('schools', v_schools, 'offices', '[]'::jsonb, 'own', v_own);
end;
$function$;
CREATE OR REPLACE FUNCTION public.get_special_r2_access(p_kind text, p_ref text, p_sub text DEFAULT ''::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_email text := lower(trim(coalesce(public.current_user_email(), '')));
  v_is_admin boolean := public.is_admin() or public.is_role_manager();
  v_dr public.despatch_register%rowtype;
  v_doc public.documents%rowtype;
  v_lts public.letters_to_sign%rowtype;
  v_sl public.saved_letters%rowtype;
  v_lh public.office_letterheads%rowtype;
  v_f jsonb;
  v_can boolean := false;
begin
  if v_email = '' then
    return jsonb_build_object('found', false, 'error', 'Unauthorized');
  end if;

  if p_kind = 'letterhead' then
    if not (v_is_admin or public.is_office_head_of(v_email, p_ref) or p_ref = any(public._user_office_keys(v_email))) then
      return jsonb_build_object('found', false, 'error', 'Access denied.');
    end if;
    select * into v_lh from public.office_letterheads where office = p_ref;
    if v_lh.office is null then
      return jsonb_build_object('found', false);
    end if;
    return jsonb_build_object('found', true, 'r2_key', v_lh.r2_key, 'name', 'letterhead.png', 'title', 'Letterhead', 'mime_type', 'image/png', 'can_save', true);
  end if;

  if p_kind = 'saved_file' then
    select * into v_sl from public.saved_letters where draft_key = p_ref and lower(trim(coalesce(writer, ''))) = v_email;
    if v_sl.draft_key is null then
      return jsonb_build_object('found', false, 'error', 'Saved draft not found.');
    end if;
    select elem into v_f
    from jsonb_array_elements(coalesce(v_sl.files, '[]'::jsonb)) elem
    where elem->>'id' = p_sub
    limit 1;
    if v_f is null or coalesce(v_f->>'r2Key', '') = '' then
      return jsonb_build_object('found', false, 'error', 'Saved attachment not found.');
    end if;
    return jsonb_build_object(
      'found', true,
      'r2_key', v_f->>'r2Key',
      'name', coalesce(nullif(v_f->>'name', ''), 'attachment'),
      'title', coalesce(nullif(v_f->>'title', ''), 'Attachment'),
      'mime_type', coalesce(nullif(v_f->>'mimeType', ''), 'application/octet-stream'),
      'can_save', true
    );
  end if;

  if p_kind in ('despatch_soft', 'despatch_signed', 'despatch_draft') then
    select * into v_dr from public.despatch_register
    where id::text = p_ref or document_id::text = p_ref
    order by allotted_at desc limit 1;
    if v_dr.id is null then
      return jsonb_build_object('found', false, 'error', 'Register entry not found.');
    end if;
    v_can := v_is_admin
      or public.is_diet_clerk(v_email)
      or public._is_office_clerk(v_email, v_dr.office)
      or public.is_office_head_of(v_email, v_dr.office)
      or (v_dr.document_id is not null and (
            public._doc_linked_to_user_action(v_dr.document_id, v_email)
            or public._doc_delivered_to_user(v_dr.document_id, v_email)
            or public.can_view_document(v_dr.document_id)
          ));
    if not v_can then
      return jsonb_build_object('found', false, 'error', 'Access denied.');
    end if;
    if p_kind = 'despatch_soft' then
      return jsonb_build_object(
        'found', coalesce(v_dr.soft_copy_r2_key, '') <> '' or coalesce(v_dr.legacy_soft_copy_file_id, '') <> '',
        'r2_key', coalesce(v_dr.soft_copy_r2_key, ''),
        'legacy_drive_file_id', coalesce(v_dr.legacy_soft_copy_file_id, ''),
        'name', coalesce(nullif(v_dr.subject, ''), 'soft-copy') || '.pdf',
        'title', 'Soft copy: ' || coalesce(v_dr.subject, ''),
        'mime_type', 'application/pdf',
        'can_save', true
      );
    elsif p_kind = 'despatch_signed' then
      return jsonb_build_object(
        'found', coalesce(v_dr.signed_r2_key, '') <> '' or coalesce(v_dr.legacy_signed_file_id, '') <> '',
        'r2_key', coalesce(v_dr.signed_r2_key, ''),
        'legacy_drive_file_id', coalesce(v_dr.legacy_signed_file_id, ''),
        'name', coalesce(nullif(v_dr.subject, ''), 'final-letter') || '.pdf',
        'title', 'Final letter: ' || coalesce(v_dr.subject, ''),
        'mime_type', 'application/pdf',
        'can_save', true
      );
    else
      if v_dr.document_id is not null then select * into v_doc from public.documents where id = v_dr.document_id; end if;
      return jsonb_build_object(
        'found', coalesce(nullif(v_dr.draft_r2_key, ''), nullif(v_doc.r2_key, ''), '') <> '',
        'r2_key', coalesce(nullif(v_dr.draft_r2_key, ''), v_doc.r2_key, ''),
        'name', coalesce(nullif(v_doc.file_name, ''), 'letter.pdf'),
        'title', coalesce(v_dr.subject, v_doc.title, 'Letter'),
        'mime_type', coalesce(nullif(v_doc.mime_type, ''), 'application/pdf'),
        'can_save', true
      );
    end if;
  end if;

  if p_kind in ('own_letter', 'unsigned_copy') then
    select * into v_doc from public.documents where id::text = p_ref;
    if v_doc.id is null then
      return jsonb_build_object('found', false, 'error', 'Document not found.');
    end if;
    select * into v_lts from public.letters_to_sign where document_id = v_doc.id limit 1;
    if p_kind = 'unsigned_copy' then
      if not v_is_admin then
        return jsonb_build_object('found', false, 'error', 'Only Administrators can open unsigned copies.');
      end if;
    else
      if not (v_is_admin or lower(trim(coalesce(v_lts.writer, v_doc.uploaded_by_email, ''))) = v_email) then
        return jsonb_build_object('found', false, 'error', 'Only the writer can edit this letter.');
      end if;
    end if;
    return jsonb_build_object(
      'found', true,
      'r2_key', coalesce(v_doc.r2_key, ''),
      'legacy_drive_file_id', coalesce(v_doc.legacy_drive_file_id, ''),
      'name', coalesce(nullif(v_doc.file_name, ''), 'letter.pdf'),
      'title', coalesce(v_doc.title, 'Unsigned copy'),
      'mime_type', coalesce(nullif(v_doc.mime_type, ''), 'application/pdf'),
      'can_save', p_kind <> 'unsigned_copy'
    );
  end if;

  return jsonb_build_object('found', false, 'error', 'Unknown file kind.');
end;
$function$;
CREATE OR REPLACE FUNCTION public.handle_new_user()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$ begin insert into public.profiles (id, email, full_name) values (new.id, new.email, new.raw_user_meta_data->>'full_name') on conflict (id) do update set email = excluded.email, full_name = excluded.full_name; return new; end; $function$;
CREATE OR REPLACE FUNCTION public.has_role_private_ancestor(p_doc_id uuid)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  with recursive edges(child_id, parent_id) as (
    select d.id, d.enclosure_of
    from public.documents d
    where d.enclosure_of is not null
    union
    select la.reply_document_id, la.document_id
    from public.letter_actions la
    where la.document_id is not null and la.reply_document_id is not null
    union
    select r_id, la.document_id
    from public.letter_actions la,
         unnest(coalesce(la.reply_document_ids, '{}')) as r_id
    where la.document_id is not null and r_id is not null
  ),
  ancestors(id, depth) as (
    select p_doc_id, 0
    union
    select e.parent_id, a.depth + 1
    from ancestors a
    join edges e on e.child_id = a.id
    where a.depth < 10
  )
  select exists (
    select 1 from ancestors a
    join public.documents d on d.id = a.id
    where d.id <> p_doc_id
      and d.visibility <> 'All users'
      and coalesce(trim(d.private_set_by), '') <> 'Office'
  );
$function$;
CREATE OR REPLACE FUNCTION public.heads_block_office(p_email text)
 RETURNS boolean
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_email text := lower(trim(coalesce(p_email, '')));
  v_grp text;
  v_desig text;
  v_src text;
  v_role text;
  v_off text;
  v_others integer;
begin
  select trim(coalesce(s.group_name,'')), trim(coalesce(s.designation,'')),
         trim(coalesce(s.source,'')), trim(coalesce(s.role,'')),
         public.staff_office_key(s.role, s.group_name, s.block, s.udise)
    into v_grp, v_desig, v_src, v_role, v_off
  from public.staff s
  where lower(trim(s.email)) = v_email and public.is_valid_email(s.email)
  limit 1;

  if v_grp is null or v_role <> '' or v_grp not in ('BPOs', 'BEEOs') or v_off = '' then
    return false;
  end if;
  if v_desig <> '' then
    return public.is_head_designation(v_grp, v_desig);
  end if;
  if public.is_added_by_head(v_src) or public.charge_holder_exists(v_off) then
    return false;
  end if;
  select count(*) into v_others
  from public.staff s
  where trim(coalesce(s.role, '')) = ''
    and public.is_valid_email(s.email)
    and public.staff_office_key(s.role, s.group_name, s.block, s.udise) = v_off
    and not public.is_added_by_head(s.source);
  return v_others = 1;
end;
$function$;
CREATE OR REPLACE FUNCTION public.hostel_key(v text)
 RETURNS text
 LANGUAGE plpgsql
 IMMUTABLE
AS $function$
declare
  u text := public.udise_key(v);
begin
  if u = '' then return ''; end if;
  return 'SCHOOL:9' || substr(u, 2);
end;
$function$;
CREATE OR REPLACE FUNCTION public.import_directory_entries(p_rows jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  r jsonb;
  v_idx int := 1;
  v_ok int := 0;
  v_errs jsonb := '[]'::jsonb;
begin
  for r in select * from jsonb_array_elements(coalesce(p_rows, '[]'::jsonb)) loop
    v_idx := v_idx + 1;
    begin
      perform public.save_directory_entry(r);
      v_ok := v_ok + 1;
    exception when others then
      v_errs := v_errs || jsonb_build_array(jsonb_build_object('row', coalesce((r->>'sheetRow')::int, v_idx), 'message', sqlerrm));
    end;
  end loop;
  return public.get_directory_data() || jsonb_build_object(
    'errors', v_errs,
    'message', v_ok || ' saved' || case when jsonb_array_length(v_errs) > 0 then ', ' || jsonb_array_length(v_errs) || ' skipped (see below).' else '.' end
  );
end;
$function$;
CREATE OR REPLACE FUNCTION public.is_added_by_head(p_source text)
 RETURNS boolean
 LANGUAGE sql
 IMMUTABLE
AS $function$
  select trim(coalesce(p_source, '')) in ('School head', 'Office head');
$function$;
CREATE OR REPLACE FUNCTION public.is_admin()
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select exists (
    select 1 from public.user_groups ug
    join public.groups g on g.id = ug.group_id
    where ug.user_id = auth.uid() and g.name = 'Admins'
  )
  or exists (
    select 1 from public.staff s
    where lower(trim(s.email)) = public.current_user_email()
      and public.is_valid_email(s.email)
      and lower(trim(coalesce(s.role, ''))) = 'administrator'
  );
$function$;
CREATE OR REPLACE FUNCTION public.is_diet_clerk(p_email text DEFAULT current_user_email())
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select exists (
    select 1 from public.interventions i
    where lower(trim(i.email)) = lower(trim(coalesce(p_email, '')))
      and i.name ~* '(diary|despatch|dispatch)'
  )
  or exists (
    select 1 from public.staff s
    where lower(trim(s.email)) = lower(trim(coalesce(p_email, '')))
      and public.is_valid_email(s.email)
      and (trim(coalesce(s.role, '')) <> '' or trim(coalesce(s.group_name, '')) = 'DIET')
      and coalesce(s.designation, '') ~* '(diary|despatch|dispatch)'
  );
$function$;
CREATE OR REPLACE FUNCTION public.is_head_designation(p_group text, p_designation text)
 RETURNS boolean
 LANGUAGE plpgsql
 IMMUTABLE
AS $function$
declare
  v_desig text := trim(coalesce(p_designation, ''));
  v_words text;
begin
  if v_desig = '' then return false; end if;
  v_words := case trim(coalesce(p_group, ''))
    when 'DIET' then 'principal'
    when 'DPO' then 'd\.?[[:space:]]?p\.?[[:space:]]?o|district[[:space:]]+project[[:space:]]+officer|deputy[[:space:]]+director'
    when 'KGBV Wardens' then '(hostel[[:space:]]+)?warden'
    when 'BPOs' then 'b\.?[[:space:]]?p\.?[[:space:]]?o|block[[:space:]]+(project|programme?)[[:space:]]+officer'
    when 'BEEOs' then 'b\.?[[:space:]]?e\.?[[:space:]]?(e\.?[[:space:]]?)?o|block[[:space:]]+((elementary|primary)[[:space:]]+)?education[[:space:]]+officer'
    else '((centre|center|central)[[:space:]]+)?head[[:space:]]*-?[[:space:]]*(master|mistress|teacher)|principal|hm|cht|ht|in-?[[:space:]]?charge(?=[[:space:]]*($|[(,]?[[:space:]]*(gsss|ghs|gms|cgps|gps|(middle[[:space:]]+)?school)\y))'
  end;
  return v_desig ~* (
    '^(the[[:space:]]+)?((officiating|acting|offg\.?|i[[:space:]]?/[[:space:]]?c|in-?[[:space:]]?charge)[[:space:]]+)*('
    || v_words || ')\y(?![''’]s\y|[[:space:]]*(office|clerk))'
  );
end;
$function$;
CREATE OR REPLACE FUNCTION public.is_hostel_key(v text)
 RETURNS boolean
 LANGUAGE sql
 IMMUTABLE
AS $function$
  select coalesce(v, '') ~ '^(SCHOOL:)?9[0-9]{10}$';
$function$;
CREATE OR REPLACE FUNCTION public.is_in_office(p_email text, p_office text)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select exists (
    select 1 from public.staff s
    where lower(trim(s.email)) = lower(trim(coalesce(p_email, '')))
      and public.is_valid_email(s.email)
      and public.staff_office_key(s.role, s.group_name, s.block, s.udise) = coalesce(nullif(trim(p_office), ''), 'DIET')
  );
$function$;
CREATE OR REPLACE FUNCTION public.is_office_head_of(p_email text, p_office text)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select exists (
    select 1 from public.staff s
    where lower(trim(s.email)) = lower(trim(coalesce(p_email, '')))
      and public.is_valid_email(s.email)
      and trim(coalesce(s.role, '')) = ''
      and public.staff_office_key(s.role, s.group_name, s.block, s.udise) = coalesce(nullif(trim(p_office), ''), 'DIET')
      and trim(coalesce(s.office_head_of, '')) = coalesce(nullif(trim(p_office), ''), 'DIET')
  );
$function$;
CREATE OR REPLACE FUNCTION public.is_registered_staff()
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select public.is_admin()
  or exists (
    select 1 from public.staff s
    where lower(trim(s.email)) = public.current_user_email()
      and public.is_valid_email(s.email)
      and (trim(coalesce(s.role, '')) <> '' or trim(coalesce(s.group_name, '')) <> '')
  );
$function$;
CREATE OR REPLACE FUNCTION public.is_role_holder()
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select public.is_role_manager()
      or public.user_staff_role() = 'Uploader';
$function$;
CREATE OR REPLACE FUNCTION public.is_role_manager()
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select public.is_admin()
      or public.user_staff_role() in ('Administrator', 'Publisher');
$function$;
CREATE OR REPLACE FUNCTION public.is_valid_email(v text)
 RETURNS boolean
 LANGUAGE sql
 IMMUTABLE
AS $function$
  select lower(trim(coalesce(v, ''))) ~ '^[^@[:space:]]+@[^@[:space:]]+\.[^@[:space:]]+$';
$function$;
CREATE OR REPLACE FUNCTION public.is_waiting_document(p_doc_id uuid)
 RETURNS boolean
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_parent uuid;
  v_unsigned boolean;
begin
  select enclosure_of, is_unsigned into v_parent, v_unsigned
  from public.documents where id = p_doc_id;
  if not found then return false; end if;
  if v_unsigned then return true; end if;
  if v_parent is not null and exists (
    select 1 from public.documents p where p.id = v_parent and p.is_unsigned
  ) then
    return true;
  end if;

  return exists (
    select 1 from public.letter_actions la
    where coalesce(la.status, '') not in ('Closed', 'Unassigned')
      and (
        (la.assignee_type = 'New letter' and la.document_id in (p_doc_id, v_parent))
        or exists (
          select 1 from jsonb_array_elements(coalesce(la.history, '[]'::jsonb)) elem
          where jsonb_typeof(elem->'docs') = 'array'
            and (elem->'docs' ? p_doc_id::text or (v_parent is not null and elem->'docs' ? v_parent::text))
        )
      )
  );
end;
$function$;
CREATE OR REPLACE FUNCTION public.keeps_office_registers(p_office text, p_email text DEFAULT current_user_email())
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select case
    when coalesce(p_office, '') !~ '^(SCHOOL|BPO|BEEO):' then
      public.is_role_manager() or public.is_diet_clerk(p_email)
    else
      p_office = any(public.kept_outside_offices(p_email))
  end;
$function$;
CREATE OR REPLACE FUNCTION public.kept_outside_offices(p_email text DEFAULT current_user_email())
 RETURNS text[]
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_email text := lower(trim(coalesce(p_email, '')));
  v_out text[] := '{}';
  v_own text := '';
  v_second text := '';
  v_desig text := '';
  v_grp text := '';
  v_role text := '';
  r record;
begin
  select trim(coalesce(s.group_name,'')), trim(coalesce(s.role,'')), coalesce(s.designation,''),
         public.staff_office_key(s.role, s.group_name, s.block, s.udise)
    into v_grp, v_role, v_desig, v_own
  from public.staff s
  where lower(trim(s.email)) = v_email and public.is_valid_email(s.email)
  limit 1;

  if v_own is null or v_own = '' or v_own = 'DIET' or v_role <> '' then
    return '{}';
  end if;

  if public.is_office_head_of(v_email, v_own) then
    v_out := array_append(v_out, v_own);
    v_second := public.user_second_charge(v_email);
    if v_second <> '' then v_out := array_append(v_out, v_second); end if;
    return v_out;
  end if;

  if not public.office_has_head(v_own) then
    if (v_grp in ('GSSS','GHS','GMS','CGPS','GPS','KGBV Wardens')
        and (trim(v_desig) = ''
             or public.is_head_designation(v_grp, v_desig)
             or (v_desig ~* '\y(principal|head[[:space:]]*-?[[:space:]]*(master|mistress|teacher)|in-?[[:space:]]?charge|hm|cht)\y'
                 and v_desig !~* '\y(vice|deputy|asst|assistant)\y')))
       or (v_grp in ('BPOs','BEEOs') and public.heads_block_office(v_email)) then
      v_out := array_append(v_out, v_own);
      v_second := public.user_second_charge(v_email);
      if v_second <> '' then v_out := array_append(v_out, v_second); end if;
      return v_out;
    end if;
  end if;

  if v_desig ~* '(diary|despatch|dispatch)' then
    v_out := array_append(v_out, v_own);
    for r in
      select public.staff_office_key(s.role, s.group_name, s.block, s.udise) as sch,
             public.user_second_charge(s.email) as bpo
      from public.staff s
      where trim(coalesce(s.second_charge, '')) <> ''
    loop
      if r.bpo <> '' and (r.sch = v_own or r.bpo = v_own) then
        if r.sch <> v_own then v_out := array_append(v_out, r.sch); end if;
        if r.bpo <> v_own then v_out := array_append(v_out, r.bpo); end if;
      end if;
    end loop;
  end if;

  select coalesce(array_agg(distinct x), '{}') into v_out from unnest(v_out) x where x <> '';
  return v_out;
end;
$function$;
CREATE OR REPLACE FUNCTION public.letter_add_saved_file(p_payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_email text := lower(trim(coalesce(public.current_user_email(), '')));
  v_key text := trim(coalesce(p_payload->>'key', ''));
  v_fid text := gen_random_uuid()::text;
  v_entry jsonb;
begin
  v_entry := jsonb_build_object(
    'id', v_fid,
    'n', coalesce((p_payload->>'n')::int, 0),
    'title', coalesce(p_payload->>'title', 'Attachment'),
    'name', coalesce(p_payload->>'fileName', 'attachment'),
    'mimeType', coalesce(p_payload->>'mimeType', 'application/octet-stream'),
    'r2Key', trim(coalesce(p_payload->>'r2Key', ''))
  );
  update public.saved_letters
  set files = coalesce(files, '[]'::jsonb) || jsonb_build_array(v_entry), saved_at = now()
  where draft_key = v_key and lower(trim(coalesce(writer, ''))) = v_email;
  if not found then raise exception 'Saved draft not found.'; end if;
  return jsonb_build_object('id', v_fid);
end;
$function$;
CREATE OR REPLACE FUNCTION public.letter_assign(p_payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_email text := lower(trim(coalesce(public.current_user_email(), '')));
  v_is_admin boolean := public.is_admin() or public.is_role_manager();
  v_role text := coalesce(public.user_staff_role(v_email), '');
  v_is_mgr boolean := v_is_admin or v_role = 'Publisher';
  v_raw_doc text := trim(coalesce(p_payload->>'documentId', ''));
  v_doc_id uuid := nullif(split_part(v_raw_doc, '@', 1), '')::uuid;
  v_office_override text := nullif(split_part(v_raw_doc, '@', 2), '');
  v_doc public.documents%rowtype;
  v_who text := trim(coalesce(p_payload->>'coordinator', ''));
  v_due timestamptz := public._parse_ist_ts(p_payload->>'dueDate');
  v_prio text := coalesce(nullif(trim(p_payload->>'priority'), ''), 'Ordinary');
  v_note text := trim(coalesce(p_payload->>'note', ''));
  v_diary_no text := trim(coalesce(p_payload->>'diaryNo', ''));
  v_recv_on timestamptz := coalesce(public._parse_ist_ts(p_payload->>'receivedOn'), now());
  v_recv_mode text := coalesce(nullif(trim(p_payload->>'receivedMode'), ''), 'Website');
  v_is_do boolean := coalesce((p_payload->>'isDo')::boolean, false);
  v_target public.staff%rowtype;
  v_head_offices text[] := public._user_head_offices(v_email);
  v_office text := 'DIET';
  v_asg_type text := 'DIET';
  v_item_id uuid;
  v_hist jsonb;
begin
  select * into v_doc from public.documents where id = v_doc_id;
  if v_doc.id is null then
    raise exception 'Document not found.';
  end if;
  if v_due is null then
    raise exception 'Choose a due date.';
  end if;

  if v_office_override is not null then
    v_office := v_office_override;
  elsif not v_is_mgr and array_length(v_head_offices, 1) > 0 then
    v_office := v_head_offices[1];
  else
    v_office := 'DIET';
  end if;

  if not v_is_mgr and not (v_office = any(v_head_offices)) then
    raise exception 'You do not have permission to assign this letter.';
  end if;

  -- Resolve assignee from staff
  if v_who <> '' then
    select * into v_target from public.staff
    where lower(trim(email)) = lower(v_who)
       or lower(trim(name)) = lower(v_who)
    order by added_at asc limit 1;
  elsif coalesce(v_doc.coordinator_email, '') <> '' then
    select * into v_target from public.staff
    where lower(trim(email)) = lower(trim(v_doc.coordinator_email))
    order by added_at asc limit 1;
  elsif coalesce(v_doc.coordinator, '') <> '' then
    select * into v_target from public.staff
    where lower(trim(name)) = lower(trim(v_doc.coordinator))
    order by added_at asc limit 1;
  end if;

  if v_target.id is null or lower(trim(v_target.email)) like 'no-email:%' then
    raise exception 'Could not find a staff account with an email for "%".', coalesce(nullif(v_who, ''), v_doc.coordinator, 'assignee');
  end if;

  v_asg_type := case when v_office = 'DIET' then 'DIET' else 'SchoolStaff' end;
  v_hist := public._append_letter_step(
    '[]'::jsonb,
    'Assigned to ' || coalesce(nullif(v_target.name, ''), v_target.email),
    public._staff_name(v_email),
    v_note
  );

  insert into public.letter_actions (
    document_id, assignee_email, assignee_name, assignee_type, block, udise_code,
    assigned_by, due_date, status, priority, history
  ) values (
    v_doc.id, lower(trim(v_target.email)), coalesce(nullif(v_target.name, ''), v_target.email),
    v_asg_type, coalesce(v_target.block, ''), coalesce(v_target.udise, ''),
    v_email, v_due, 'Assigned', v_prio, v_hist
  ) returning id into v_item_id;

  update public.letter_actions set root_id = v_item_id where id = v_item_id;

  -- Enter or update diary register for this office
  if exists (select 1 from public.diary_register where document_id = v_doc.id and office = v_office) then
    update public.diary_register set
      diary_no = case when v_diary_no <> '' then v_diary_no else diary_no end,
      marked_to = coalesce(nullif(v_target.name, ''), v_target.email),
      item_id = v_item_id
    where document_id = v_doc.id and office = v_office;
  else
    insert into public.diary_register (
      diary_no, register, year, received_on, mode, document_id, serial_no,
      letter_no, letter_dated, from_office, subject, item_id, marked_to, entered_by, office
    ) values (
      v_diary_no, case when v_is_do then 'D.O.' else 'General' end,
      extract(year from v_recv_on at time zone 'Asia/Kolkata')::int,
      v_recv_on, v_recv_mode, v_doc.id, v_doc.serial_no,
      v_doc.reference_number, v_doc.issue_date, v_doc.sender, v_doc.title,
      v_item_id, coalesce(nullif(v_target.name, ''), v_target.email), v_email, v_office
    );
  end if;

  perform public._audit(v_email, 'assign_letter', v_doc.id::text, 'to=' || lower(trim(v_target.email)) || ' due=' || to_char(v_due, 'YYYY-MM-DD'));
  return jsonb_build_object(
    'id', v_item_id::text,
    'message', 'Assigned to ' || coalesce(nullif(v_target.name, ''), v_target.email) || ' (due ' || public._fmt_ist_date(v_due) || ').'
  );
end;
$function$;
CREATE OR REPLACE FUNCTION public.letter_create_new(p_payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_email text := lower(trim(coalesce(public.current_user_email(), '')));
  v_reviewer text := lower(trim(coalesce(p_payload->>'reviewer', '')));
  v_cat text := coalesce(nullif(trim(p_payload->>'category'), ''), 'Miscellaneous');
  v_prio text := coalesce(nullif(trim(p_payload->>'priority'), ''), 'Ordinary');
  v_note text := trim(coalesce(p_payload->>'note', ''));
  v_subj text := trim(coalesce(p_payload->>'subject', ''));
  v_to text := trim(coalesce(p_payload->>'addressedTo', ''));
  v_ref text := trim(coalesce(p_payload->>'referenceNumber', ''));
  v_r2_key text := trim(coalesce(p_payload->>'r2Key', ''));
  v_fname text := trim(coalesce(p_payload->>'fileName', 'new-letter.pdf'));
  v_mime text := trim(coalesce(p_payload->>'mimeType', 'application/pdf'));
  v_size bigint := nullif(p_payload->>'sizeBytes', '')::bigint;
  v_serial text;
  v_doc_id uuid;
  v_item_id uuid;
begin
  if not public.can_upload_document() then raise exception 'Your account cannot create letters.'; end if;
  if v_subj = '' or v_to = '' then raise exception 'Enter subject and addressee.'; end if;
  if v_r2_key = '' then raise exception 'Choose a letter file.'; end if;
  if v_reviewer = '' then raise exception 'Choose who should review this letter.'; end if;

  v_serial := public._next_doc_serial();
  insert into public.documents (
    serial_no, title, category, reference_number, issue_date,
    file_name, mime_type, r2_key, size_bytes,
    visibility, status, uploaded_by, uploaded_by_email,
    addressed_to, sender, audience, office, is_unsigned, needs_review
  ) values (
    v_serial, v_subj, v_cat, v_ref, now(),
    v_fname, v_mime, v_r2_key, v_size,
    'Private', 'Draft', auth.uid(), v_email,
    v_to, public._staff_name(v_email), 'DIET', 'DIET', false, true
  ) returning id into v_doc_id;

  insert into public.letter_actions (
    document_id, assignee_email, assignee_name, assignee_type,
    assigned_by, due_date, status, priority, action_note, history
  ) values (
    v_doc_id, v_reviewer, public._staff_name(v_reviewer), 'NewLetter',
    v_email, public._issue_due_at(v_prio), 'Assigned', v_prio, v_note,
    public._append_letter_step('[]'::jsonb, 'New letter sent for review', public._staff_name(v_email), v_note)
  ) returning id into v_item_id;
  update public.letter_actions set root_id = v_item_id where id = v_item_id;

  perform public._audit(v_email, 'create_new_letter', v_doc_id::text, 'reviewer=' || v_reviewer);
  return jsonb_build_object('docId', v_doc_id::text, 'own', false, 'message', 'New letter sent to ' || public._staff_name(v_reviewer) || ' for review.');
end;
$function$;
CREATE OR REPLACE FUNCTION public.letter_delete_saved(p_key text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_email text := lower(trim(coalesce(public.current_user_email(), '')));
begin
  delete from public.saved_letters where draft_key = p_key and lower(trim(coalesce(writer, ''))) = v_email;
  if not found then raise exception 'Saved draft not found.'; end if;
  return jsonb_build_object('message', 'Saved draft deleted.');
end;
$function$;
CREATE OR REPLACE FUNCTION public.letter_enter_office_diary(p_payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_email text := lower(trim(coalesce(public.current_user_email(), '')));
  v_is_admin boolean := public.is_admin() or public.is_role_manager();
  v_office text := trim(coalesce(p_payload->>'office', ''));
  v_doc_id uuid := nullif(trim(coalesce(p_payload->>'documentId', '')), '')::uuid;
  v_no text := trim(coalesce(p_payload->>'diaryNo', ''));
  v_on timestamptz := coalesce(public._parse_ist_ts(p_payload->>'receivedOn'), now());
  v_mode text := coalesce(nullif(trim(p_payload->>'mode'), ''), 'Hand');
  v_is_do boolean := coalesce((p_payload->>'isDo')::boolean, false);
  v_doc public.documents%rowtype;
begin
  if v_office = '' then raise exception 'Office is required.'; end if;
  if v_no = '' then raise exception 'Enter the diary number.'; end if;
  if not (v_is_admin or public._is_office_clerk(v_email, v_office) or public.is_office_head_of(v_email, v_office)) then
    raise exception 'You do not keep the diary register for this office.';
  end if;
  select * into v_doc from public.documents where id = v_doc_id;
  if v_doc.id is null then raise exception 'Document not found.'; end if;

  if exists (select 1 from public.diary_register where document_id = v_doc.id and office = v_office) then
    update public.diary_register set diary_no = v_no, received_on = v_on, mode = v_mode, register = case when v_is_do then 'D.O.' else 'General' end
    where document_id = v_doc.id and office = v_office;
  else
    insert into public.diary_register (
      diary_no, register, year, received_on, mode, document_id, serial_no,
      letter_no, letter_dated, from_office, subject, entered_by, office
    ) values (
      v_no, case when v_is_do then 'D.O.' else 'General' end,
      extract(year from v_on at time zone 'Asia/Kolkata')::int,
      v_on, v_mode, v_doc.id, v_doc.serial_no,
      v_doc.reference_number, v_doc.issue_date, v_doc.sender, v_doc.title, v_email, v_office
    );
  end if;
  perform public._audit(v_email, 'enter_office_diary', v_doc.id::text, v_office || ' #' || v_no);
  return jsonb_build_object('message', 'Entered in diary as No. ' || v_no || '.');
end;
$function$;
CREATE OR REPLACE FUNCTION public.letter_forward(p_doc_id uuid, p_to jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_email text := lower(trim(coalesce(public.current_user_email(), '')));
  v_is_admin boolean := public.is_admin() or public.is_role_manager();
  v_head_offices text[] := public._user_head_offices(v_email);
  v_from_office text := case when v_is_admin then 'DIET' when array_length(v_head_offices, 1) > 0 then v_head_offices[1] else '' end;
  v_offices text[];
begin
  if v_from_office = '' then
    raise exception 'Only DIET managers, BPOs, BEEOs, and School Heads can forward letters.';
  end if;
  if not exists (select 1 from public.documents where id = p_doc_id) then
    raise exception 'Document not found.';
  end if;
  v_offices := public._resolve_delivery_offices(p_to, v_from_office);
  if coalesce(array_length(v_offices, 1), 0) = 0 then
    raise exception 'No matching schools or offices could be resolved from your selection.';
  end if;

  insert into public.letter_deliveries (document_id, delivered_by, offices, forwarded_by_office)
  values (p_doc_id, v_email, v_offices, v_from_office);

  perform public._audit(v_email, 'forward_letter', p_doc_id::text, array_length(v_offices, 1)::text || ' office(s) from ' || v_from_office);
  return jsonb_build_object('count', array_length(v_offices, 1), 'message', 'Forwarded on the website to ' || array_length(v_offices, 1) || ' office(s)/school(s).');
end;
$function$;
CREATE OR REPLACE FUNCTION public.letter_get_saved(p_key text)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_email text := lower(trim(coalesce(public.current_user_email(), '')));
  v_sl public.saved_letters%rowtype;
begin
  select * into v_sl from public.saved_letters where draft_key = p_key and lower(trim(coalesce(writer, ''))) = v_email;
  if v_sl.draft_key is null then raise exception 'Saved letter not found.'; end if;
  return jsonb_build_object(
    'key', v_sl.draft_key,
    'itemId', coalesce(v_sl.item_id::text, ''),
    'docId', coalesce(v_sl.document_id::text, ''),
    'answers', v_sl.answers::text,
    'enclosures', coalesce((
      select jsonb_agg(jsonb_build_object('id', f->>'id', 'title', f->>'title', 'name', f->>'name', 'file', true))
      from jsonb_array_elements(coalesce(v_sl.files, '[]'::jsonb)) f
    ), '[]'::jsonb)
  );
end;
$function$;
CREATE OR REPLACE FUNCTION public.letter_get_unsigned(p_doc_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_email text := lower(trim(coalesce(public.current_user_email(), '')));
  v_lts public.letters_to_sign%rowtype;
begin
  select * into v_lts from public.letters_to_sign
  where document_id = p_doc_id and (lower(trim(coalesce(writer, ''))) = v_email or public.is_admin())
  order by recorded_at desc limit 1;
  if v_lts.id is null then raise exception 'Unsigned letter not found.'; end if;
  return jsonb_build_object(
    'key', coalesce(v_lts.draft_key, v_lts.id::text),
    'docId', v_lts.document_id::text,
    'itemId', coalesce(v_lts.item_id::text, ''),
    'answers', coalesce(v_lts.answers::text, '{}'),
    'upload', coalesce((v_lts.answers->>'upload')::boolean, v_lts.source = 'upload'),
    'enclosures', coalesce((
      select jsonb_agg(jsonb_build_object('id', e.id::text, 'title', coalesce(e.title, e.file_name), 'name', coalesce(e.file_name, e.title), 'file', false))
      from public.documents e where e.enclosure_of = p_doc_id
    ), '[]'::jsonb)
  );
end;
$function$;
CREATE OR REPLACE FUNCTION public.letter_lookup_serials(p_text text)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_email text := lower(trim(coalesce(public.current_user_email(), '')));
  v_is_admin boolean := public.is_admin() or public.is_role_manager();
  v_part text;
  v_a int;
  v_b int;
  v_n int;
  v_nums int[] := array[]::int[];
  v_doc public.documents%rowtype;
  v_found jsonb := '[]'::jsonb;
  v_missing jsonb := '[]'::jsonb;
  v_hidden jsonb := '[]'::jsonb;
begin
  for v_part in select trim(x) from unnest(regexp_split_to_array(coalesce(p_text, ''), '[,;]+')) x where trim(x) <> '' loop
    v_part := regexp_replace(v_part, '#', '', 'g');
    if v_part ~ '^\s*(\d+)\s*[-–]\s*(\d+)\s*$' then
      v_a := (regexp_match(v_part, '(\d+)\s*[-–]\s*(\d+)'))[1]::int;
      v_b := (regexp_match(v_part, '(\d+)\s*[-–]\s*(\d+)'))[2]::int;
      for v_n in least(v_a, v_b)..least(greatest(v_a, v_b), least(v_a, v_b) + 30) loop
        if not (v_n = any(v_nums)) then v_nums := array_append(v_nums, v_n); end if;
      end loop;
    elsif v_part ~ '^\s*\d+\s*$' then
      v_n := trim(v_part)::int;
      if not (v_n = any(v_nums)) then v_nums := array_append(v_nums, v_n); end if;
    end if;
  end loop;

  foreach v_n in array v_nums loop
    select * into v_doc from public.documents where trim(coalesce(serial_no, '')) = v_n::text limit 1;
    if v_doc.id is null then
      v_missing := v_missing || to_jsonb('#' || v_n::text);
    elsif v_is_admin or public.is_role_holder() or public.can_view_document(v_doc.id) or public._doc_delivered_to_user(v_doc.id, v_email) then
      v_found := v_found || jsonb_build_array(jsonb_build_object(
        'id', v_doc.id::text,
        'no', '#' || v_n::text,
        'title', coalesce(v_doc.title, ''),
        'reference', coalesce(v_doc.reference_number, ''),
        'dated', public._fmt_ist_date(v_doc.issue_date),
        'url', case when coalesce(v_doc.is_unsigned, false) then '' else 'https://drive.google.com/file/d/' || v_doc.id::text || '/view' end
      ));
    else
      v_hidden := v_hidden || to_jsonb('#' || v_n::text);
    end if;
  end loop;

  return jsonb_build_object('found', v_found, 'missing', v_missing, 'hidden', v_hidden);
end;
$function$;
CREATE OR REPLACE FUNCTION public.letter_reassign(p_payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_email text := lower(trim(coalesce(public.current_user_email(), '')));
  v_is_admin boolean := public.is_admin() or public.is_role_manager();
  v_role text := coalesce(public.user_staff_role(v_email), '');
  v_is_mgr boolean := v_is_admin or v_role = 'Publisher';
  v_item_id uuid := nullif(trim(coalesce(p_payload->>'itemId', '')), '')::uuid;
  v_who text := trim(coalesce(p_payload->>'coordinator', ''));
  v_due timestamptz := public._parse_ist_ts(p_payload->>'dueDate');
  v_note text := trim(coalesce(p_payload->>'note', ''));
  v_la public.letter_actions%rowtype;
  v_target public.staff%rowtype;
  v_old_name text;
begin
  select * into v_la from public.letter_actions where id = v_item_id;
  if v_la.id is null then raise exception 'Letter assignment not found.'; end if;
  if not (v_is_mgr or lower(trim(coalesce(v_la.assigned_by, ''))) = v_email) then
    raise exception 'You do not have permission to reassign this letter.';
  end if;
  select * into v_target from public.staff
  where lower(trim(email)) = lower(v_who) or lower(trim(name)) = lower(v_who)
  order by added_at asc limit 1;
  if v_target.id is null or lower(trim(v_target.email)) like 'no-email:%' then
    raise exception 'Choose a valid staff member with an email.';
  end if;
  v_old_name := coalesce(nullif(v_la.assignee_name, ''), v_la.assignee_email);
  update public.letter_actions set
    assignee_email = lower(trim(v_target.email)),
    assignee_name = coalesce(nullif(v_target.name, ''), v_target.email),
    block = coalesce(v_target.block, ''),
    udise_code = coalesce(v_target.udise, ''),
    due_date = coalesce(v_due, due_date),
    status = 'Assigned',
    receipt_issue = null,
    history = public._append_letter_step(
      history,
      'Reassigned from ' || v_old_name || ' to ' || coalesce(nullif(v_target.name, ''), v_target.email),
      public._staff_name(v_email),
      v_note
    )
  where id = v_la.id;
  perform public._audit(v_email, 'reassign_letter', v_la.id::text, v_old_name || ' -> ' || lower(trim(v_target.email)));
  return jsonb_build_object('message', 'Reassigned to ' || coalesce(nullif(v_target.name, ''), v_target.email) || '.');
end;
$function$;
CREATE OR REPLACE FUNCTION public.letter_record_issue(p_payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_email text := lower(trim(coalesce(public.current_user_email(), '')));
  v_is_admin boolean := public.is_admin() or public.is_role_manager();
  v_doc_id uuid := nullif(trim(coalesce(p_payload->>'documentId', '')), '')::uuid;
  v_no text := trim(coalesce(p_payload->>'despatchNo', ''));
  v_ref text := trim(coalesce(p_payload->>'referenceNumber', ''));
  v_day timestamptz := coalesce(public._parse_ist_ts(p_payload->>'issuedOn'), now());
  v_mode text := coalesce(nullif(trim(p_payload->>'mode'), ''), 'Email');
  v_signed_key text := trim(coalesce(p_payload->>'signedR2Key', ''));
  v_soft_key text := trim(coalesce(p_payload->>'softCopyR2Key', ''));
  v_mime text := trim(coalesce(p_payload->>'signedMimeType', 'application/pdf'));
  v_fname text := trim(coalesce(p_payload->>'signedFileName', ''));
  v_size bigint := nullif(p_payload->>'signedSizeBytes', '')::bigint;
  v_dr public.despatch_register%rowtype;
  v_doc public.documents%rowtype;
  v_files jsonb := '[]'::jsonb;
begin
  if v_no = '' then raise exception 'Enter the despatch number.'; end if;
  select * into v_dr from public.despatch_register where document_id = v_doc_id order by allotted_at desc limit 1;
  if v_dr.id is null then raise exception 'Despatch register entry not found.'; end if;
  if not (v_is_admin or public.is_diet_clerk(v_email) or public._is_office_clerk(v_email, v_dr.office) or public.is_office_head_of(v_email, v_dr.office)) then
    raise exception 'You do not keep the despatch register for this office.';
  end if;

  update public.despatch_register set
    despatch_no = v_no,
    reference_no = case when v_ref <> '' then v_ref else reference_no end,
    issued_at = v_day,
    mode = v_mode,
    issued_by = v_email,
    signed_r2_key = case when v_signed_key <> '' then v_signed_key else signed_r2_key end,
    soft_copy_r2_key = case when v_soft_key <> '' then v_soft_key else soft_copy_r2_key end
  where id = v_dr.id;

  select * into v_doc from public.documents where id = v_doc_id;
  if v_doc.id is not null then
    if v_signed_key <> '' then
      insert into public.document_old_files (document_id, r2_key, file_name, mime_type, size_bytes, replaced_by)
      values (v_doc.id, v_doc.r2_key, v_doc.file_name, v_doc.mime_type, v_doc.size_bytes, v_email);
      update public.documents set
        r2_key = v_signed_key,
        file_name = case when v_fname <> '' then v_fname else file_name end,
        mime_type = v_mime,
        size_bytes = coalesce(v_size, size_bytes),
        reference_number = case when v_ref <> '' then v_ref else reference_number end,
        is_unsigned = false
      where id = v_doc.id;
    elsif v_ref <> '' then
      update public.documents set reference_number = v_ref where id = v_doc.id;
    end if;
  end if;

  if v_soft_key <> '' then
    v_files := v_files || jsonb_build_array(jsonb_build_object('kind', 'soft', 'title', 'Soft copy with despatch no.', 'url', 'https://drive.google.com/file/d/drsoft_' || v_dr.id::text || '/view'));
  end if;
  if v_signed_key <> '' then
    v_files := v_files || jsonb_build_array(jsonb_build_object('kind', 'signed', 'title', 'Final letter as sent', 'url', 'https://drive.google.com/file/d/drsigned_' || v_dr.id::text || '/view'));
  end if;

  if v_dr.item_id is not null then
    update public.letter_actions set
      history = public._append_letter_step(history, 'Issued (Despatch No. ' || v_no || ')', public._staff_name(v_email), 'Sent by ' || v_mode, '', '', '[]'::jsonb, v_files)
    where id = v_dr.item_id;
  end if;

  perform public._audit(v_email, 'record_issue', v_dr.document_id::text, 'Despatch No. ' || v_no);
  return jsonb_build_object('message', 'Recorded issue: Despatch No. ' || v_no || '.');
end;
$function$;
CREATE OR REPLACE FUNCTION public.letter_record_own(p_payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_email text := lower(trim(coalesce(public.current_user_email(), '')));
  v_key text := trim(coalesce(p_payload->>'key', ''));
  v_r2_key text := trim(coalesce(p_payload->>'r2Key', ''));
  v_fname text := trim(coalesce(p_payload->>'fileName', 'letter.pdf'));
  v_mime text := trim(coalesce(p_payload->>'mimeType', 'application/pdf'));
  v_size bigint := nullif(p_payload->>'sizeBytes', '')::bigint;
  v_subj text := trim(coalesce(p_payload->>'subject', ''));
  v_to text := trim(coalesce(p_payload->>'addressedTo', ''));
  v_cat text := coalesce(nullif(trim(p_payload->>'category'), ''), 'Miscellaneous');
  v_prio text := coalesce(nullif(trim(p_payload->>'priority'), ''), 'Ordinary');
  v_signed boolean := coalesce((p_payload->>'signed')::boolean, false);
  v_no text := trim(coalesce(p_payload->>'despatchNo', ''));
  v_day timestamptz := coalesce(public._parse_ist_ts(p_payload->>'issuedOn'), now());
  v_office text := trim(coalesce(p_payload->>'office', ''));
  v_answers jsonb := case when jsonb_typeof(p_payload->'answers') = 'object' then p_payload->'answers' when coalesce(trim(p_payload->>'answers'), '') ~ '^\s*\{' then (p_payload->>'answers')::jsonb else '{}'::jsonb end;
  v_head_offices text[] := public._user_head_offices(v_email);
  v_lts public.letters_to_sign%rowtype;
  v_doc_id uuid;
  v_serial text;
  v_deliv text[];
begin
  if not public.can_upload_document() then raise exception 'Your account cannot upload letters.'; end if;
  if v_subj = '' or v_to = '' then raise exception 'Enter the subject and addressee.'; end if;
  if v_office = '' then
    v_office := case when array_length(v_head_offices, 1) > 0 then v_head_offices[1] else 'DIET' end;
  end if;

  select * into v_lts from public.letters_to_sign where draft_key = v_key and lower(trim(coalesce(writer, ''))) = v_email limit 1;
  if v_lts.document_id is not null then
    v_doc_id := v_lts.document_id;
    update public.documents set
      title = v_subj, category = v_cat, addressed_to = v_to,
      reference_number = case when v_no <> '' then v_no else reference_number end,
      issue_date = v_day,
      r2_key = case when v_r2_key <> '' then v_r2_key else r2_key end,
      file_name = case when v_r2_key <> '' then v_fname else file_name end,
      mime_type = case when v_r2_key <> '' then v_mime else mime_type end,
      size_bytes = case when v_r2_key <> '' then v_size else size_bytes end,
      office = v_office,
      is_unsigned = not v_signed
    where id = v_doc_id;
  else
    if v_r2_key = '' then raise exception 'Choose the letter file.'; end if;
    v_serial := public._next_doc_serial();
    insert into public.documents (
      serial_no, title, category, reference_number, issue_date,
      file_name, mime_type, r2_key, size_bytes,
      visibility, status, uploaded_by, uploaded_by_email,
      addressed_to, sender, audience, office, is_unsigned, needs_review
    ) values (
      v_serial, v_subj, v_cat, v_no, v_day,
      v_fname, v_mime, v_r2_key, v_size,
      'Private', case when v_signed then 'Published' else 'Draft' end, auth.uid(), v_email,
      v_to, public._office_label_full(v_office),
      case when v_office = 'DIET' then 'DIET' else 'Own office' end,
      v_office, not v_signed, not v_signed
    ) returning id into v_doc_id;

    insert into public.letters_to_sign (document_id, writer, draft_key, typed_number, signed_at, signed_by, answers, source)
    values (
      v_doc_id, v_email, v_key, v_no,
      case when v_signed then now() else null end,
      case when v_signed then v_email else null end,
      v_answers, 'upload'
    ) returning * into v_lts;
  end if;

  if v_signed then
    update public.letters_to_sign set signed_at = now(), signed_by = v_email, typed_number = v_no, answers = v_answers where id = v_lts.id;
    if v_no <> '' then
      insert into public.despatch_register (
        despatch_no, office, year, document_id, serial_no, subject, addressed_to,
        reference_no, priority, issued_at, issued_by, signed_r2_key
      ) values (
        v_no, v_office, extract(year from v_day at time zone 'Asia/Kolkata')::int,
        v_doc_id, (select serial_no from public.documents where id = v_doc_id),
        v_subj, v_to, v_no, v_prio, v_day, v_email, coalesce(nullif(v_r2_key, ''), (select r2_key from public.documents where id = v_doc_id))
      );
    end if;
    v_deliv := public._resolve_delivery_offices(to_jsonb(string_to_array(v_to, ';')), v_office);
    if array_length(v_deliv, 1) > 0 then
      insert into public.letter_deliveries (document_id, delivered_by, offices, forwarded_by_office)
      values (v_doc_id, v_email, v_deliv, v_office);
    end if;
  end if;

  delete from public.saved_letters where draft_key = v_key and lower(trim(coalesce(writer, ''))) = v_email;
  perform public._audit(v_email, 'record_own_letter', v_doc_id::text, case when v_signed then 'signed' else 'unsigned' end || ' ' || v_subj);
  return jsonb_build_object(
    'docId', v_doc_id::text,
    'message', case when v_signed then 'Signed letter uploaded.' else 'Kept in To do until the signed copy is uploaded.' end
  );
end;
$function$;
CREATE OR REPLACE FUNCTION public.letter_report_problem(p_item_id uuid, p_problem text, p_note text DEFAULT ''::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_email text := lower(trim(coalesce(public.current_user_email(), '')));
  v_la public.letter_actions%rowtype;
  v_prob text := trim(coalesce(p_problem, ''));
  v_note text := trim(coalesce(p_note, ''));
  v_label text;
begin
  select * into v_la from public.letter_actions where id = p_item_id;
  if v_la.id is null then raise exception 'Letter assignment not found.'; end if;
  if lower(trim(coalesce(v_la.assignee_email, ''))) <> v_email then
    raise exception 'Only the assigned person can report a problem on receipt.';
  end if;
  if v_prob = '' then raise exception 'Choose a problem type.'; end if;
  v_label := v_prob || case when v_note <> '' then ': ' || v_note else '' end;
  update public.letter_actions set
    status = case when v_prob = 'Not my subject' then 'Not my subject' else status end,
    receipt_issue = trim(both '; ' from concat_ws('; ', nullif(receipt_issue, ''), v_label)),
    action_at = now(),
    history = public._append_letter_step(history, 'Receipt check: ' || v_prob, public._staff_name(v_email), v_note)
  where id = v_la.id;
  perform public._audit(v_email, 'receipt_problem', v_la.id::text, v_label);
  return jsonb_build_object('message', 'Reported "' || v_prob || '".');
end;
$function$;
CREATE OR REPLACE FUNCTION public.letter_review_action(p_item_id uuid, p_decision text, p_comment text DEFAULT ''::text, p_orders text DEFAULT ''::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_email text := lower(trim(coalesce(public.current_user_email(), '')));
  v_is_admin boolean := public.is_admin() or public.is_role_manager();
  v_role text := coalesce(public.user_staff_role(v_email), '');
  v_is_mgr boolean := v_is_admin or v_role = 'Publisher';
  v_la public.letter_actions%rowtype;
  v_rid uuid;
  v_rdoc public.documents%rowtype;
begin
  select * into v_la from public.letter_actions where id = p_item_id;
  if v_la.id is null then raise exception 'Letter item not found.'; end if;
  if not (v_is_mgr or lower(trim(coalesce(v_la.assigned_by, ''))) = v_email) then
    raise exception 'Only a Publisher, Administrator, or the assigning officer can review this letter.';
  end if;

  if p_decision = 'return' then
    if trim(coalesce(p_comment, '')) = '' then
      raise exception 'Write what more is needed before returning.';
    end if;
    update public.letter_actions set
      status = 'Returned',
      review_comment = trim(p_comment),
      reviewed_by = v_email,
      reviewed_at = now(),
      history = public._append_letter_step(history, 'Returned for more action', public._staff_name(v_email), trim(p_comment), trim(coalesce(p_orders, '')))
    where id = v_la.id;
    perform public._audit(v_email, 'review_return', v_la.id::text, trim(p_comment));
    return jsonb_build_object('message', 'Returned to ' || coalesce(nullif(v_la.assignee_name, ''), v_la.assignee_email) || '.');
  else
    update public.letter_actions set
      status = 'Closed',
      review_comment = trim(coalesce(p_comment, '')),
      reviewed_by = v_email,
      reviewed_at = now(),
      history = public._append_letter_step(history, 'Closed (approved for issue)', public._staff_name(v_email), trim(coalesce(p_comment, '')), trim(coalesce(p_orders, '')))
    where id = v_la.id;

    -- Ensure every reply document enters despatch_register for issue
    for v_rid in
      select distinct x from unnest(
        coalesce(v_la.reply_document_ids, array[]::uuid[]) ||
        case when v_la.reply_document_id is not null then array[v_la.reply_document_id] else array[]::uuid[] end
      ) x where x is not null
    loop
      select * into v_rdoc from public.documents where id = v_rid;
      if v_rdoc.id is not null and not exists (select 1 from public.despatch_register where document_id = v_rdoc.id) then
        insert into public.despatch_register (
          office, year, document_id, serial_no, subject, addressed_to, reference_no,
          priority, item_id, approved_by, issue_by, draft_r2_key
        ) values (
          coalesce(nullif(trim(v_rdoc.office), ''), 'DIET'),
          extract(year from now() at time zone 'Asia/Kolkata')::int,
          v_rdoc.id, v_rdoc.serial_no, v_rdoc.title, v_rdoc.addressed_to, v_rdoc.reference_number,
          coalesce(nullif(v_la.priority, ''), 'Ordinary'), v_la.id,
          public._staff_name(v_email),
          public._issue_due_at(coalesce(nullif(v_la.priority, ''), 'Ordinary')),
          v_rdoc.r2_key
        );
      else
        update public.despatch_register set approved_by = public._staff_name(v_email) where document_id = v_rid;
      end if;
    end loop;

    perform public._audit(v_email, 'review_close', v_la.id::text, 'Closed');
    return jsonb_build_object('message', 'Closed and approved for issue.');
  end if;
end;
$function$;
CREATE OR REPLACE FUNCTION public.letter_save_later(p_payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_email text := lower(trim(coalesce(public.current_user_email(), '')));
  v_key text := trim(coalesce(p_payload->>'key', ''));
  v_title text := trim(coalesce(p_payload->>'title', ''));
  v_to text := trim(coalesce(p_payload->>'to', ''));
  v_item_raw text := trim(coalesce(p_payload->>'itemId', ''));
  v_item_id uuid := case when v_item_raw ~ '^[0-9a-f-]{36}$' then v_item_raw::uuid else null end;
  v_doc_id uuid := nullif(trim(coalesce(p_payload->>'docId', '')), '')::uuid;
  v_answers jsonb := case when jsonb_typeof(p_payload->'answers') = 'object' then p_payload->'answers' when coalesce(trim(p_payload->>'answers'), '') ~ '^\s*\{' then (p_payload->>'answers')::jsonb else '{}'::jsonb end;
  v_keep jsonb := coalesce(p_payload->'files', '[]'::jsonb);
  v_old_files jsonb := '[]'::jsonb;
  v_merged jsonb := '[]'::jsonb;
begin
  if v_key = '' then raise exception 'Missing draft key.'; end if;
  select coalesce(files, '[]'::jsonb) into v_old_files from public.saved_letters where draft_key = v_key and lower(trim(coalesce(writer, ''))) = v_email;
  select coalesce(jsonb_agg(e), '[]'::jsonb) into v_merged
  from jsonb_array_elements(v_old_files) e
  where exists (select 1 from jsonb_array_elements(v_keep) k where k->>'id' = e->>'id');

  insert into public.saved_letters (draft_key, writer, saved_at, title, addressed_to, item_id, document_id, files, answers)
  values (v_key, v_email, now(), v_title, v_to, v_item_id, v_doc_id, v_merged, v_answers)
  on conflict (draft_key) do update set
    saved_at = now(), title = excluded.title, addressed_to = excluded.addressed_to,
    item_id = excluded.item_id, document_id = excluded.document_id, files = v_merged, answers = excluded.answers
  where lower(trim(coalesce(saved_letters.writer, ''))) = v_email;

  return jsonb_build_object('savedAt', to_char(now() at time zone 'Asia/Kolkata', 'HH24:MI'));
end;
$function$;
CREATE OR REPLACE FUNCTION public.letter_set_diary_number(p_doc_id uuid, p_diary_no text, p_office text DEFAULT 'DIET'::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_email text := lower(trim(coalesce(public.current_user_email(), '')));
  v_is_admin boolean := public.is_admin() or public.is_role_manager();
  v_office text := coalesce(nullif(trim(p_office), ''), 'DIET');
  v_no text := trim(regexp_replace(coalesce(p_diary_no, ''), '(?i)^(no\.?|dy\.?\s*no\.?|diary\s*no\.?)\s*', ''));
begin
  if v_no = '' then raise exception 'Type the diary number from the office diary.'; end if;
  if not (v_is_admin or public.is_diet_clerk(v_email) or public._is_office_clerk(v_email, v_office) or public.is_office_head_of(v_email, v_office)) then
    raise exception 'You do not keep the diary register for this office.';
  end if;
  update public.diary_register set diary_no = v_no where document_id = p_doc_id and office = v_office;
  if not found then
    raise exception 'This letter is not in the diary yet.';
  end if;
  perform public._audit(v_email, 'set_diary_no', p_doc_id::text, v_office || ' #' || v_no);
  return jsonb_build_object('message', 'Diary No. ' || v_no || ' saved.');
end;
$function$;
CREATE OR REPLACE FUNCTION public.letter_submit_action(p_payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_email text := lower(trim(coalesce(public.current_user_email(), '')));
  v_is_admin boolean := public.is_admin() or public.is_role_manager();
  v_role text := coalesce(public.user_staff_role(v_email), '');
  v_is_mgr boolean := v_is_admin or v_role = 'Publisher';
  v_raw_id text := trim(coalesce(p_payload->>'itemId', ''));
  v_is_direct boolean := v_raw_id like 'doc:%';
  v_doc_id uuid;
  v_item_id uuid;
  v_la public.letter_actions%rowtype;
  v_doc public.documents%rowtype;
  v_note text := trim(coalesce(p_payload->>'note', ''));
  v_orders text := trim(coalesce(p_payload->>'orders', ''));
  v_delay text := trim(coalesce(p_payload->>'delayReason', ''));
  v_email_desp boolean := coalesce((p_payload->>'emailDespatchClerk')::boolean, false);
  v_reply_flag boolean := coalesce((p_payload->>'reply')::boolean, false);
  v_files jsonb := case when jsonb_typeof(p_payload->'files') = 'array' then p_payload->'files' else '[]'::jsonb end;
  v_atts jsonb := case when jsonb_typeof(p_payload->'attachments') = 'array' then p_payload->'attachments' else '[]'::jsonb end;
  v_linked_ids jsonb := case when jsonb_typeof(p_payload->'linkedIds') = 'array' then p_payload->'linkedIds' else '[]'::jsonb end;
  v_f jsonb;
  v_new_doc_id uuid;
  v_serial text;
  v_created_ids uuid[] := array[]::uuid[];
  v_step_letters jsonb := '[]'::jsonb;
  v_step_linked jsonb := '[]'::jsonb;
  v_ld public.documents%rowtype;
  v_lid uuid;
  v_head_offices text[] := public._user_head_offices(v_email);
  v_office text := 'DIET';
  v_new_status text;
  v_is_school boolean := false;
begin
  if v_note = '' then raise exception 'Write what was done / your reply in short.'; end if;

  if v_is_direct then
    v_doc_id := nullif(split_part(substr(v_raw_id, 5), '@', 1), '')::uuid;
    select * into v_doc from public.documents where id = v_doc_id;
    if v_doc.id is null then raise exception 'Original document not found.'; end if;
    v_is_school := not v_is_mgr and array_length(v_head_offices, 1) > 0;
    v_office := case when v_is_school then v_head_offices[1] else 'DIET' end;
    v_new_status := case when v_is_school then 'Closed' else 'Action taken' end;
    insert into public.letter_actions (
      document_id, assignee_email, assignee_name, assignee_type,
      assigned_by, due_date, status, action_note, action_at, history
    ) values (
      v_doc.id, v_email, public._staff_name(v_email),
      case when v_is_school then 'SchoolStaff' else 'DIET' end,
      v_email, now(), v_new_status, v_note, now(), '[]'::jsonb
    ) returning id into v_item_id;
    select * into v_la from public.letter_actions where id = v_item_id;
    update public.letter_actions set root_id = v_item_id where id = v_item_id;
    -- Direct office reply unassigns open DIET items on the same doc
    if v_reply_flag and not v_is_school then
      update public.letter_actions set
        status = 'Unassigned',
        history = public._append_letter_step(history, 'Unassigned (office replied directly)', public._staff_name(v_email), v_note)
      where document_id = v_doc.id and id <> v_item_id and status in ('Assigned', 'Returned') and coalesce(assignee_type, '') = 'DIET';
    end if;
  else
    v_item_id := nullif(v_raw_id, '')::uuid;
    select * into v_la from public.letter_actions where id = v_item_id;
    if v_la.id is null then raise exception 'Letter assignment not found.'; end if;
    if lower(trim(coalesce(v_la.assignee_email, ''))) <> v_email and not v_is_admin then
      raise exception 'Only the assigned person can reply to this letter.';
    end if;
    select * into v_doc from public.documents where id = v_la.document_id;
    v_is_school := coalesce(v_la.assignee_type, '') in ('SchoolStaff', 'OfficeStaff');
    v_office := coalesce(nullif(trim(v_doc.office), ''), 'DIET');
    v_new_status := case when v_is_school then 'Closed' else 'Action taken' end;
  end if;

  -- Save uploaded reply letter files into public.documents
  for v_f in select * from jsonb_array_elements(v_files) loop
    if coalesce(v_f->>'r2Key', '') = '' then continue; end if;
    v_serial := public._next_doc_serial();
    insert into public.documents (
      serial_no, title, category, reference_number, issue_date,
      file_name, mime_type, r2_key, size_bytes,
      visibility, status, uploaded_by, uploaded_by_email,
      addressed_to, sender, audience, office, is_unsigned, needs_review
    ) values (
      v_serial,
      coalesce(nullif(trim(v_f->>'kind'), ''), 'Reply') || ': ' || left(coalesce(v_doc.title, 'Letter'), 120),
      coalesce(nullif(v_doc.category, ''), 'Miscellaneous'),
      trim(coalesce(v_f->>'referenceNumber', '')),
      now(),
      coalesce(nullif(trim(v_f->>'fileName'), ''), 'reply.pdf'),
      coalesce(nullif(trim(v_f->>'mimeType'), ''), 'application/octet-stream'),
      v_f->>'r2Key',
      nullif(v_f->>'sizeBytes', '')::bigint,
      'Private', 'Draft', auth.uid(), v_email,
      trim(coalesce(v_f->>'addressedTo', v_doc.sender, '')),
      public._office_label_full(v_office),
      case when v_office = 'DIET' then 'DIET' else 'Own office' end,
      v_office, false, true
    ) returning id into v_new_doc_id;

    v_created_ids := array_append(v_created_ids, v_new_doc_id);
    v_step_letters := v_step_letters || jsonb_build_array(jsonb_build_object(
      'id', v_new_doc_id::text,
      'serial', v_serial,
      'title', coalesce(nullif(trim(v_f->>'kind'), ''), 'Reply') || ' to ' || coalesce(nullif(trim(v_f->>'addressedTo'), ''), v_doc.sender, ''),
      'to', trim(coalesce(v_f->>'addressedTo', '')),
      'url', 'https://drive.google.com/file/d/' || v_new_doc_id::text || '/view',
      'visibility', 'Private',
      'status', 'Draft',
      'by', public._staff_name(v_email)
    ));

    if v_email_desp and v_office = 'DIET' then
      insert into public.despatch_register (
        office, year, document_id, serial_no, subject, addressed_to,
        reference_no, priority, item_id, issue_by, draft_r2_key
      ) values (
        'DIET', extract(year from now() at time zone 'Asia/Kolkata')::int,
        v_new_doc_id, v_serial, left(coalesce(v_doc.title, 'Reply'), 200),
        trim(coalesce(v_f->>'addressedTo', v_doc.sender, '')),
        trim(coalesce(v_f->>'referenceNumber', '')),
        coalesce(nullif(v_la.priority, ''), 'Ordinary'),
        v_la.id,
        public._issue_due_at(coalesce(nullif(v_la.priority, ''), 'Ordinary')),
        v_f->>'r2Key'
      );
    end if;
  end loop;

  -- Save extra attachments sent with noFile report
  for v_f in select * from jsonb_array_elements(v_atts) loop
    if coalesce(v_f->>'r2Key', '') = '' then continue; end if;
    insert into public.documents (
      title, category, file_name, mime_type, r2_key, size_bytes,
      visibility, status, uploaded_by, uploaded_by_email,
      audience, office, enclosure_of, is_unsigned, needs_review
    ) values (
      coalesce(nullif(trim(v_f->>'title'), ''), v_f->>'fileName', 'Attachment'),
      coalesce(nullif(v_doc.category, ''), 'Miscellaneous'),
      coalesce(nullif(trim(v_f->>'fileName'), ''), 'attachment'),
      coalesce(nullif(trim(v_f->>'mimeType'), ''), 'application/octet-stream'),
      v_f->>'r2Key',
      nullif(v_f->>'sizeBytes', '')::bigint,
      'Private', 'Draft', auth.uid(), v_email,
      case when v_office = 'DIET' then 'DIET' else 'Own office' end,
      v_office, v_doc.id, false, false
    ) returning id into v_new_doc_id;
    v_step_letters := v_step_letters || jsonb_build_array(jsonb_build_object(
      'id', v_new_doc_id::text,
      'title', coalesce(nullif(trim(v_f->>'title'), ''), v_f->>'fileName', 'Attachment'),
      'url', 'https://drive.google.com/file/d/' || v_new_doc_id::text || '/view',
      'visibility', 'Private',
      'status', 'Draft',
      'by', public._staff_name(v_email)
    ));
  end loop;

  -- Resolve linked documents already on the portal
  for v_lid in select nullif(trim(x), '')::uuid from jsonb_array_elements_text(v_linked_ids) x loop
    select * into v_ld from public.documents where id = v_lid;
    if v_ld.id is not null then
      v_step_linked := v_step_linked || jsonb_build_array(jsonb_build_object(
        'no', '#' || coalesce(v_ld.serial_no, ''),
        'title', coalesce(v_ld.title, ''),
        'url', 'https://drive.google.com/file/d/' || v_ld.id::text || '/view'
      ));
    end if;
  end loop;

  update public.letter_actions set
    status = v_new_status,
    action_note = v_note,
    action_at = now(),
    reply_document_id = coalesce(v_created_ids[1], reply_document_id),
    reply_document_ids = coalesce(reply_document_ids, array[]::uuid[]) || v_created_ids,
    history = public._append_letter_step(
      history,
      case when v_is_school then 'Closed (reply sent)' else 'Action taken' end,
      public._staff_name(v_email),
      v_note, v_orders, v_delay, v_step_letters, '[]'::jsonb, v_step_linked
    )
  where id = v_la.id;

  perform public._audit(v_email, 'letter_action', v_la.id::text, v_new_status || ' files=' || coalesce(array_length(v_created_ids, 1), 0));
  return jsonb_build_object(
    'docIds', to_jsonb(coalesce(v_created_ids, array[]::uuid[])),
    'message', case when v_is_school then 'Reply saved and closed.' else 'Reply sent for review.' end
  );
end;
$function$;
CREATE OR REPLACE FUNCTION public.letter_upload_final(p_payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_email text := lower(trim(coalesce(public.current_user_email(), '')));
  v_is_admin boolean := public.is_admin() or public.is_role_manager();
  v_doc_id uuid := nullif(trim(coalesce(p_payload->>'documentId', '')), '')::uuid;
  v_r2_key text := trim(coalesce(p_payload->>'r2Key', ''));
  v_fname text := trim(coalesce(p_payload->>'fileName', 'final-letter.pdf'));
  v_mime text := trim(coalesce(p_payload->>'mimeType', 'application/pdf'));
  v_size bigint := nullif(p_payload->>'sizeBytes', '')::bigint;
  v_dr public.despatch_register%rowtype;
  v_doc public.documents%rowtype;
begin
  if v_r2_key = '' then raise exception 'File upload missing.'; end if;
  select * into v_dr from public.despatch_register where document_id = v_doc_id order by allotted_at desc limit 1;
  if v_dr.id is null then raise exception 'Despatch entry not found.'; end if;
  if not (v_is_admin or public.is_diet_clerk(v_email) or public._is_office_clerk(v_email, v_dr.office) or public.is_office_head_of(v_email, v_dr.office)) then
    raise exception 'You do not have permission to upload the final letter here.';
  end if;

  update public.despatch_register set signed_r2_key = v_r2_key where id = v_dr.id;
  select * into v_doc from public.documents where id = v_doc_id;
  if v_doc.id is not null then
    insert into public.document_old_files (document_id, r2_key, file_name, mime_type, size_bytes, replaced_by)
    values (v_doc.id, v_doc.r2_key, v_doc.file_name, v_doc.mime_type, v_doc.size_bytes, v_email);
    update public.documents set r2_key = v_r2_key, file_name = v_fname, mime_type = v_mime, size_bytes = v_size, is_unsigned = false where id = v_doc.id;
  end if;
  if v_dr.item_id is not null then
    update public.letter_actions set
      history = public._append_letter_step(history, 'Final signed letter uploaded', public._staff_name(v_email), '', '', '', '[]'::jsonb,
        jsonb_build_array(jsonb_build_object('kind', 'signed', 'title', 'Final letter as sent', 'url', 'https://drive.google.com/file/d/drsigned_' || v_dr.id::text || '/view')))
    where id = v_dr.item_id;
  end if;
  perform public._audit(v_email, 'upload_final_letter', v_doc_id::text, v_fname);
  return jsonb_build_object('message', 'Final signed letter uploaded.');
end;
$function$;
CREATE OR REPLACE FUNCTION public.letter_upload_signed(p_payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_email text := lower(trim(coalesce(public.current_user_email(), '')));
  v_is_admin boolean := public.is_admin() or public.is_role_manager();
  v_doc_id uuid := nullif(trim(coalesce(p_payload->>'documentId', '')), '')::uuid;
  v_r2_key text := trim(coalesce(p_payload->>'r2Key', ''));
  v_fname text := trim(coalesce(p_payload->>'fileName', 'signed-letter.pdf'));
  v_mime text := trim(coalesce(p_payload->>'mimeType', 'application/pdf'));
  v_size bigint := nullif(p_payload->>'sizeBytes', '')::bigint;
  v_no text := trim(coalesce(p_payload->>'despatchNo', ''));
  v_day timestamptz := coalesce(public._parse_ist_ts(p_payload->>'issuedOn'), now());
  v_office text := trim(coalesce(p_payload->>'office', ''));
  v_lts public.letters_to_sign%rowtype;
  v_doc public.documents%rowtype;
  v_dr_id uuid;
  v_deliv text[];
begin
  if v_r2_key = '' then raise exception 'Signed file upload missing.'; end if;
  select * into v_doc from public.documents where id = v_doc_id;
  if v_doc.id is null then raise exception 'Letter not found.'; end if;
  select * into v_lts from public.letters_to_sign where document_id = v_doc.id order by recorded_at desc limit 1;
  if not (v_is_admin or lower(trim(coalesce(v_lts.writer, v_doc.uploaded_by_email, ''))) = v_email) then
    raise exception 'Only the writer or an Administrator can upload the signed copy.';
  end if;
  if v_office = '' then v_office := coalesce(nullif(trim(v_doc.office), ''), 'DIET'); end if;

  update public.documents set
    r2_key = v_r2_key,
    file_name = v_fname,
    mime_type = v_mime,
    size_bytes = v_size,
    issue_date = v_day,
    reference_number = case when v_no <> '' then v_no else reference_number end,
    office = v_office,
    is_unsigned = false,
    needs_review = false
  where id = v_doc.id;

  if v_lts.id is not null then
    update public.letters_to_sign set signed_at = now(), signed_by = v_email, typed_number = coalesce(nullif(v_no, ''), typed_number) where id = v_lts.id;
  end if;

  if v_no <> '' or exists (select 1 from public.despatch_register where document_id = v_doc.id) then
    select id into v_dr_id from public.despatch_register where document_id = v_doc.id limit 1;
    if v_dr_id is null then
      insert into public.despatch_register (
        despatch_no, office, year, document_id, serial_no, subject, addressed_to,
        reference_no, issued_at, issued_by, signed_r2_key, item_id
      ) values (
        v_no, v_office, extract(year from v_day at time zone 'Asia/Kolkata')::int,
        v_doc.id, v_doc.serial_no, v_doc.title, v_doc.addressed_to,
        v_no, v_day, v_email, v_r2_key, v_lts.item_id
      );
    else
      update public.despatch_register set
        despatch_no = case when v_no <> '' then v_no else despatch_no end,
        issued_at = v_day, issued_by = v_email, signed_r2_key = v_r2_key
      where id = v_dr_id;
    end if;
  end if;

  -- Deliver automatically to matching schools/BPOs/BEEOs if addressed to them
  if coalesce(v_doc.addressed_to, '') <> '' then
    v_deliv := public._resolve_delivery_offices(to_jsonb(string_to_array(v_doc.addressed_to, ';')), v_office);
    if array_length(v_deliv, 1) > 0 then
      insert into public.letter_deliveries (document_id, delivered_by, offices, forwarded_by_office)
      values (v_doc.id, v_email, v_deliv, v_office);
    end if;
  end if;

  perform public._audit(v_email, 'upload_signed_letter', v_doc.id::text, coalesce(nullif(v_no, ''), '(no despatch no)'));
  return jsonb_build_object('message', 'Signed letter uploaded and ready to open.');
end;
$function$;
CREATE OR REPLACE FUNCTION public.mobile_key(v text)
 RETURNS text
 LANGUAGE plpgsql
 IMMUTABLE
AS $function$
declare
  d text := regexp_replace(coalesce(v, ''), '[^0-9]', '', 'g');
begin
  if length(d) = 11 and left(d, 1) = '0' then d := substr(d, 2); end if;
  if length(d) = 12 and left(d, 2) = '91' then d := substr(d, 3); end if;
  return case when d ~ '^[0-9]{10}$' then d else '' end;
end;
$function$;
CREATE OR REPLACE FUNCTION public.my_access_profile()
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_email text := public.current_user_email();
  v_role text := '';
  v_name text := '';
  v_is_admin boolean := false;
  v_is_staff boolean := false;
  v_has_letters boolean := false;
  v_can_sign_in boolean := false;
  v_offices text[] := '{}';
  v_kept text[] := '{}';
begin
  if auth.uid() is null or v_email = '' then
    return jsonb_build_object('can_sign_in', false, 'reason', 'not_authenticated');
  end if;

  v_is_admin := public.is_admin();
  v_role := public.user_staff_role(v_email);
  v_is_staff := public.is_registered_staff();

  select coalesce(nullif(trim(s.name), ''), '') into v_name
  from public.staff s
  where lower(trim(s.email)) = v_email
  limit 1;

  if v_name = '' then
    select coalesce(
      nullif(trim(to_jsonb(p) ->> 'full_name'), ''),
      nullif(trim(to_jsonb(p) ->> 'display_name'), ''),
      nullif(trim(to_jsonb(p) ->> 'name'), ''),
      ''
    ) into v_name
    from public.profiles p
    where p.id = auth.uid()
    limit 1;
  end if;

  select exists (
    select 1 from public.letter_actions la
    where lower(trim(coalesce(la.assignee_email, ''))) = v_email
  ) into v_has_letters;

  v_can_sign_in := v_is_admin or v_is_staff or v_has_letters;
  if v_can_sign_in then
    v_offices := public.current_user_offices();
    v_kept := public.kept_outside_offices(v_email);
  end if;

  return jsonb_build_object(
    'can_sign_in', v_can_sign_in,
    'email', v_email,
    'name', coalesce(nullif(v_name, ''), v_email),
    'role', v_role,
    'is_admin', v_is_admin,
    'page', case when v_is_admin or v_role <> '' then 'admin' else 'members' end,
    'has_letters', v_has_letters,
    'offices', v_offices,
    'kept_offices', v_kept
  );
end;
$function$;
CREATE OR REPLACE FUNCTION public.name_key(v text)
 RETURNS text
 LANGUAGE sql
 IMMUTABLE
AS $function$
  select regexp_replace(
    regexp_replace(lower(coalesce(v, '')), '\y(sh|shri|smt|dr|ms|mr|mrs|km|kumari)\y\.?', ' ', 'g'),
    '[^a-z]', '', 'g'
  );
$function$;
CREATE OR REPLACE FUNCTION public.office_has_head(p_office text)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select exists (
    select 1 from public.staff s
    where trim(coalesce(s.role, '')) = ''
      and public.is_valid_email(s.email)
      and public.staff_office_key(s.role, s.group_name, s.block, s.udise) = p_office
      and trim(coalesce(s.office_head_of, '')) = p_office
  );
$function$;
CREATE OR REPLACE FUNCTION public.office_letterhead_get(p_office text)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_email text := lower(trim(coalesce(public.current_user_email(), '')));
  v_lh public.office_letterheads%rowtype;
begin
  if not (public.is_admin() or public.is_office_head_of(v_email, p_office) or p_office = any(public._user_office_keys(v_email))) then
    raise exception 'Access denied.';
  end if;
  select * into v_lh from public.office_letterheads where office = p_office;
  return jsonb_build_object(
    'hasImage', v_lh.office is not null,
    'heading', jsonb_build_array(public._office_label_full(p_office), 'District Chamba, Himachal Pradesh')
  );
end;
$function$;
CREATE OR REPLACE FUNCTION public.office_letterhead_remove(p_office text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_email text := lower(trim(coalesce(public.current_user_email(), '')));
begin
  if not (public.is_admin() or public.is_office_head_of(v_email, p_office)) then
    raise exception 'Only the Office Head or an Administrator can change the letterhead.';
  end if;
  delete from public.office_letterheads where office = p_office;
  perform public._audit(v_email, 'remove_letterhead', p_office, '');
  return jsonb_build_object('hasImage', false, 'heading', jsonb_build_array(public._office_label_full(p_office), 'District Chamba, Himachal Pradesh'));
end;
$function$;
CREATE OR REPLACE FUNCTION public.office_letterhead_save(p_office text, p_r2_key text, p_ratio numeric DEFAULT NULL::numeric)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_email text := lower(trim(coalesce(public.current_user_email(), '')));
begin
  if not (public.is_admin() or public.is_office_head_of(v_email, p_office)) then
    raise exception 'Only the Office Head or an Administrator can update the letterhead.';
  end if;
  insert into public.office_letterheads (office, r2_key, ratio, updated_at, updated_by)
  values (p_office, p_r2_key, p_ratio, now(), v_email)
  on conflict (office) do update set r2_key = excluded.r2_key, ratio = excluded.ratio, updated_at = now(), updated_by = v_email;
  perform public._audit(v_email, 'save_letterhead', p_office, p_r2_key);
  return jsonb_build_object('hasImage', true, 'heading', jsonb_build_array(public._office_label_full(p_office), 'District Chamba, Himachal Pradesh'));
end;
$function$;
CREATE OR REPLACE FUNCTION public.parse_csv_list(v text)
 RETURNS text[]
 LANGUAGE sql
 IMMUTABLE
AS $function$
  select coalesce(
    array_agg(trim(x)) filter (where trim(x) <> ''),
    '{}'::text[]
  )
  from unnest(string_to_array(coalesce(v, ''), ',')) as x;
$function$;
CREATE OR REPLACE FUNCTION public.remove_school_staff(p_email text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  h record;
  v_email text := lower(trim(coalesce(p_email, '')));
  v_target record;
begin
  select * into h from public.current_staff_head_info();
  if not found then
    raise exception 'Only the head of a school, BPO office or BEEO office can do this.';
  end if;

  select s.id, s.name, s.source into v_target
  from public.staff s
  where lower(trim(s.email)) = v_email
    and v_email <> public.current_user_email()
    and trim(coalesce(s.role, '')) = ''
    and trim(coalesce(s.group_name, '')) <> 'KGBV Wardens'
    and (
      (h.udise <> '' and public.udise_key(s.udise) = h.udise)
      or public.staff_office_key(s.role, s.group_name, s.block, s.udise) = any(h.offices)
    )
  limit 1;
  if not found then
    raise exception 'This person is not in your %''s list. Reload the page.', h.word;
  end if;
  if not public.is_added_by_head(v_target.source) then
    raise exception 'Only the DIET Administrator can remove %.', coalesce(nullif(v_target.name, ''), v_email);
  end if;

  if exists (
    select 1 from public.letter_actions la
    where lower(trim(coalesce(la.assignee_email, ''))) = v_email
      and coalesce(la.status, '') not in ('Closed', 'Unassigned')
      and la.assignee_type not in ('New letter', 'Own reply', 'School reply', 'Office reply')
  ) then
    raise exception '% still has a letter to act on. Reassign it first.', coalesce(nullif(v_target.name, ''), v_email);
  end if;

  delete from public.staff where id = v_target.id;

  insert into public.audit_logs (actor, action, target_id, details)
  values (public.current_user_email(), 'REMOVE_SCHOOL_STAFF', v_email, coalesce(nullif(h.udise, ''), h.office));

  return jsonb_build_object('message', coalesce(nullif(v_target.name, ''), v_email) || ' was removed from your ' || h.word || '.');
end;
$function$;
CREATE OR REPLACE FUNCTION public.same_name(a text, b text)
 RETURNS boolean
 LANGUAGE sql
 IMMUTABLE
AS $function$
  select public.name_key(a) = ''
      or public.name_key(b) = ''
      or public.name_key(a) = public.name_key(b);
$function$;
CREATE OR REPLACE FUNCTION public.save_directory_entry(p_entry jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_email_me text := lower(trim(public.current_user_email()));
  v_is_mgr boolean := public.is_admin() or public.is_role_manager();
  v_me public.staff%rowtype;
  v_id uuid := nullif(trim(coalesce(p_entry->>'id', '')), '')::uuid;
  v_grp text := trim(coalesce(p_entry->>'group', ''));
  v_name text := trim(coalesce(p_entry->>'name', ''));
  v_office text := trim(coalesce(p_entry->>'office', ''));
  v_blk text := public.canonical_block(coalesce(p_entry->>'block', ''));
  v_udise text := public.udise_key(coalesce(p_entry->>'udise', ''));
  v_mobile text := public.mobile_key(coalesce(p_entry->>'mobile', ''));
  v_mail text := lower(trim(coalesce(p_entry->>'email', '')));
  v_sid uuid;
begin
  select * into v_me from public.staff where lower(trim(email)) = v_email_me order by added_at asc limit 1;
  if not v_is_mgr and coalesce(v_me.group_name, '') <> 'DEOs' then
    raise exception 'Only DEOs and Administrators can edit the directory.';
  end if;
  if not v_is_mgr then
    if trim(coalesce(v_me.block, '')) = '' then
      raise exception 'Your block has not been set yet.';
    end if;
    v_blk := public.canonical_block(v_me.block);
  end if;
  if v_grp not in ('BEEOs', 'BPOs', 'GSSS', 'GHS', 'GMS', 'CGPS', 'GPS') then
    raise exception 'Group must be BEEOs, BPOs, GSSS, GHS, GMS, CGPS or GPS.';
  end if;
  if v_name = '' then raise exception 'Enter the name.'; end if;
  if v_blk = '' then raise exception 'Choose a valid block.'; end if;
  if v_grp in ('GSSS', 'GHS', 'GMS', 'CGPS', 'GPS') and length(v_udise) <> 11 then
    raise exception 'Schools need an 11-digit UDISE code.';
  end if;
  if not public.is_valid_email(v_mail) then
    raise exception 'Enter a valid email address.';
  end if;

  if v_id is not null then
    update public.directory_entries set
      group_name = v_grp, name = v_name, school_or_office = v_office,
      block = v_blk, udise_code = v_udise, mobile = v_mobile, email = v_mail,
      entered_by = v_email_me, updated_at = now(), status = 'Active'
    where id = v_id and (v_is_mgr or lower(trim(coalesce(block, ''))) = lower(trim(v_me.block)));
    if not found then
      raise exception 'Entry not found or belongs to another block.';
    end if;
  else
    select id into v_id from public.directory_entries where lower(trim(email)) = v_mail limit 1;
    if v_id is not null then
      update public.directory_entries set
        group_name = v_grp, name = v_name, school_or_office = v_office,
        block = v_blk, udise_code = v_udise, mobile = v_mobile,
        entered_by = v_email_me, updated_at = now(), status = 'Active'
      where id = v_id and (v_is_mgr or lower(trim(coalesce(block, ''))) = lower(trim(v_me.block)));
      if not found then
        raise exception '% is already entered under another block.', v_mail;
      end if;
    else
      insert into public.directory_entries (group_name, name, school_or_office, block, udise_code, mobile, email, entered_by, status)
      values (v_grp, v_name, v_office, v_blk, v_udise, v_mobile, v_mail, v_email_me, 'Active');
    end if;
  end if;

  -- Sync straight into public.staff so the entered officer/head can sign in immediately
  select id into v_sid from public.staff where lower(trim(email)) = v_mail limit 1;
  if v_sid is null then
    insert into public.staff (email, name, group_name, source, block, mobile, school, udise, office_head_of)
    values (v_mail, v_name, v_grp, 'Directory', v_blk, v_mobile, v_office, v_udise, coalesce(public.staff_office_key('', v_grp, v_blk, v_udise), ''));
  else
    update public.staff set
      name = v_name, group_name = v_grp, block = v_blk, mobile = coalesce(nullif(v_mobile, ''), mobile),
      school = coalesce(nullif(v_office, ''), school), udise = coalesce(nullif(v_udise, ''), udise)
    where id = v_sid and source = 'Directory';
  end if;
  perform public._sync_user_groups_for_email(v_mail, v_grp, '');

  return public.get_directory_data() || jsonb_build_object('message', 'Entry saved for ' || v_name || '.');
end;
$function$;
CREATE OR REPLACE FUNCTION public.save_school_group(p_id uuid, p_name text, p_schools text[])
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_email text := lower(trim(public.current_user_email()));
  v_is_admin boolean := public.is_admin() or public.is_role_manager();
  v_me public.staff%rowtype;
  v_office_key text;
  v_name text := trim(coalesce(p_name, ''));
  v_id uuid := p_id;
  v_own jsonb;
begin
  if length(v_name) < 2 then raise exception 'Write a name for the group.'; end if;
  select * into v_me from public.staff where lower(trim(email)) = v_email order by added_at asc limit 1;
  v_office_key := case
    when v_is_admin or coalesce(v_me.group_name, '') = 'DIET' then 'DIET'
    when coalesce(v_me.second_charge, '') <> '' then v_me.second_charge
    else coalesce(public.staff_office_key(v_me.role, v_me.group_name, v_me.block, v_me.udise), '')
  end;
  if v_office_key = '' then raise exception 'You cannot save school groups for this account.'; end if;

  if v_id is not null then
    update public.school_groups set name = v_name, school_udises = coalesce(p_schools, array[]::text[]), saved_by = v_email, saved_at = now()
    where id = v_id and office = v_office_key;
  else
    insert into public.school_groups (office, name, school_udises, saved_by)
    values (v_office_key, v_name, coalesce(p_schools, array[]::text[]), v_email)
    returning id into v_id;
  end if;

  select coalesce(jsonb_agg(jsonb_build_object(
    'id', g.id::text, 'name', g.name, 'line', 'Group: ' || g.name, 'schools', g.school_udises
  ) order by lower(g.name)), '[]'::jsonb)
  into v_own from public.school_groups g where g.deleted_at is null and g.office = v_office_key;

  return jsonb_build_object('id', v_id::text, 'own', v_own, 'message', 'Group saved.');
end;
$function$;
CREATE OR REPLACE FUNCTION public.set_school_interventions(p_email text, p_interventions text[] DEFAULT '{}'::text[])
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  h record;
  v_email text := lower(trim(coalesce(p_email, '')));
  v_target record;
  v_iv_raw text;
  v_iv_hit text;
  v_iv_clean text[] := '{}';
begin
  select * into h from public.current_staff_head_info();
  if not found then
    raise exception 'Only the head of a school, BPO office or BEEO office can do this.';
  end if;

  select s.id, s.name into v_target
  from public.staff s
  where lower(trim(s.email)) = v_email
    and v_email <> public.current_user_email()
    and trim(coalesce(s.role, '')) = ''
    and trim(coalesce(s.group_name, '')) <> 'KGBV Wardens'
    and (
      (h.udise <> '' and public.udise_key(s.udise) = h.udise)
      or public.staff_office_key(s.role, s.group_name, s.block, s.udise) = any(h.offices)
    )
  limit 1;
  if not found then
    raise exception 'This person is not in your %''s list. Reload the page.', h.word;
  end if;

  foreach v_iv_raw in array coalesce(p_interventions, '{}') loop
    if trim(coalesce(v_iv_raw, '')) = '' then continue; end if;
    select i.name into v_iv_hit
    from public.interventions i
    where lower(trim(i.name)) = lower(trim(v_iv_raw))
      and i.name !~* '(diary|despatch|dispatch)'
    limit 1;
    if v_iv_hit is null then
      raise exception 'There is no intervention called "%" available for your %.', v_iv_raw, h.word;
    end if;
    if not (v_iv_hit = any(v_iv_clean)) then
      v_iv_clean := array_append(v_iv_clean, v_iv_hit);
    end if;
  end loop;

  update public.staff
  set school_interventions = array_to_string(v_iv_clean, ' | ')
  where id = v_target.id;

  insert into public.audit_logs (actor, action, target_id, details)
  values (public.current_user_email(), 'SET_SCHOOL_INTERVENTIONS', v_email, array_to_string(v_iv_clean, ' | '));

  return jsonb_build_object('message', 'The interventions of ' || coalesce(nullif(v_target.name, ''), v_email) || ' were saved.');
end;
$function$;
CREATE OR REPLACE FUNCTION public.split_pipe_list(v text)
 RETURNS text[]
 LANGUAGE sql
 IMMUTABLE
AS $function$
  select coalesce(
    array_agg(trim(x)) filter (where trim(x) <> ''),
    '{}'::text[]
  )
  from unnest(string_to_array(coalesce(v, ''), '|')) as x;
$function$;
CREATE OR REPLACE FUNCTION public.staff_office_key(p_role text, p_group text, p_block text, p_udise text)
 RETURNS text
 LANGUAGE plpgsql
 STABLE
 SET search_path TO 'public'
AS $function$
declare
  v_grp text := trim(coalesce(p_group, ''));
  v_blk text;
  v_u text;
begin
  if trim(coalesce(p_role, '')) <> '' or v_grp = 'DIET' then
    return 'DIET';
  end if;
  if v_grp in ('GSSS', 'GHS', 'GMS', 'CGPS', 'GPS') then
    v_u := public.udise_key(p_udise);
    return case when v_u <> '' then 'SCHOOL:' || v_u else '' end;
  end if;
  if v_grp = 'KGBV Wardens' then
    return public.hostel_key(p_udise);
  end if;
  if v_grp in ('BPOs', 'BEEOs') then
    v_blk := public.canonical_block(p_block);
    if v_blk is null or v_blk = '' then return ''; end if;
    return case when v_grp = 'BPOs' then 'BPO:' else 'BEEO:' end || v_blk;
  end if;
  return '';
end;
$function$;
CREATE OR REPLACE FUNCTION public.udise_key(v text)
 RETURNS text
 LANGUAGE plpgsql
 IMMUTABLE
AS $function$
declare
  d text := regexp_replace(coalesce(v, ''), '[^0-9]', '', 'g');
begin
  if length(d) = 10 then return '0' || d; end if;
  if length(d) = 11 then return d; end if;
  return '';
end;
$function$;
CREATE OR REPLACE FUNCTION public.user_audience_tags(p_email text DEFAULT current_user_email())
 RETURNS text[]
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_email text := lower(trim(coalesce(p_email, '')));
  v_tags text[] := '{}';
  r record;
  v_off text;
  v_is_head boolean;
  v_second text;
begin
  for r in
    select role, group_name, block, udise, designation, source
    from public.staff
    where lower(trim(email)) = v_email and public.is_valid_email(email)
  loop
    if trim(coalesce(r.group_name, '')) <> '' then
      v_tags := array_append(v_tags, trim(r.group_name));
    end if;
    v_off := public.staff_office_key(r.role, r.group_name, r.block, r.udise);
    if v_off <> '' and trim(coalesce(r.group_name, '')) in ('BPOs','BEEOs','GSSS','GHS','GMS','CGPS','GPS','KGBV Wardens') then
      if public.office_has_head(v_off) then
        v_is_head := public.is_office_head_of(v_email, v_off);
      elsif trim(coalesce(r.designation, '')) <> '' then
        v_is_head := public.is_head_designation(r.group_name, r.designation);
      else
        v_is_head := trim(coalesce(r.source, '')) = 'Directory';
      end if;
      if v_is_head then
        v_tags := array_append(v_tags, trim(r.group_name) || ' heads');
      end if;
    end if;
  end loop;

  v_second := public.user_second_charge(v_email);
  if v_second <> '' then
    v_tags := v_tags || array['BPOs', 'BPOs heads'];
  end if;

  select coalesce(array_agg(distinct x), '{}') into v_tags from unnest(v_tags) x where x <> '';
  return v_tags;
end;
$function$;
CREATE OR REPLACE FUNCTION public.user_receive_keys(p_email text DEFAULT current_user_email())
 RETURNS text[]
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_email text := lower(trim(coalesce(p_email, '')));
  v_keys text[] := '{}';
  v_kinds text[];
  v_places text[];
  v_blk text;
  v_u text;
  v_off text;
  v_m text;
  v_second text;
  r record;
begin
  for r in
    select role, group_name, block, udise, designation, school_marks
    from public.staff
    where lower(trim(email)) = v_email and public.is_valid_email(email) and trim(coalesce(role, '')) = ''
  loop
    v_blk := coalesce(public.canonical_block(r.block), '');
    if trim(coalesce(r.group_name, '')) = 'DEOs' then
      if v_blk <> '' then v_keys := array_append(v_keys, 'DEO:' || v_blk); end if;
      continue;
    end if;

    v_off := public.staff_office_key(r.role, r.group_name, r.block, r.udise);
    if v_off in ('', 'DIET') then continue; end if;

    if not (
      public.is_office_head_of(v_email, v_off)
      or (
        not public.office_has_head(v_off)
        and (
          (trim(coalesce(r.group_name,'')) in ('BPOs','BEEOs') and public.heads_block_office(v_email))
          or (trim(coalesce(r.group_name,'')) in ('GSSS','GHS','GMS','CGPS','GPS','KGBV Wardens')
              and (trim(coalesce(r.designation,'')) = ''
                   or public.is_head_designation(r.group_name, r.designation)
                   or (r.designation ~* '\y(principal|head[[:space:]]*-?[[:space:]]*(master|mistress|teacher)|in-?[[:space:]]?charge|hm|cht)\y'
                       and r.designation !~* '\y(vice|deputy|asst|assistant)\y')))
        )
      )
    ) then
      continue;
    end if;

    v_keys := array_append(v_keys, v_off);

    if v_off like 'SCHOOL:%' then
      v_u := substr(v_off, 8);
      v_kinds := array[case when trim(r.group_name) = 'KGBV Wardens' then 'KGBV' else trim(r.group_name) end];
      foreach v_m in array public.split_pipe_list(r.school_marks) loop
        v_m := upper(regexp_replace(v_m, '[[:space:]]+', '', 'g'));
        if v_m = 'KGBV' then v_m := 'KGBVSCHOOL'; end if;
        if v_m in ('PMSHRI', 'CBSE', 'KGBVSCHOOL') then
          v_kinds := array_append(v_kinds, v_m);
        end if;
      end loop;
      v_places := array['*', v_u] || (case when v_blk <> '' then array[v_blk] else '{}'::text[] end)
                  || public.cluster_chain_above(v_u);
      select v_keys || coalesce(array_agg(k || ':' || p), '{}')
        into v_keys
      from unnest(v_kinds) k cross join unnest(v_places) p;
    end if;
  end loop;

  v_second := public.user_second_charge(v_email);
  if v_second <> '' then v_keys := array_append(v_keys, v_second); end if;

  select coalesce(array_agg(distinct x), '{}') into v_keys from unnest(v_keys) x where x <> '';
  return v_keys;
end;
$function$;
CREATE OR REPLACE FUNCTION public.user_second_charge(p_email text DEFAULT current_user_email())
 RETURNS text
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select coalesce((
    select trim(s.second_charge)
    from public.staff s
    where lower(trim(s.email)) = lower(trim(coalesce(p_email, '')))
      and public.is_valid_email(s.email)
      and trim(coalesce(s.role, '')) = ''
      and trim(coalesce(s.group_name, '')) in ('GSSS', 'GHS', 'GMS', 'CGPS', 'GPS')
      and public.udise_key(s.udise) <> ''
      and trim(coalesce(s.second_charge, '')) = ('BPO:' || coalesce(public.canonical_block(s.block), '__NONE__'))
      and (
        public.is_office_head_of(s.email, 'SCHOOL:' || public.udise_key(s.udise))
        or (
          not public.office_has_head('SCHOOL:' || public.udise_key(s.udise))
          and (
            trim(coalesce(s.designation, '')) = ''
            or public.is_head_designation(s.group_name, s.designation)
            or (s.designation ~* '\y(principal|head[[:space:]]*-?[[:space:]]*(master|mistress|teacher)|in-?[[:space:]]?charge|hm|cht)\y'
                and s.designation !~* '\y(vice|deputy|asst|assistant)\y')
          )
        )
      )
    limit 1
  ), '');
$function$;
CREATE OR REPLACE FUNCTION public.user_staff_role(p_email text DEFAULT current_user_email())
 RETURNS text
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select coalesce(
    (select trim(s.role) from public.staff s
     where lower(trim(s.email)) = lower(trim(coalesce(p_email, '')))
       and public.is_valid_email(s.email)
       and trim(coalesce(s.role, '')) <> ''
     limit 1),
    ''
  );
$function$;
create view public.interventions_resolved as WITH mobile_counts AS (
         SELECT mobile_key(staff.mobile) AS mk,
            count(*) AS cnt
           FROM staff
          WHERE (is_valid_email(staff.email) AND (mobile_key(staff.mobile) <> ''::text))
          GROUP BY (mobile_key(staff.mobile))
        ), unique_mobile_staff AS (
         SELECT s.email,
            s.designation,
            s.mobile,
            s.name,
            mobile_key(s.mobile) AS mk
           FROM (staff s
             JOIN mobile_counts mc ON (((mc.mk = mobile_key(s.mobile)) AND (mc.cnt = 1))))
          WHERE is_valid_email(s.email)
        )
 SELECT i.id,
    i.name,
    i.coordinator,
    COALESCE(NULLIF(sm.designation, ''::text), NULLIF(se.designation, ''::text), i.designation) AS designation,
    COALESCE(NULLIF(sm.mobile, ''::text), NULLIF(se.mobile, ''::text), i.phone) AS phone,
    COALESCE(NULLIF(sm.email, ''::text), NULLIF(se.email, ''::text), i.email) AS email
   FROM ((interventions i
     LEFT JOIN unique_mobile_staff sm ON (((sm.mk = mobile_key(i.phone)) AND (sm.mk <> ''::text) AND same_name(sm.name, i.coordinator))))
     LEFT JOIN staff se ON (((sm.email IS NULL) AND (lower(TRIM(BOTH FROM se.email)) = lower(TRIM(BOTH FROM COALESCE(i.email, ''::text)))) AND is_valid_email(se.email) AND same_name(se.name, i.coordinator))));
create policy "Admins manage addressees" on public.addressees for ALL to authenticated using (is_admin()) with check (is_admin());
create policy "Staff read addressees" on public.addressees for SELECT to authenticated using (is_registered_staff());
create policy "Admins read audit_logs" on public.audit_logs for SELECT to authenticated using (is_admin());
create policy "Staff append audit_logs" on public.audit_logs for INSERT to authenticated with check ((is_registered_staff() AND (lower(COALESCE(actor, ''::text)) = current_user_email())));
create policy "Admins manage blocks" on public.blocks for ALL to authenticated using (is_admin()) with check (is_admin());
create policy "Staff read blocks" on public.blocks for SELECT to authenticated using (is_registered_staff());
create policy "Admins manage categories" on public.categories for ALL to authenticated using (is_admin()) with check (is_admin());
create policy "Staff read categories" on public.categories for SELECT to authenticated using (is_registered_staff());
create policy "Admins handle category_requests" on public.category_requests for UPDATE to authenticated using (is_admin());
create policy "Read category_requests" on public.category_requests for SELECT to authenticated using ((is_admin() OR (lower(requested_by) = current_user_email())));
create policy "Staff submit category_requests" on public.category_requests for INSERT to authenticated with check ((is_registered_staff() AND (lower(requested_by) = current_user_email())));
create policy "Admins manage deleted_records" on public.deleted_records for ALL to authenticated using (is_admin()) with check (is_admin());
create policy "Office or clerk read despatch" on public.despatch_register for SELECT to authenticated using (keeps_office_registers(office));
create policy "Office or clerk update despatch" on public.despatch_register for UPDATE to authenticated using (keeps_office_registers(office));
create policy "Office or clerk write despatch" on public.despatch_register for INSERT to authenticated with check (keeps_office_registers(office));
create policy "Office or clerk read diary" on public.diary_register for SELECT to authenticated using (keeps_office_registers(office));
create policy "Office or clerk update diary" on public.diary_register for UPDATE to authenticated using (keeps_office_registers(office));
create policy "Office or clerk write diary" on public.diary_register for INSERT to authenticated with check (keeps_office_registers(office));
create policy "Admins manage directory_entries" on public.directory_entries for ALL to authenticated using (is_admin()) with check (is_admin());
create policy "DEOs manage own block directory_entries" on public.directory_entries for ALL to authenticated using ((EXISTS ( SELECT 1
   FROM staff s
  WHERE ((lower(TRIM(BOTH FROM s.email)) = current_user_email()) AND is_valid_email(s.email) AND (TRIM(BOTH FROM COALESCE(s.group_name, ''::text)) = 'DEOs'::text) AND (lower(TRIM(BOTH FROM COALESCE(s.block, ''::text))) = lower(TRIM(BOTH FROM COALESCE(directory_entries.block, ''::text)))))))) with check ((EXISTS ( SELECT 1
   FROM staff s
  WHERE ((lower(TRIM(BOTH FROM s.email)) = current_user_email()) AND is_valid_email(s.email) AND (TRIM(BOTH FROM COALESCE(s.group_name, ''::text)) = 'DEOs'::text) AND (lower(TRIM(BOTH FROM COALESCE(s.block, ''::text))) = lower(TRIM(BOTH FROM COALESCE(directory_entries.block, ''::text))))))));
create policy "Read document likes" on public.document_likes for SELECT to authenticated using (can_view_document(document_id));
create policy "Toggle own like" on public.document_likes for ALL to authenticated using ((lower(liked_by) = current_user_email())) with check (((lower(liked_by) = current_user_email()) AND can_view_document(document_id)));
create policy "Editors insert old files" on public.document_old_files for INSERT to authenticated with check ((is_role_manager() OR (EXISTS ( SELECT 1
   FROM documents d
  WHERE ((d.id = document_old_files.document_id) AND ((d.uploaded_by = auth.uid()) OR is_office_head_of(current_user_email(), d.office)))))));
create policy "Editors read old files" on public.document_old_files for SELECT to authenticated using ((is_role_manager() OR (EXISTS ( SELECT 1
   FROM documents d
  WHERE ((d.id = document_old_files.document_id) AND ((d.uploaded_by = auth.uid()) OR is_office_head_of(current_user_email(), d.office)))))));
create policy "Manage document shares" on public.document_shares for ALL to authenticated using ((is_admin() OR (EXISTS ( SELECT 1
   FROM documents d
  WHERE ((d.id = document_shares.document_id) AND (d.uploaded_by = auth.uid())))))) with check ((is_admin() OR (EXISTS ( SELECT 1
   FROM documents d
  WHERE ((d.id = document_shares.document_id) AND (d.uploaded_by = auth.uid()))))));
create policy "Read document shares" on public.document_shares for SELECT to authenticated using (can_view_document(document_id));
create policy "Owner or admin delete documents" on public.documents for DELETE to authenticated using ((is_admin() OR (((uploaded_by = auth.uid()) OR (lower(COALESCE(uploaded_by_email, ''::text)) = current_user_email())) AND (is_role_holder() OR (office = ANY (current_user_offices()))) AND ((status <> 'Published'::text) OR is_role_manager() OR is_office_head_of(current_user_email(), office) OR ((array_length(office_staff_allowed, 1) = 1) AND (lower(TRIM(BOTH FROM office_staff_allowed[1])) = current_user_email()))) AND (document_delete_stop(id) = ''::text))));
create policy "Owner or admin update documents" on public.documents for UPDATE to authenticated using ((is_role_manager() OR is_office_head_of(current_user_email(), office) OR (((uploaded_by = auth.uid()) OR (lower(COALESCE(uploaded_by_email, ''::text)) = current_user_email())) AND (is_role_holder() OR (office = ANY (current_user_offices()))))));
create policy "Staff insert documents" on public.documents for INSERT to authenticated with check ((is_registered_staff() AND ((uploaded_by = auth.uid()) OR (lower(COALESCE(uploaded_by_email, ''::text)) = current_user_email()))));
create policy "View allowed documents" on public.documents for SELECT to authenticated using (can_view_document(id));
create policy "Uploaders share own files" on public.file_shares for INSERT to authenticated with check ((EXISTS ( SELECT 1
   FROM files
  WHERE ((files.id = file_shares.file_id) AND (files.uploaded_by = auth.uid())))));
create policy "Users insert own files" on public.files for INSERT to authenticated with check ((uploaded_by = auth.uid()));
create policy "Users view own or group-shared files" on public.files for SELECT to authenticated using (((uploaded_by = auth.uid()) OR (EXISTS ( SELECT 1
   FROM (file_shares fs
     JOIN user_groups ug ON ((ug.group_id = fs.group_id)))
  WHERE ((fs.file_id = files.id) AND (ug.user_id = auth.uid()))))));
create policy "Admins can create groups" on public.groups for INSERT to authenticated with check (is_admin());
create policy "Logged-in users can read groups" on public.groups for SELECT to authenticated using (true);
create policy "Admins manage inbox_logs" on public.inbox_logs for ALL to authenticated using (is_admin()) with check (is_admin());
create policy "Admins manage interventions" on public.interventions for ALL to authenticated using (is_admin()) with check (is_admin());
create policy "Staff read interventions" on public.interventions for SELECT to authenticated using (is_registered_staff());
create policy "Participants update letter actions" on public.letter_actions for UPDATE to authenticated using ((is_admin() OR (lower(COALESCE(assignee_email, ''::text)) = current_user_email()) OR (lower(COALESCE(assigned_by, ''::text)) = current_user_email())));
create policy "Staff create letter actions" on public.letter_actions for INSERT to authenticated with check ((is_registered_staff() AND (lower(COALESCE(assigned_by, ''::text)) = current_user_email())));
create policy "View relevant letter actions" on public.letter_actions for SELECT to authenticated using ((is_admin() OR (lower(COALESCE(assignee_email, ''::text)) = current_user_email()) OR (lower(COALESCE(assigned_by, ''::text)) = current_user_email()) OR ((document_id IS NOT NULL) AND can_view_document(document_id))));
create policy "Admins manage deliveries" on public.letter_deliveries for ALL to authenticated using (is_admin()) with check (is_admin());
create policy "Staff create letter deliveries" on public.letter_deliveries for INSERT to authenticated with check ((is_registered_staff() AND (lower(COALESCE(delivered_by, ''::text)) = current_user_email())));
create policy "View letter deliveries" on public.letter_deliveries for SELECT to authenticated using (can_view_document(document_id));
create policy "Staff read letter_forms" on public.letter_forms for SELECT to authenticated using (is_registered_staff());
create policy "Writer or admin manage letter_forms" on public.letter_forms for ALL to authenticated using ((is_admin() OR (lower(COALESCE(writer, ''::text)) = current_user_email()))) with check ((is_admin() OR is_registered_staff()));
create policy "Manage letter_sources" on public.letter_sources for ALL to authenticated using ((is_role_manager() OR (EXISTS ( SELECT 1
   FROM documents d
  WHERE ((d.id = letter_sources.document_id) AND ((d.uploaded_by = auth.uid()) OR (lower(COALESCE(d.uploaded_by_email, ''::text)) = current_user_email()) OR keeps_office_registers(d.office))))))) with check ((is_role_manager() OR (EXISTS ( SELECT 1
   FROM documents d
  WHERE ((d.id = letter_sources.document_id) AND ((d.uploaded_by = auth.uid()) OR (lower(COALESCE(d.uploaded_by_email, ''::text)) = current_user_email())))))));
create policy "Writer insert letters_to_sign" on public.letters_to_sign for INSERT to authenticated with check ((is_registered_staff() AND (lower(COALESCE(writer, ''::text)) = current_user_email())));
create policy "Writer or clerk letters_to_sign" on public.letters_to_sign for SELECT to authenticated using (((lower(COALESCE(writer, ''::text)) = current_user_email()) OR is_role_manager() OR is_diet_clerk() OR ((number_prefix ~ '^(SCHOOL|BPO|BEEO):'::text) AND keeps_office_registers(number_prefix))));
create policy "Writer or clerk update letters_to_sign" on public.letters_to_sign for UPDATE to authenticated using (((lower(COALESCE(writer, ''::text)) = current_user_email()) OR is_role_manager() OR is_diet_clerk() OR ((number_prefix ~ '^(SCHOOL|BPO|BEEO):'::text) AND keeps_office_registers(number_prefix))));
create policy "Office head manage office_letterheads" on public.office_letterheads for ALL to authenticated using ((is_admin() OR (office = ANY (kept_outside_offices())))) with check ((is_admin() OR (office = ANY (kept_outside_offices()))));
create policy "Staff read office_letterheads" on public.office_letterheads for SELECT to authenticated using (is_registered_staff());
create policy "Users read own profile or Admins read all" on public.profiles for SELECT to authenticated using (((id = auth.uid()) OR is_admin()));
create policy "Writer only saved_letters" on public.saved_letters for ALL to authenticated using ((lower(COALESCE(writer, ''::text)) = current_user_email())) with check ((lower(COALESCE(writer, ''::text)) = current_user_email()));
create policy "Manage school_groups" on public.school_groups for ALL to authenticated using ((is_role_manager() OR ((office = ANY (current_user_offices())) AND keeps_office_registers(office)))) with check ((is_role_manager() OR ((office = ANY (current_user_offices())) AND keeps_office_registers(office))));
create policy "Read school_groups" on public.school_groups for SELECT to authenticated using ((is_role_manager() OR (office = ANY (current_user_offices()))));
create policy "Admins manage schools" on public.schools for ALL to authenticated using (is_admin()) with check (is_admin());
create policy "Staff read schools" on public.schools for SELECT to authenticated using (is_registered_staff());
create policy "Admins manage school requests" on public.schools_to_add for ALL to authenticated using (is_admin()) with check (is_admin());
create policy "Staff submit school requests" on public.schools_to_add for INSERT to authenticated with check (is_registered_staff());
create policy "Admins manage site_config" on public.site_config for ALL to authenticated using (is_admin()) with check (is_admin());
create policy "Public read site_config" on public.site_config for SELECT to anon,authenticated using (true);
create policy "Admins manage site_photos" on public.site_photos for ALL to authenticated using (is_admin()) with check (is_admin());
create policy "Public read site_photos" on public.site_photos for SELECT to anon,authenticated using (true);
create policy "Admins manage staff" on public.staff for ALL to authenticated using (is_admin()) with check (is_admin());
create policy "Scoped read staff directory" on public.staff for SELECT to authenticated using ((is_role_holder() OR (lower(TRIM(BOTH FROM email)) = current_user_email()) OR is_office_head_of(current_user_email(), 'DIET'::text) OR (staff_office_key(role, group_name, block, udise) = ANY (kept_outside_offices()))));
create policy "Admins manage teachers_to_add" on public.teachers_to_add for ALL to authenticated using (is_admin()) with check (is_admin());
create policy "Heads read own school teachers_to_add" on public.teachers_to_add for SELECT to authenticated using ((('SCHOOL:'::text || udise_key(udise_code)) = ANY (kept_outside_offices())));
create policy "Admins assign user_groups" on public.user_groups for INSERT to authenticated with check (is_admin());
create policy "Admins read all user_groups" on public.user_groups for SELECT to authenticated using (((user_id = auth.uid()) OR is_admin()));
create policy "Admins remove user_groups" on public.user_groups for DELETE to authenticated using (is_admin());
create policy "Users read own group memberships" on public.user_groups for SELECT to authenticated using ((user_id = auth.uid()));
CREATE TRIGGER on_auth_user_created AFTER INSERT ON auth.users FOR EACH ROW EXECUTE FUNCTION handle_new_user();
CREATE TRIGGER trg_documents_rights BEFORE UPDATE ON public.documents FOR EACH ROW EXECUTE FUNCTION enforce_document_rights();
grant select,insert,update,delete on all tables in schema public to authenticated, service_role;
grant usage, select on all sequences in schema public to authenticated, service_role;
grant select on public.site_config, public.site_photos to anon;
-- eDak: new tables for staff and schools, as designed on 1 January 2027 for the DIET Chamba website
--
--   people             one row per person
--   postings           one row per charge: which office, designation, head or not, from and to which date
--   school_list        one row per school, by its UDISE code
--   intervention_list  the names
--   coordinators       who coordinates which intervention, at which office
--   blocks             gets the school at the block headquarters
--
-- The names staff, schools and interventions stay as views made from the new tables, and writing to them writes to
-- the new tables, so every function and page of eDak goes on working. The old tables are kept, unchanged, in the
-- schema old_tables. The last step compares every old row with the new one and stops everything when one differs.

set local lock_timeout = '10s';
set local check_function_bodies = off;

/* ---------------- 1. the old tables are put aside ---------------- */

create schema if not exists old_tables;
revoke all on schema old_tables from public;
comment on schema old_tables is 'Staff, schools and interventions as they were before the new tables. Kept as a backup, not used.';

drop view public.interventions_resolved;
drop policy "DEOs manage own block directory_entries" on public.directory_entries;

alter table public.staff set schema old_tables;
alter table public.schools set schema old_tables;
alter table public.interventions set schema old_tables;
revoke all on all tables in schema old_tables from public, anon, authenticated, service_role;

/* ---------------- 2. the new tables ---------------- */

create table public.school_list (
  udise text primary key check (udise ~ '^[0-9]{11}$'),
  id uuid not null unique default gen_random_uuid(),
  name text not null,
  school_type text,
  block text references public.blocks(name) on update cascade,
  cluster_udise text references public.school_list(udise) on update cascade on delete set null,
  cluster_name text,
  pm_shri boolean not null default false,
  cbse boolean not null default false,
  kgbv boolean not null default false,
  kgbv_name text,
  email text,
  status text not null default 'Open' check (status in ('Open', 'Closed'))
);
comment on column public.school_list.cluster_name is 'The cluster as written in the UDISE sheet';
comment on column public.school_list.kgbv is 'A KGBV hostel is attached to this school';
comment on column public.school_list.email is 'Email of the school office; the email of the head is in people';

create table public.people (
  id uuid primary key default gen_random_uuid(),
  name text not null default '',
  mobile text not null default '',
  email text,
  role text not null default '',
  national_code text,
  drive_access text,
  in_staff_list boolean not null default false,
  added_at timestamptz not null default now()
);
comment on column public.people.in_staff_list is 'Is in the Staff list. Others are only known as head of a school, warden or coordinator, and cannot sign in';

create table public.postings (
  id uuid primary key default gen_random_uuid(),
  person_id uuid not null references public.people(id) on delete cascade,
  office text not null default '',
  designation text,
  is_head boolean not null default false,
  is_main boolean not null default false,
  may_publish boolean not null default false,
  from_date date default current_date,
  to_date date,
  added_by text,
  created_at timestamptz not null default clock_timestamp(),
  check (to_date is null or from_date is null or to_date >= from_date)
);
comment on column public.postings.office is 'DIET, SCHOOL:<udise>, SCHOOL:9... (KGBV hostel), BPO:<block>, BEEO:<block>, DEO:<block>; empty = only a contact';
comment on column public.postings.from_date is 'Empty = since before these tables were made';
comment on column public.postings.may_publish is 'Office Head access';

create table public.intervention_list (
  id uuid primary key default gen_random_uuid(),
  name text not null unique
);

create table public.coordinators (
  intervention_id uuid not null references public.intervention_list(id) on delete cascade,
  office text not null,
  person_id uuid not null references public.people(id) on delete cascade,
  primary key (intervention_id, office, person_id)
);

alter table public.blocks add column headquarters_udise text references public.school_list(udise) on update cascade on delete set null;

create unique index people_email_in_staff on public.people (lower(trim(email))) where in_staff_list;
create index people_email on public.people (lower(trim(email)));
create index people_mobile on public.people (public.mobile_key(mobile));
create unique index postings_one_main on public.postings (person_id) where is_main and to_date is null;
create index postings_person on public.postings (person_id);
create index postings_office on public.postings (office) where to_date is null;
create index school_list_udise_key on public.school_list (public.udise_key(udise));
create index school_list_block on public.school_list (block);
create index school_list_cluster on public.school_list (cluster_udise);
create index coordinators_person on public.coordinators (person_id);

/* ---------------- 3. offices ---------------- */

create function public._office_udise(p_office text) returns text language sql immutable as $$
  select case when p_office like 'SCHOOL:9%' then '0' || substr(p_office, 9)
              when p_office like 'SCHOOL:%' then substr(p_office, 8) end;
$$;

-- The office of a group, block and UDISE code. A place that is not complete keeps what is known, such as 'GSSS:Chamba'.
create function public._office_of(p_group text, p_block text, p_udise text) returns text
language plpgsql stable set search_path to 'public' as $$
declare
  g text := trim(coalesce(p_group, ''));
  b text := coalesce(public.canonical_block(p_block), trim(coalesce(p_block, '')));
  u text := public.udise_key(p_udise);
begin
  if g = '' then return ''; end if;
  if g = 'DIET' then return 'DIET'; end if;
  if g in ('GSSS', 'GHS', 'GMS', 'CGPS', 'GPS') and u <> '' then return 'SCHOOL:' || u; end if;
  if g = 'KGBV Wardens' and u <> '' then return public.hostel_key(u); end if;
  return case g when 'BPOs' then 'BPO' when 'BEEOs' then 'BEEO' when 'DEOs' then 'DEO' else g end || ':' || b;
end;
$$;

create function public._group_of(p_office text, p_school_type text) returns text language sql immutable as $$
  select case when coalesce(p_office, '') = '' then ''
              when p_office = 'DIET' then 'DIET'
              when p_office like 'SCHOOL:9%' then 'KGBV Wardens'
              when p_office like 'SCHOOL:%' then coalesce(p_school_type, '')
              when p_office like 'BPO:%' then 'BPOs'
              when p_office like 'BEEO:%' then 'BEEOs'
              when p_office like 'DEO:%' then 'DEOs'
              else split_part(p_office, ':', 1) end;
$$;

-- The school that a cluster name of the UDISE sheet means, such as 'GSSS AIL (CLU1100229)'; empty when not sure.
create function public._cluster_school(p_cluster text, p_block text) returns text
language sql stable set search_path to 'public' as $$
  with n as (select lower(trim(regexp_replace(coalesce(p_cluster, ''), '\([^)]*\)\s*$', ''))) as name),
  hit as (select s.udise, s.block from public.school_list s, n where n.name <> '' and s.school_type = 'GSSS' and lower(trim(s.name)) = n.name)
  select case when (select count(*) from hit where block = p_block) = 1 then (select udise from hit where block = p_block)
              when (select count(*) from hit) = 1 then (select udise from hit) end;
$$;

/* ---------------- 4. moving the rows ---------------- */

insert into public.school_list (id, udise, name, school_type, block, cluster_name, pm_shri, cbse, kgbv, email)
select id, public.udise_key(udise_code), school_name, school_type, public.canonical_block(block), cluster,
       coalesce(pm_shri, '') = 'Yes', coalesce(cbse, '') = 'Yes', coalesce(kgbv_hostel, '') = 'Yes', school_email
from old_tables.schools;

update public.school_list s set cluster_udise = coalesce(nullif(public.udise_key(o.reports_to), ''), public._cluster_school(s.cluster_name, s.block))
from old_tables.schools o where o.id = s.id
  and coalesce(nullif(public.udise_key(o.reports_to), ''), public._cluster_school(s.cluster_name, s.block)) <> s.udise;

-- The Staff list. Nobody gets or loses access: the same people, with the same id, role, office and head access.
insert into public.people (id, name, mobile, email, role, national_code, drive_access, in_staff_list, added_at)
select id, coalesce(name, ''), coalesce(mobile, ''), email, coalesce(role, ''), national_code, drive_access, true, coalesce(added_at, now())
from old_tables.staff;

insert into public.postings (person_id, office, designation, is_head, is_main, may_publish, from_date, added_by)
select s.id, o.office, s.designation,
       coalesce(s.office_head_of, '') <> '' or public.is_head_designation(s.group_name, s.designation)
         or (s.group_name = 'KGBV Wardens' and coalesce(s.designation, '') ~* '^((kgbv|hostel)\s+)*warden|^\s*$'), true,
       coalesce(s.office_head_of, '') <> '' and s.office_head_of = o.office, null, s.source
from old_tables.staff s, lateral (select public._office_of(s.group_name, s.block, s.udise) as office) o;

insert into public.postings (person_id, office, designation, is_head, from_date)
select id, trim(second_charge), 'BPO', true, null from old_tables.staff where trim(coalesce(second_charge, '')) <> '';

-- Heads and wardens named in the list of schools, and coordinators: known persons, who cannot sign in by this.
-- The same name with the same number and email is one person, also with two schools.
create temp table moved on commit drop as
with named as (
  select 'SCHOOL:' || public.udise_key(udise_code) as office, trim(coalesce(head_name, '')) as name, coalesce(whatsapp_number, '') as mobile, lower(trim(coalesce(email, ''))) as email, designation, null::uuid as iv, 1 as o
  from old_tables.schools where concat(trim(head_name), trim(whatsapp_number), trim(email), trim(designation)) <> ''
  union all
  select public.hostel_key(udise_code), trim(coalesce(warden_name, '')), coalesce(warden_whatsapp, ''), lower(trim(coalesce(warden_email, ''))), 'KGBV Warden', null, 2
  from old_tables.schools where concat(trim(warden_name), trim(warden_whatsapp), trim(warden_email)) <> ''
  union all
  select '', trim(coalesce(coordinator, '')), coalesce(phone, ''), lower(trim(coalesce(email, ''))), designation, id, 3
  from old_tables.interventions where concat(trim(coordinator), trim(phone), trim(email)) <> ''
)
select n.*, k.key, null::uuid as person, false as known
from named n, lateral (select case when public.name_key(n.name) <> '' and public.mobile_key(n.mobile) <> ''
  then concat_ws('|', n.name, n.mobile, n.email, case when n.iv is not null then 'c' || coalesce(n.designation, '') end) else coalesce(n.iv::text, n.office) end as key) k;

-- Somebody who is in the Staff list already, with the same name and the same email or number.
update moved m set person = p.id, known = true
from old_tables.staff p
where public.name_key(p.name) <> '' and public.name_key(p.name) = public.name_key(m.name)
  and ((m.email <> '' and lower(trim(p.email)) = m.email and (m.mobile = '' or p.mobile = m.mobile))
    or (m.email in ('', lower(trim(p.email))) and public.mobile_key(m.mobile) <> '' and public.mobile_key(p.mobile) = public.mobile_key(m.mobile)))
  and m.iv is not null;
update moved m set person = k.id from (select key, gen_random_uuid() as id from (select distinct key from moved where person is null) d) k where m.person is null and m.key = k.key;

insert into public.people (id, name, mobile, email)
select distinct on (person) person, name, mobile, nullif(email, '') from moved where not known order by person;

insert into public.postings (person_id, office, designation, is_head, is_main, from_date, added_by)
select person, office, designation, office <> '', row_number() over (partition by person order by o, office) = 1, null,
       case o when 1 then 'List of schools' when 2 then 'List of schools' else 'Interventions' end
from (select distinct on (person, office) person, office, designation, o from moved where not known order by person, office) m;

insert into public.intervention_list (id, name) select id, name from old_tables.interventions;
insert into public.coordinators (intervention_id, office, person_id) select distinct iv, 'DIET', person from moved where iv is not null;
-- The interventions of the staff of an office.
insert into public.coordinators (intervention_id, office, person_id)
select distinct i.id, p.office, s.id
from old_tables.staff s
join public.postings p on p.person_id = s.id and p.is_main and p.office not in ('', 'DIET')
cross join lateral regexp_split_to_table(coalesce(s.school_interventions, ''), '\s*[|;\n]+\s*') x
join public.intervention_list i on lower(trim(i.name)) = lower(trim(x));

/* ---------------- 5. staff, schools and interventions as before, made from the new tables ---------------- */

create view public.staff with (security_invoker = true) as
select p.id, p.email, p.role, p.added_at, p.name,
  public._group_of(m.office, s.school_type) as group_name,
  m.added_by as source,
  case when s.udise is not null then coalesce(s.block, '') when m.office = 'DIET' then '' else split_part(coalesce(m.office, ''), ':', 2) end as block,
  m.designation, p.mobile,
  coalesce(s.name, '') as school,
  coalesce(s.udise, '') as udise,
  case when m.may_publish then m.office else '' end as office_head_of,
  coalesce((select string_agg(i.name, ' | ' order by i.name) from public.coordinators c join public.intervention_list i on i.id = c.intervention_id
    where c.person_id = p.id and c.office = m.office and m.office <> 'DIET'), '') as school_interventions,
  coalesce((select x.office from public.postings x where x.person_id = p.id and x.to_date is null and not x.is_main and x.office like 'BPO:%' order by x.created_at limit 1), '') as second_charge,
  p.drive_access,
  case when m.office not like 'SCHOOL:9%' then s.cluster_udise end as reports_to_udise,
  case when s.udise is not null and m.office not like 'SCHOOL:9%' then
    concat_ws(' | ', case when s.pm_shri then 'PMSHRI' end, case when s.cbse then 'CBSE' end, case when s.kgbv then 'KGBVSCHOOL' end) end as school_marks,
  s.kgbv_name,
  case when m.office not like 'SCHOOL:9%' then s.email end as school_email,
  p.national_code
from public.people p
left join public.postings m on m.person_id = p.id and m.is_main and m.to_date is null
left join public.school_list s on s.udise = public._office_udise(m.office)
where p.in_staff_list;

-- The head of an office: somebody in the Staff list goes before a name from the list of schools, then the newest.
create function public._head_posting(p_office text) returns uuid
language sql stable set search_path to 'public' as $$
  select h.id from public.postings h join public.people p on p.id = h.person_id
  where h.office = p_office and h.is_head and h.to_date is null
  order by p.in_staff_list desc, h.may_publish desc, h.created_at desc, h.id limit 1;
$$;

create view public.schools with (security_invoker = true) as
select s.id, s.block, s.cluster_name as cluster, s.school_type, s.name as school_name, s.udise as udise_code, s.cluster_udise as reports_to,
  hp.name as head_name, h.designation, hp.mobile as whatsapp_number, case when hp.email not like 'no-email:%' then hp.email end as email,
  case when s.pm_shri then 'Yes' else 'No' end as pm_shri,
  case when s.cbse then 'Yes' else 'No' end as cbse,
  case when s.kgbv then 'Yes' else 'No' end as kgbv_hostel,
  wp.name as warden_name, wp.mobile as warden_whatsapp, wp.email as warden_email,
  s.email as school_email
from public.school_list s
left join lateral (select h.person_id, h.designation from public.postings h join public.people p on p.id = h.person_id
  where h.office = 'SCHOOL:' || s.udise and h.is_head and h.to_date is null
  order by p.in_staff_list desc, h.may_publish desc, h.created_at desc, h.id limit 1) h on true
left join public.people hp on hp.id = h.person_id
left join lateral (select h.person_id from public.postings h join public.people p on p.id = h.person_id
  where h.office = 'SCHOOL:9' || substr(s.udise, 2) and h.is_head and h.to_date is null
  order by p.in_staff_list desc, h.may_publish desc, h.created_at desc, h.id limit 1) w on true
left join public.people wp on wp.id = w.person_id;

create view public.interventions with (security_invoker = true) as
select i.id, i.name, p.name as coordinator, d.designation, p.mobile as phone, p.email
from public.intervention_list i
left join lateral (select c.person_id from public.coordinators c where c.intervention_id = i.id and c.office = 'DIET' order by c.person_id limit 1) c on true
left join public.people p on p.id = c.person_id
left join lateral (select x.designation from public.postings x where x.person_id = p.id
  order by x.to_date is null desc, x.is_main desc, x.created_at desc limit 1) d on true;

create view public.interventions_resolved with (security_invoker = true) as
select id, name, coordinator, designation, phone, email from public.interventions;

/* ---------------- 6. writing ---------------- */

-- Ends a posting. One that was made today goes, as it was a mistake or a step on the way.
create function public._end_posting(p_id uuid) returns void language plpgsql set search_path to 'public' as $$
begin
  delete from public.postings where id = p_id and from_date = current_date;
  if not found then update public.postings set to_date = current_date, is_main = false where id = p_id; end if;
end;
$$;

-- Ends a posting of somebody who is not in the Staff list, and forgets the person when nothing else names them.
create function public._end_named(p_posting uuid) returns void language plpgsql set search_path to 'public' as $$
declare v_person uuid;
begin
  select person_id into v_person from public.postings where id = p_posting;
  perform public._end_posting(p_posting);
  delete from public.people p where p.id = v_person and not p.in_staff_list
    and not exists (select 1 from public.postings x where x.person_id = p.id) and not exists (select 1 from public.coordinators c where c.person_id = p.id);
  -- Another posting becomes the main one.
  update public.postings set is_main = true where id = (select x.id from public.postings x where x.person_id = v_person and x.to_date is null order by x.created_at limit 1)
    and not exists (select 1 from public.postings x where x.person_id = v_person and x.to_date is null and x.is_main);
end;
$$;

-- The school of an office is there; details that are given and new are written to it.
create function public._school_for(p_udise text, p_name text, p_type text, p_block text) returns void language plpgsql set search_path to 'public' as $$
begin
  insert into public.school_list (udise, name, school_type, block, kgbv)
  values (p_udise, coalesce(nullif(trim(p_name), ''), 'School ' || p_udise), case when p_type <> 'KGBV Wardens' then p_type end, public.canonical_block(p_block), p_type = 'KGBV Wardens')
  on conflict (udise) do nothing;
end;
$$;

create function public._set_coordinates(p_person uuid, p_office text, p_names text) returns void language plpgsql set search_path to 'public' as $$
declare v_ids uuid[];
begin
  if p_office in ('', 'DIET') then return; end if;
  select coalesce(array_agg(distinct i.id), '{}') into v_ids
  from regexp_split_to_table(coalesce(p_names, ''), '\s*[|;\n]+\s*') x join public.intervention_list i on lower(trim(i.name)) = lower(trim(x));
  delete from public.coordinators where person_id = p_person and office = p_office and intervention_id <> all(v_ids);
  insert into public.coordinators (intervention_id, office, person_id) select unnest(v_ids), p_office, p_person on conflict do nothing;
end;
$$;

-- Writes one row of Staff: NEW is what the row says now, OLD what it said (on a change).
create function public._staff_write() returns trigger language plpgsql security definer set search_path to 'public' as $$
declare
  v_add boolean := tg_op = 'INSERT';
  v_office text; v_was text := ''; v_head boolean; v_main public.postings%rowtype; v_udise text; v_waiting uuid; v_type text; v_mail text;
begin
  if tg_op = 'DELETE' then
    delete from public.coordinators where person_id = old.id and office <> 'DIET';
    perform public._end_posting(x.id) from public.postings x where x.person_id = old.id and x.to_date is null;
    update public.people set in_staff_list = false, role = '', drive_access = null where id = old.id;
    delete from public.people p where p.id = old.id
      and not exists (select 1 from public.postings x where x.person_id = p.id) and not exists (select 1 from public.coordinators c where c.person_id = p.id);
    return old;
  end if;

  v_office := public._office_of(new.group_name, new.block, new.udise);
  v_udise := public._office_udise(v_office);
  v_mail := lower(trim(coalesce(new.email, '')));
  if not v_add then v_was := public._office_of(old.group_name, old.block, old.udise); end if;
  if v_udise is not null then perform public._school_for(v_udise, new.school, new.group_name, new.block); end if;
  v_head := v_office <> '' and (v_mail like 'no-email:%' or coalesce(nullif(trim(new.office_head_of), '') = v_office, false)
    or public.is_head_designation(new.group_name, new.designation)
    or (new.group_name = 'KGBV Wardens' and coalesce(new.designation, '') ~* '^((kgbv|hostel)\s+)*warden|^\s*$'));

  -- The person. Somebody known only by name is taken over when the name agrees with the same email, number or post.
  if v_add then
    select p.id into new.id from public.people p
    where not p.in_staff_list and public.name_key(p.name) <> '' and public.name_key(p.name) = public.name_key(new.name)
      and ((v_mail <> '' and lower(trim(p.email)) = v_mail)
        or (public.mobile_key(new.mobile) <> '' and public.mobile_key(p.mobile) = public.mobile_key(new.mobile))
        or (v_head and v_udise is not null and exists (select 1 from public.postings x where x.person_id = p.id and x.office = v_office and x.is_head and x.to_date is null)))
    order by lower(trim(p.email)) = v_mail desc nulls last, p.added_at limit 1;
    if new.id is null then
      new.id := gen_random_uuid();
      insert into public.people (id) values (new.id);
    end if;
    new.added_at := coalesce(new.added_at, now());
  end if;
  update public.people set name = trim(coalesce(new.name, '')), mobile = coalesce(new.mobile, ''), email = new.email, role = trim(coalesce(new.role, '')),
    national_code = new.national_code, drive_access = new.drive_access, added_at = coalesce(new.added_at, added_at), in_staff_list = true
  where id = new.id;

  -- The main post.
  select * into v_main from public.postings x where x.person_id = new.id and x.is_main and x.to_date is null;
  if v_main.id is not null and v_main.office <> v_office then
    if v_add and v_main.is_head and v_main.office <> '' then
      update public.postings set is_main = false where id = v_main.id;      -- stays head of the school of the list
      v_main := null;
    else
      delete from public.coordinators where person_id = new.id and office = v_main.office and office <> 'DIET';
      -- A place that was not complete, or a mistake of today, is corrected; everything else is a transfer.
      if v_main.office <> '' and v_main.from_date is distinct from current_date and v_main.office !~ '^(GSSS|GHS|GMS|CGPS|GPS|KGBV Wardens):' then
        perform public._end_posting(v_main.id);
        v_main := null;
      end if;
    end if;
  end if;
  if v_main.id is null then
    select * into v_main from public.postings x where x.person_id = new.id and x.office = v_office and x.to_date is null limit 1;
  end if;
  if v_main.id is null then
    insert into public.postings (person_id, office, is_main) values (new.id, v_office, true) returning * into v_main;
  end if;
  update public.postings set office = v_office, is_main = true, designation = new.designation, is_head = v_head, added_by = new.source,
    may_publish = v_office <> '' and coalesce(trim(new.office_head_of) = v_office, false)
  where id = v_main.id;

  -- The school: only its head speaks for it.
  if v_udise is not null then
    select school_type into v_type from public.school_list where udise = v_udise;
    if v_office not like 'SCHOOL:9%' and v_type is distinct from new.group_name then
      if coalesce(v_type, '') = '' or (v_head and not v_add) then
        update public.school_list set school_type = new.group_name where udise = v_udise;
      elsif not v_add then
        raise exception 'The school with UDISE % is a % in the list of schools. Correct the school or the UDISE code first.', v_udise, v_type;
      end if;
    end if;
    if not v_add and v_was = v_office and v_head and v_office not like 'SCHOOL:9%' then
      update public.school_list set
        name = case when new.school is distinct from old.school and trim(coalesce(new.school, '')) <> '' then trim(new.school) else name end,
        block = case when new.block is distinct from old.block then coalesce(public.canonical_block(new.block), block) else block end
      where udise = v_udise;
    end if;
    update public.school_list s set
      cluster_udise = case when coalesce(new.reports_to_udise, '') <> '' and (v_add or new.reports_to_udise is distinct from old.reports_to_udise)
        then (select c.udise from public.school_list c where c.udise = public.udise_key(new.reports_to_udise) and c.udise <> s.udise) else cluster_udise end,
      kgbv_name = case when coalesce(new.kgbv_name, '') <> '' and (v_add or new.kgbv_name is distinct from old.kgbv_name) then new.kgbv_name else kgbv_name end,
      email = case when v_office not like 'SCHOOL:9%' and coalesce(new.school_email, '') <> '' and (v_add or new.school_email is distinct from old.school_email) then new.school_email else email end
    where udise = v_udise and v_head;
    -- The name that the list of schools gave as head makes room for the head in the Staff list.
    if v_head then
      for v_waiting in select x.id from public.postings x join public.people p on p.id = x.person_id
        where x.office = v_office and x.is_head and x.to_date is null and not p.in_staff_list loop
        perform public._end_named(v_waiting);
      end loop;
    end if;
  end if;

  -- The second charge (Principal who is also BPO).
  if coalesce(trim(new.second_charge), '') is distinct from (case when v_add then '' else coalesce(trim(old.second_charge), '') end) then
    perform public._end_posting(x.id) from public.postings x
    where x.person_id = new.id and x.to_date is null and not x.is_main and x.office like 'BPO:%' and x.office <> coalesce(trim(new.second_charge), '');
    if coalesce(trim(new.second_charge), '') not in ('', v_office)
       and not exists (select 1 from public.postings x where x.person_id = new.id and x.to_date is null and x.office = trim(new.second_charge)) then
      insert into public.postings (person_id, office, designation, is_head) values (new.id, trim(new.second_charge), 'BPO', true);
    end if;
  end if;

  if v_add or new.school_interventions is distinct from old.school_interventions then
    perform public._set_coordinates(new.id, v_office, new.school_interventions);
  end if;
  return new;
end;
$$;
create trigger staff_write instead of insert or update or delete on public.staff for each row execute function public._staff_write();

-- The head (or warden) that the list of schools names.
create function public._named_head(p_office text, p_name text, p_designation text, p_mobile text, p_email text) returns void
language plpgsql set search_path to 'public' as $$
declare
  v_id uuid := public._head_posting(p_office); v_person public.people%rowtype; v_new uuid;
begin
  p_name := trim(coalesce(p_name, '')); p_mobile := trim(coalesce(p_mobile, '')); p_email := nullif(lower(trim(coalesce(p_email, ''))), '');
  if v_id is not null then
    select p.* into v_person from public.people p join public.postings x on x.person_id = p.id where x.id = v_id;
    -- Details of somebody in the Staff list are changed in the Staff list only.
    if v_person.in_staff_list then return; end if;
    if public.same_name(v_person.name, p_name) then
      update public.people set name = p_name, mobile = p_mobile, email = p_email where id = v_person.id;
      update public.postings set designation = p_designation where id = v_id;
      return;
    end if;
    perform public._end_named(v_id);
  end if;
  if concat(p_name, p_mobile, p_email) = '' then return; end if;
  -- The head of another school too: the same name and number, not in the Staff list.
  select p.id into v_new from public.people p where not p.in_staff_list and public.name_key(p_name) <> '' and public.name_key(p.name) = public.name_key(p_name)
    and public.mobile_key(p_mobile) <> '' and public.mobile_key(p.mobile) = public.mobile_key(p_mobile) and coalesce(lower(p.email), '') = coalesce(p_email, '') limit 1;
  if v_new is null then insert into public.people (name, mobile, email) values (p_name, p_mobile, p_email) returning id into v_new; end if;
  insert into public.postings (person_id, office, designation, is_head, is_main, added_by)
  values (v_new, p_office, p_designation, true, not exists (select 1 from public.postings x where x.person_id = v_new and x.is_main and x.to_date is null), 'List of schools');
end;
$$;

create function public._schools_write() returns trigger language plpgsql security definer set search_path to 'public' as $$
declare v_udise text; v_add boolean := tg_op = 'INSERT'; v_cluster text;
begin
  if tg_op = 'DELETE' then
    if exists (select 1 from public.postings x join public.people p on p.id = x.person_id where public._office_udise(x.office) = old.udise_code and x.to_date is null and p.in_staff_list) then
      raise exception 'People of the Staff list work at this school. Remove or transfer them first.';
    end if;
    perform public._end_named(x.id) from public.postings x where public._office_udise(x.office) = old.udise_code and x.to_date is null;
    delete from public.school_list where udise = old.udise_code;
    return old;
  end if;
  v_udise := public.udise_key(new.udise_code);
  if v_udise = '' then raise exception 'Enter the 11-digit UDISE code of the school.'; end if;
  if not v_add and v_udise <> old.udise_code then raise exception 'The UDISE code of a school cannot be changed here.'; end if;

  v_cluster := nullif(public.udise_key(new.reports_to), '');
  if v_cluster is null and (v_add or new.cluster is distinct from old.cluster) then v_cluster := public._cluster_school(new.cluster, public.canonical_block(new.block)); end if;
  if v_cluster = v_udise or not exists (select 1 from public.school_list where udise = v_cluster) then v_cluster := null; end if;

  new.id := coalesce(new.id, gen_random_uuid());
  insert into public.school_list as s (id, udise, name, school_type, block, cluster_udise, cluster_name, pm_shri, cbse, kgbv, email)
  values (new.id, v_udise, new.school_name, new.school_type, public.canonical_block(new.block), v_cluster, new.cluster,
    coalesce(new.pm_shri, '') = 'Yes', coalesce(new.cbse, '') = 'Yes', coalesce(new.kgbv_hostel, '') = 'Yes', new.school_email)
  on conflict (udise) do update set name = excluded.name, school_type = excluded.school_type, block = excluded.block, cluster_udise = excluded.cluster_udise,
    cluster_name = excluded.cluster_name, pm_shri = excluded.pm_shri, cbse = excluded.cbse, kgbv = excluded.kgbv, email = excluded.email
  returning s.id into new.id;

  if v_add or (new.head_name, new.designation, new.whatsapp_number, new.email) is distinct from (old.head_name, old.designation, old.whatsapp_number, old.email) then
    perform public._named_head('SCHOOL:' || v_udise, new.head_name, new.designation, new.whatsapp_number, new.email);
  end if;
  if v_add or (new.warden_name, new.warden_whatsapp, new.warden_email) is distinct from (old.warden_name, old.warden_whatsapp, old.warden_email) then
    perform public._named_head(public.hostel_key(v_udise), new.warden_name, 'KGBV Warden', new.warden_whatsapp, new.warden_email);
  end if;
  return new;
end;
$$;
create trigger schools_write instead of insert or update or delete on public.schools for each row execute function public._schools_write();

create function public._interventions_write() returns trigger language plpgsql security definer set search_path to 'public' as $$
declare v_person uuid; v_last uuid; v_mail text; v_key text;
begin
  if tg_op = 'DELETE' then
    select person_id into v_last from public.coordinators where intervention_id = old.id and office = 'DIET' limit 1;
    delete from public.intervention_list where id = old.id;
    perform public._forget_contact(v_last);
    return old;
  end if;
  new.id := coalesce(new.id, gen_random_uuid());
  insert into public.intervention_list (id, name) values (new.id, trim(new.name)) on conflict (id) do update set name = excluded.name;
  if tg_op = 'UPDATE' and (new.coordinator, new.designation, new.phone, new.email) is not distinct from (old.coordinator, old.designation, old.phone, old.email) then return new; end if;

  v_mail := lower(trim(coalesce(new.email, ''))); v_key := public.mobile_key(new.phone);
  select person_id into v_last from public.coordinators where intervention_id = new.id and office = 'DIET' limit 1;
  if concat(trim(new.coordinator), v_mail, trim(new.phone)) <> '' then
    -- Whom these details mean: first somebody in the Staff list, then a contact.
    select p.id into v_person from public.people p
    where public.same_name(p.name, new.coordinator)
      and ((v_key <> '' and public.mobile_key(p.mobile) = v_key) or (v_mail <> '' and lower(trim(p.email)) = v_mail)
        or (p.id = v_last and public.name_key(p.name) <> '' and public.name_key(new.coordinator) <> ''))
    order by p.in_staff_list desc, (v_key <> '' and public.mobile_key(p.mobile) = v_key) desc, p.id = v_last desc nulls last, p.added_at limit 1;
    if v_person is null then
      insert into public.people (name, mobile, email) values (trim(coalesce(new.coordinator, '')), trim(coalesce(new.phone, '')), nullif(v_mail, '')) returning id into v_person;
      insert into public.postings (person_id, designation, is_main, added_by) values (v_person, new.designation, true, 'Interventions');
    else
      update public.people set name = coalesce(nullif(trim(new.coordinator), ''), name), mobile = coalesce(nullif(trim(new.phone), ''), mobile), email = coalesce(nullif(v_mail, ''), email)
      where id = v_person and not in_staff_list;
      update public.postings x set designation = coalesce(nullif(trim(new.designation), ''), designation) from public.people p
      where p.id = v_person and not p.in_staff_list and x.person_id = p.id and x.office = '' and x.to_date is null;
    end if;
  end if;
  delete from public.coordinators where intervention_id = new.id and office = 'DIET' and person_id is distinct from v_person;
  if v_person is not null then insert into public.coordinators values (new.id, 'DIET', v_person) on conflict do nothing; end if;
  if v_last is distinct from v_person then perform public._forget_contact(v_last); end if;
  return new;
end;
$$;
create trigger interventions_write instead of insert or update or delete on public.interventions for each row execute function public._interventions_write();

-- A contact who coordinates nothing any more goes.
create function public._forget_contact(p_person uuid) returns void language sql set search_path to 'public' as $$
  delete from public.people p where p.id = p_person and not p.in_staff_list
    and not exists (select 1 from public.coordinators c where c.person_id = p.id)
    and not exists (select 1 from public.postings x where x.person_id = p.id and x.office <> '');
$$;

-- The list of interventions of a person is now always written with ' | '; some functions only knew ';'.
create or replace function public._split_interventions(v text) returns text[] language sql immutable set search_path to 'public' as $$
  select coalesce(array(select trim(x) from unnest(regexp_split_to_array(coalesce(v, ''), '\s*[|;\n]+\s*')) as x where trim(x) <> ''), array[]::text[]);
$$;

/* ---------------- 7. who may read: as before. Writing is only through the functions of the website ---------------- */

alter table public.people enable row level security;
alter table public.postings enable row level security;
alter table public.school_list enable row level security;
alter table public.intervention_list enable row level security;
alter table public.coordinators enable row level security;

-- Offices whose staff the signed-in person may see, besides themselves; asked once for a whole list.
create function public._people_i_see() returns setof uuid language sql stable security definer set search_path to 'public' as $$
  select s.id from public.staff s
  where lower(trim(s.email)) = public.current_user_email() or public.staff_office_key(s.role, s.group_name, s.block, s.udise) = any (public.kept_outside_offices());
$$;
create function public._see_all_people() returns boolean language sql stable security definer set search_path to 'public' as $$
  select coalesce(public.is_role_holder(), false) or coalesce(public.is_office_head_of(public.current_user_email(), 'DIET'), false);
$$;

create policy "Read people" on public.people for select to authenticated using ((select public._see_all_people()) or id in (select public._people_i_see()));
create policy "Read postings" on public.postings for select to authenticated using ((select public._see_all_people()) or person_id in (select public._people_i_see()));
create policy "Read coordinators" on public.coordinators for select to authenticated using ((select public._see_all_people()) or person_id in (select public._people_i_see()));
create policy "Staff read schools" on public.school_list for select to authenticated using ((select public.is_registered_staff()));
create policy "Staff read interventions" on public.intervention_list for select to authenticated using ((select public.is_registered_staff()));

create policy "DEOs manage own block directory_entries" on public.directory_entries for all to authenticated
using (exists (select 1 from public.staff s where lower(trim(s.email)) = public.current_user_email() and public.is_valid_email(s.email)
  and trim(coalesce(s.group_name, '')) = 'DEOs' and lower(trim(coalesce(s.block, ''))) = lower(trim(coalesce(directory_entries.block, '')))))
with check (exists (select 1 from public.staff s where lower(trim(s.email)) = public.current_user_email() and public.is_valid_email(s.email)
  and trim(coalesce(s.group_name, '')) = 'DEOs' and lower(trim(coalesce(s.block, ''))) = lower(trim(coalesce(directory_entries.block, '')))));

revoke all on public.people, public.postings, public.school_list, public.intervention_list, public.coordinators,
  public.staff, public.schools, public.interventions, public.interventions_resolved from public, anon, authenticated, service_role;
grant select on public.people, public.postings, public.school_list, public.intervention_list, public.coordinators,
  public.staff, public.schools, public.interventions, public.interventions_resolved to authenticated;
revoke all on function public._end_posting(uuid), public._end_named(uuid), public._school_for(text, text, text, text), public._set_coordinates(uuid, text, text),
  public._named_head(text, text, text, text, text), public._forget_contact(uuid), public._head_posting(text), public._cluster_school(text, text),
  public._office_of(text, text, text), public._staff_write(), public._schools_write(), public._interventions_write(), public._people_i_see(), public._see_all_people() from public, anon, authenticated;
grant execute on function public._people_i_see(), public._see_all_people() to authenticated;

/* ---------------- 8. the check: every old row must come out the same, or nothing is changed ---------------- */

do $$
declare n int; t text;
begin
  select count(*), min(o.id::text) into n, t from old_tables.staff o left join public.staff s on s.id = o.id
  where s.id is null
    or (coalesce(o.email, ''), trim(coalesce(o.role, '')), coalesce(o.name, ''), trim(coalesce(o.group_name, '')), trim(coalesce(o.designation, '')), coalesce(o.mobile, ''), trim(coalesce(o.source, '')),
        trim(coalesce(o.second_charge, '')), coalesce(o.national_code, ''), coalesce(o.drive_access, ''), public.staff_office_key(o.role, o.group_name, o.block, o.udise),
        case when o.office_head_of = public._office_of(o.group_name, o.block, o.udise) then o.office_head_of else '' end)
    is distinct from
       (coalesce(s.email, ''), trim(coalesce(s.role, '')), coalesce(s.name, ''), s.group_name, trim(coalesce(s.designation, '')), coalesce(s.mobile, ''), trim(coalesce(s.source, '')),
        s.second_charge, coalesce(s.national_code, ''), coalesce(s.drive_access, ''), public.staff_office_key(s.role, s.group_name, s.block, s.udise), s.office_head_of)
    or (s.udise = '' and o.group_name not in ('', 'DIET') and lower(trim(coalesce(o.block, ''))) <> lower(s.block));
  if n > 0 then raise exception 'Stopped, nothing was changed: % staff rows would be different (first %)', n, t; end if;
  if exists (select 1 from old_tables.staff where trim(coalesce(office_head_of, '')) <> '' and office_head_of <> public._office_of(group_name, block, udise)) then
    raise exception 'Stopped, nothing was changed: an Office Head is head of another office than their own';
  end if;
  if (select count(*) from public.staff) <> (select count(*) from old_tables.staff) then raise exception 'Stopped, nothing was changed: the number of staff is different'; end if;

  -- Where the head is in the Staff list, the details of the head come from there.
  select count(*), min(o.udise_code) into n, t from old_tables.schools o left join public.schools s on s.id = o.id
  left join lateral (select p.in_staff_list as listed from public.postings h join public.people p on p.id = h.person_id where h.id = public._head_posting('SCHOOL:' || s.udise_code)) l on true
  where s.id is null
    or (coalesce(o.block, ''), coalesce(o.cluster, ''), coalesce(o.school_type, ''), o.school_name, public.udise_key(o.udise_code), case when l.listed then coalesce(s.head_name, '') else trim(coalesce(o.head_name, '')) end, case when l.listed then coalesce(s.designation, '') else coalesce(o.designation, '') end,
        case when l.listed then coalesce(s.whatsapp_number, '') else coalesce(o.whatsapp_number, '') end, case when l.listed then coalesce(s.email, '') else lower(trim(coalesce(o.email, ''))) end,
        coalesce(nullif(o.pm_shri, ''), 'No'), coalesce(nullif(o.cbse, ''), 'No'), coalesce(nullif(o.kgbv_hostel, ''), 'No'), trim(coalesce(o.warden_name, '')), coalesce(o.warden_whatsapp, ''), lower(trim(coalesce(o.warden_email, ''))), coalesce(o.school_email, ''))
    is distinct from
       (coalesce(s.block, ''), coalesce(s.cluster, ''), coalesce(s.school_type, ''), s.school_name, s.udise_code, coalesce(s.head_name, ''), coalesce(s.designation, ''), coalesce(s.whatsapp_number, ''), coalesce(s.email, ''),
        s.pm_shri, s.cbse, s.kgbv_hostel, coalesce(s.warden_name, ''), coalesce(s.warden_whatsapp, ''), coalesce(s.warden_email, ''), coalesce(s.school_email, ''));
  if n > 0 then raise exception 'Stopped, nothing was changed: % schools would be different (first %)', n, t; end if;

  select count(*), min(o.name) into n, t from old_tables.interventions o left join public.interventions s on s.id = o.id
  where o.name is distinct from s.name or not public.same_name(o.coordinator, s.coordinator) or trim(coalesce(o.coordinator, '')) = '' and coalesce(s.coordinator, '') <> ''
    -- The details of a coordinator in the Staff list come from there, as the website shows them already.
    or not exists (select 1 from public.coordinators c join public.people p on p.id = c.person_id where c.intervention_id = s.id and c.office = 'DIET' and p.in_staff_list)
       and (trim(coalesce(o.coordinator, '')), trim(coalesce(o.designation, '')), coalesce(o.phone, ''), lower(trim(coalesce(o.email, ''))))
         is distinct from (coalesce(s.coordinator, ''), trim(coalesce(s.designation, '')), coalesce(s.phone, ''), coalesce(s.email, ''));
  if n > 0 then raise exception 'Stopped, nothing was changed: % interventions would be different (first %)', n, t; end if;
end;
$$;

-- eDak: closes the gaps in who may do and open what, found on 1 January 2027. Run after 01_staff_school_tables.sql.


-- 1. Staff, roles, categories and interventions are for Administrators only, as on the DIET Chamba website.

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

select pg_temp.patch('_require_admin', array[$q$if not (public.is_admin() or public.is_role_manager()) then$q$, $q$if not coalesce(public.is_admin(), false) then$q$]);


-- 2. A reply, an assignment, a forward or a diary entry needs a document that the person may open, or that came to the office.

create or replace function public._may_handle(p_doc uuid, p_office text) returns boolean language sql stable security definer set search_path to 'public' as $$
  select coalesce(public.can_view_document(p_doc), false) or coalesce(p_office, '') not in ('', 'DIET') and (
    exists (select 1 from public.letter_deliveries d where d.document_id = p_doc and public.delivery_matches_keys(d.offices, array[p_office]))
    or exists (select 1 from public.documents d where d.id = p_doc and d.office = p_office));
$$;
revoke all on function public._may_handle(uuid, text) from public;

select pg_temp.patch('letter_submit_action', array[$q$    if v_doc.id is null then raise exception 'Original document not found.'; end if;
$q$, $q$    if v_doc.id is null or not coalesce(public.is_registered_staff(), false) or not coalesce(public.can_view_document(v_doc.id), false) then
      raise exception 'Original document not found.';
    end if;
$q$,
  $q$    if v_ld.id is not null then$q$, $q$    if v_ld.id is not null and coalesce(public.can_view_document(v_ld.id), false) then$q$]);

select pg_temp.patch('letter_forward', array[$q$  if not exists (select 1 from public.documents where id = p_doc_id) then$q$, $q$  if not exists (select 1 from public.documents where id = p_doc_id) or not public._may_handle(p_doc_id, v_from_office) then$q$]);

select pg_temp.patch('letter_enter_office_diary', array[$q$  if v_doc.id is null then raise$q$, $q$  if v_doc.id is null or not public._may_handle(v_doc.id, v_office) then raise$q$]);

select pg_temp.patch('letter_assign', array[$q$    raise exception 'You do not have permission to assign this letter.';
  end if;
$q$, $q$    raise exception 'You do not have permission to assign this letter.';
  end if;
  if not public._may_handle(v_doc.id, v_office) then
    raise exception 'Document not found.';
  end if;
$q$]);


-- 3. A DEO works in their own block only, and never changes the role of anybody.

select pg_temp.patch('save_directory_entry', array[$q$    raise exception 'Schools need an 11-digit UDISE code.';
  end if;
$q$, $q$    raise exception 'Schools need an 11-digit UDISE code.';
  end if;
  if not v_is_mgr and v_udise <> '' and exists (select 1 from public.schools s where s.udise_code = v_udise and s.block is distinct from v_blk) then
    raise exception 'The school with UDISE % is in another block.', v_udise;
  end if;
$q$,
  $q$public._sync_user_groups_for_email(v_mail, v_grp, '')$q$, $q$public._sync_user_groups_for_email(v_mail, v_grp, coalesce((select s.role from public.staff s where lower(trim(s.email)) = v_mail limit 1), ''))$q$]);


-- 4. Tables are written only through the functions above. The four tables of the old test page (app.html) keep their own rules.
do $$
declare r record;
begin
  for r in select c.oid::regclass as t, c.relname from pg_class c where c.relnamespace = 'public'::regnamespace and c.relkind in ('r', 'v', 'p') loop
    execute format('revoke all on %s from public, anon', r.t);
    execute format('revoke truncate, references, trigger on %s from authenticated', r.t);
    if r.relname not in ('files', 'file_shares', 'groups', 'user_groups') then
      execute format('revoke insert, update, delete on %s from authenticated', r.t);
    end if;
  end loop;
end;
$$;
grant select on public.site_config, public.site_photos to anon;
alter policy "Users insert own files" on public.files with check (uploaded_by = auth.uid() and public.can_upload_document());

-- 5. Nobody calls a function without signing in. New functions: grant execute to authenticated where the website calls them.
do $$
declare r record;
begin
  for r in select p.oid::regprocedure as f, p.proname from pg_proc p
    where p.pronamespace = 'public'::regnamespace and p.prokind = 'f'
      and not exists (select 1 from pg_depend d where d.objid = p.oid and d.deptype = 'e')
      and has_function_privilege('anon', p.oid, 'execute') loop
    if r.proname <> 'handle_new_user' then execute format('grant execute on function %s to authenticated, service_role', r.f); end if;
    execute format('revoke execute on function %s from public, anon', r.f);
  end loop;
end;
$$;
alter default privileges revoke execute on functions from public;

-- eDak: Forward fills in the emails of the letter's "To" and "Copy to" by itself, as on the DIET Chamba website (PR 190 there). Run after 02.

-- A letter to "The Block Project Officer, ..., Tissa, District Chamba" is not for the block Chamba; and
-- "All Heads of GPS, District Chamba" is for every block. A block that is not known is for nobody.
select pg_temp.patch('_resolve_delivery_offices', array[$q$    v_low := lower(v_line);
$q$, $q$    if v_line !~* '^All (Heads|Wardens) of ' then v_line := regexp_replace(v_line, '(?i),\s*(District|Distt\.?)\s+Chamba\.?\s*$', ''); end if;
    v_low := lower(v_line);
$q$,
  $q$    if v_line ~* '^All (Heads|Wardens) of ' then
      v_blk := public.canonical_block(coalesce(substring(v_line from '(?i)Education Block\s+(.+)$'), ''));$q$, $q$    if v_line ~* '^All (Heads|Wardens) of ' then
      v_blk := case when v_line ~* 'Education Block\s' then public.canonical_block(substring(v_line from '(?i)Education Block\s+(.+)$')) else '' end;$q$]);

-- Whom a letter to this office reaches, as one line: the head of the block office, or the school.
create function public._office_mail(p_office text, out name text, out head text, out email text, out mobile text, out block text, out udise text)
language plpgsql stable security definer set search_path to 'public' as $$
declare v_kind text := split_part(p_office, ':', 1); v_at text := split_part(p_office, ':', 2);
begin
  if v_kind = 'SCHOOL' then
    select s.school_name, s.head_name, coalesce(nullif(trim(s.email), ''), nullif(trim(s.school_email), ''), ''), coalesce(s.whatsapp_number, ''), s.block, s.udise_code
      into name, head, email, mobile, block, udise from public.schools s where s.udise_code = v_at;
  elsif v_kind in ('BPO', 'BEEO') then
    name := v_kind || ' ' || v_at; block := v_at;
    select s.name, lower(trim(s.email)), coalesce(s.mobile, '') into head, email, mobile from public.staff s
    where public.is_valid_email(s.email) and trim(coalesce(s.role, '')) = ''
      and (s.office_head_of = p_office or s.second_charge = p_office
        or (public.staff_office_key(s.role, s.group_name, s.block, s.udise) = p_office and (public.is_head_designation(s.group_name, s.designation) or trim(coalesce(s.designation, '')) = '')))
    order by s.office_head_of = p_office desc, s.second_charge = p_office desc, trim(coalesce(s.designation, '')) <> '' desc, s.added_at limit 1;
  end if;
  email := coalesce(email, ''); head := coalesce(head, ''); mobile := coalesce(mobile, '');
end;
$$;

-- For the window of Forward: { to, copy: each { people: [{ name, email }], none: [names without an email here] }, outside }.
create function public.letter_forward_to(p_doc_id uuid) returns jsonb
language plpgsql stable security definer set search_path to 'public' as $$
declare
  v_email text := lower(trim(coalesce(public.current_user_email(), '')));
  v_all boolean := coalesce(public.is_admin() or public.is_role_manager(), false);
  v_heads text[] := public._user_head_offices(v_email);
  v_me public.staff%rowtype; v_office text; v_block text := ''; v_top text := ''; v_above text[] := '{}';
  v_doc public.documents%rowtype; v_answers jsonb; v_src jsonb; v_texts text[];
  v_seen text[] := array[v_email]; v_outside int := 0; v_out jsonb[] := '{}'; v_people jsonb; v_none jsonb;
  t text; v_line text; v_keys text[]; k text; c record; v_had boolean; v_ok boolean; v_done text[]; m text;
begin
  select * into v_me from public.staff where lower(trim(email)) = v_email order by added_at limit 1;
  if v_all or 'DIET' = any(v_heads) then v_office := 'DIET';
  elsif array_length(v_heads, 1) > 0 then
    v_office := coalesce(nullif(trim(v_me.second_charge), ''), v_heads[1]);
    v_block := coalesce(v_me.block, '');
    if v_office like 'SCHOOL:%' then
      if v_me.group_name <> 'GSSS' then v_office := null; end if;
      v_top := public.udise_key(v_me.udise); v_above := public.cluster_chain_above(v_top);
    end if;
  end if;
  if v_office is null then raise exception 'Only a BPO or BEEO office, the head of a GSSS, and the heads and Publishers of DIET can forward letters.'; end if;
  select * into v_doc from public.documents where id = p_doc_id;
  if v_doc.id is null or not public._may_handle(p_doc_id, v_office) then raise exception 'You cannot forward this document.'; end if;

  select answers into v_answers from public.letters_to_sign where document_id = p_doc_id order by recorded_at desc limit 1;
  select source_json into v_src from public.letter_sources where document_id = p_doc_id;
  v_texts := array[coalesce(v_doc.addressed_to, ''), coalesce(nullif(trim(v_answers->>'nlCopy'), ''), v_answers->'ai'->>'copyTo', v_src->>'copyTo', v_src->'p'->>'copyTo', '')];

  foreach t in array v_texts loop
    v_people := '[]'; v_none := '[]'; v_done := '{}';
    for v_line in select trim(regexp_replace(x, '^\s*\d+[.)]\s+', '')) from regexp_split_to_table(t, '[;\n]+') x loop
      if v_line = '' then continue; end if;
      v_keys := public._resolve_delivery_offices(jsonb_build_array(v_line), v_office);
      if coalesce(array_length(v_keys, 1), 0) = 0 then   -- a school by its name inside the line, when only one fits
        select case when count(*) = 1 then array_agg('SCHOOL:' || s.udise_code) else '{}' end into v_keys from public.schools s
        where length(s.school_name) > 5 and lower(v_line) like '%, ' || replace(replace(lower(trim(s.school_name)), '%', ''), '_', ' ') || ',%'
          and (v_line !~* 'Education Block\s' or v_line ~* ('Education Block\s+' || s.block || '\y'));
      end if;
      v_had := false;
      foreach k in array v_keys loop
        if k = 'DIET' then continue; end if;
        v_had := true;
        if k = v_office or k = any(v_done) then continue; end if;
        v_done := array_append(v_done, k);
        select * into c from public._office_mail(k);
        v_ok := v_block = '' or case when k not like 'SCHOOL:%' then c.block = v_block
          when v_top = '' then c.block = v_block
          else c.udise = any(v_above) or v_top = any(public.cluster_chain_above(c.udise)) end;
        if not coalesce(v_ok, false) then v_outside := v_outside + 1;
        elsif not public.is_valid_email(c.email) then v_none := v_none || to_jsonb(c.name);
        elsif not (lower(c.email) = any(v_seen)) then
          v_seen := array_append(v_seen, lower(c.email));
          v_people := v_people || jsonb_build_object('name', c.name, 'email', lower(c.email));
        end if;
      end loop;
      if v_had then continue; end if;

      -- No office of a block: an email that is written there, a head of DIET, or somebody in Staff by the full name.
      for c in
        select v.name, v.email from (
          select lower(w[1]) as name, lower(w[1]) as email, false as diet from regexp_matches(v_line, '([^\s@,;<>()]+@[^\s@,;<>()]+\.[^\s@,;<>()]+)', 'g') w
          union all
          (select v_line, lower(trim(s.email)), true from public.staff s
           where v_line !~ '@' and public.is_valid_email(s.email) and public.staff_office_key(s.role, s.group_name, s.block, s.udise) = 'DIET'
             and (case when v_line ~* '\yDPO\y|District Project Officer' then public.is_head_designation('DPO', s.designation)
                       when v_line ~* '^(the\s+)?principal\y' and v_line ~* '\yDIET\y|District Institute of Education' then public.is_head_designation('DIET', s.designation) else false end)
           order by s.office_head_of = 'DIET' desc, s.added_at limit 1)
        ) v where v_block = '' or v.diet
        union all
        select min(s.name), min(lower(trim(s.email))) from public.staff s
        where v_block = '' and v_line !~ '@' and v_line !~* '\yDPO\y|District Project Officer' and public.is_valid_email(s.email) and trim(s.name) like '% %'
          and public.name_key(s.name) in (select public.name_key(x) from unnest(string_to_array(v_line, ',')) x where public.name_key(x) <> '')
        having count(*) = 1
      loop
        v_had := true;
        if c.email = any(v_seen) then continue; end if;
        v_seen := array_append(v_seen, c.email);
        v_people := v_people || jsonb_build_object('name', c.name, 'email', c.email);
      end loop;
      if not v_had then v_none := v_none || to_jsonb(v_line); end if;
    end loop;
    v_out := array_append(v_out, jsonb_build_object('people', v_people, 'none', v_none));
  end loop;
  return jsonb_build_object('to', v_out[1], 'copy', v_out[2], 'outside', v_outside);
end;
$$;

-- The block offices of the list in Forward, with whom to write to; until now it was empty.
select pg_temp.patch('get_school_groups_data', array[$q$'offices', '[]'::jsonb$q$, $q$'offices', (
    select coalesce(jsonb_agg(jsonb_build_object('key', o.key, 'name', m.name, 'head', m.head, 'email', m.email, 'mobile', m.mobile) order by b.name, o.n), '[]'::jsonb)
    from public.blocks b cross join lateral (values (1, 'BPO:' || b.name), (2, 'BEEO:' || b.name)) o(n, key) cross join lateral public._office_mail(o.key) m
    where o.key <> v_office_key and v_office_key <> '' and (v_office_key = 'DIET' or lower(b.name) = lower(trim(coalesce(v_me.block, '')))))$q$]);

revoke all on function public._office_mail(text), public.letter_forward_to(uuid) from public, anon;
grant execute on function public.letter_forward_to(uuid) to authenticated, service_role;

do $x$ declare f record; begin for f in select oid::regprocedure s from pg_proc where pronamespace = pg_my_temp_schema() loop execute 'drop function '||f.s; end loop; end $x$;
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

do $x$ declare f record; begin for f in select oid::regprocedure s from pg_proc where pronamespace = pg_my_temp_schema() loop execute 'drop function '||f.s; end loop; end $x$;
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

do $x$ declare f record; begin for f in select oid::regprocedure s from pg_proc where pronamespace = pg_my_temp_schema() loop execute 'drop function '||f.s; end loop; end $x$;
-- eDak: emails. What has to be told is written in mail_outbox by the change itself; the Edge Function "mail" sends it from the
-- office address. The same text is offered on WhatsApp to whoever made the change (mail_offers). Nothing here can stop a save.

set local lock_timeout = '10s';

create table public.mail_outbox (
  id bigint generated always as identity primary key,
  created_at timestamptz not null default now(),
  actor text not null default '',
  to_email text not null,
  event text not null default '',
  subject text not null,
  body text not null,
  attach_document uuid,
  status text not null default 'waiting',   -- waiting, sending, sent, failed, expired
  tries integer not null default 0,
  next_at timestamptz not null default now(),
  sent_at timestamptz,
  error text,
  offered boolean not null default false
);
create index mail_outbox_waiting on public.mail_outbox (next_at) where status in ('waiting', 'sending');
create index mail_outbox_actor on public.mail_outbox (actor) where not offered;
create table public.mail_state (id integer primary key default 1 check (id = 1), last_at timestamptz, note text not null default '');
insert into public.mail_state (id, note) values (1, 'No email has been sent yet.');
alter table public.mail_outbox enable row level security;
alter table public.mail_state enable row level security;
revoke all on public.mail_outbox, public.mail_state from public, anon, authenticated, service_role;

-- Calls the Edge Function, once in a transaction. The call goes out when the change is saved.
create function public._mail_go() returns void language plpgsql security definer set search_path to 'public' as $$
begin
  if coalesce(current_setting('edak.mail_go', true), '') = txid_current()::text then return; end if;
  perform set_config('edak.mail_go', txid_current()::text, true);
  -- Test copy: emails are written down in mail_outbox and never sent.
  null;
exception when others then raise warning 'Emails wait: %', sqlerrm;
end;
$$;

-- One email to one person. Nobody is told what they did themselves.
create function public._mail(p_to text, p_event text, p_subject text, p_body text, p_attach uuid default null) returns boolean language plpgsql security definer set search_path to 'public' as $$
declare v_to text := lower(trim(coalesce(p_to, ''))); v_me text := lower(trim(coalesce(public.current_user_email(), '')));
begin
  if not public.is_valid_email(v_to) or v_to = v_me then return false; end if;
  insert into public.mail_outbox (actor, to_email, event, subject, body, attach_document) values (v_me, v_to, p_event, left(regexp_replace(p_subject, '\s+', ' ', 'g'), 200), p_body, p_attach);
  perform public._mail_go();
  return true;
end;
$$;

create function public._mail_clerks(p_what text) returns setof text language sql stable security definer set search_path to 'public' as $$
  select distinct lower(trim(i.email)) from public.interventions_resolved i where i.name ~* p_what and public.is_valid_email(i.email);
$$;

create function public._mail_letter_lines(p public.letter_actions) returns text language sql stable security definer set search_path to 'public' as $$
  select 'Letter: ' || coalesce(d.title, '') || E'\n'
    || coalesce((select 'Diary No.: ' || coalesce(nullif(y.diary_no, ''), '(not given)') || E'\n' from public.diary_register y where y.document_id = d.id and y.office = d.office order by y.entered_at desc limit 1), '')
    || case when coalesce(d.reference_number, '') <> '' then 'Reference: ' || d.reference_number || E'\n' else '' end
    || case when p.due_date is not null then 'Due by: ' || public._fmt_ist_date(p.due_date) || E'\n' else '' end
  from public.documents d where d.id = p.document_id;
$$;

/* ---------------- what is told, and to whom ---------------- */

-- After the whole change is saved, so that the diary number is there too.
create function public._mail_on_letter() returns trigger language plpgsql security definer set search_path to 'public' as $$
declare
  v_title text; v_lines text; v_step jsonb; v_note text; v_more text; v_who text; v_up text; v_new boolean := tg_op = 'INSERT'; d public.documents;
begin
  if not v_new and jsonb_array_length(coalesce(new.history, '[]')) <= jsonb_array_length(coalesce(old.history, '[]')) then return null; end if;
  select * into d from public.documents where id = new.document_id;
  if d.id is null then return null; end if;
  v_title := coalesce(nullif(d.title, ''), 'letter'); v_lines := public._mail_letter_lines(new);
  v_step := coalesce(new.history -> -1, '{}'); v_note := coalesce(v_step->>'note', '');
  v_who := coalesce(nullif(v_step->>'by', ''), 'The office');
  v_more := case when coalesce(v_step->>'orders', '') <> '' then E'\nVerbal orders: ' || (v_step->>'orders') else '' end
    || case when coalesce(v_step->>'delay', '') <> '' then E'\nReason for the delay: ' || (v_step->>'delay') else '' end;

  if v_new and new.status = 'Assigned' and new.assignee_type = 'NewLetter' then
    perform public._mail(new.assignee_email, 'review', 'Letter for your review: ' || v_title, v_who || E' has written a new letter and sent it to you for review.\n\nSubject: ' || v_title
      || E'\nTo: ' || coalesce(d.addressed_to, '') || case when v_note <> '' then E'\nNote: ' || v_note else '' end || E'\n\nSign in and open it in "Documents and letters".');

  elsif (v_new and new.status = 'Assigned') or (not v_new and new.assignee_email is distinct from old.assignee_email) then
    perform public._mail(new.assignee_email, 'assigned', case when coalesce(new.priority, 'Ordinary') <> 'Ordinary' then upper(new.priority) || ' - ' else '' end || 'Action needed'
      || case when new.due_date is not null then ' by ' || public._fmt_ist_date(new.due_date) else '' end || ': ' || v_title,
      E'A letter has been assigned to you for action.\n\n' || v_lines || case when v_note <> '' then E'\nNote from ' || v_who || ': ' || v_note || E'\n' else '' end
      || E'\nSign in, press "To do" and then "Reply" to report the action taken.',
      case when v_new and d.uploaded_at > now() - interval '10 minutes' then d.id end);   -- sent on straight from the upload: with the file
    if not v_new and old.status <> 'Not my subject' then
      perform public._mail(old.assignee_email, 'taken', 'No longer with you: ' || v_title, 'This letter has been given to ' || coalesce(nullif(new.assignee_name, ''), new.assignee_email)
        || E' for action. You need not act on it.\n\n' || v_lines);
    end if;

  elsif v_new then return null;

  elsif new.status is distinct from old.status then
    if new.status = 'Action taken' then
      perform public._mail(new.assigned_by, 'action', 'Action taken: ' || v_title, v_who || E' has reported action on a letter you assigned.\n\n' || v_lines || E'\nAction taken: ' || v_note || v_more
        || E'\n\nSign in and press "To review" to Close it, or Return it with a comment.');
    elsif new.status = 'Returned' then
      perform public._mail(case when new.assignee_type = 'NewLetter' then new.assigned_by else new.assignee_email end, 'returned', 'Returned for more action: ' || v_title,
        v_who || E' has returned this letter.\n\n' || v_lines || E'\nWhat is needed: ' || v_note || v_more || E'\n\nSign in and press "To do" to report again.');
    elsif new.status = 'Closed' and new.reviewed_at is distinct from old.reviewed_at then
      perform public._mail(case when new.assignee_type = 'NewLetter' then new.assigned_by else new.assignee_email end, 'closed', 'Closed: ' || v_title,
        'The action on this letter has been accepted and closed by ' || v_who || E'.\n\n' || v_lines || case when v_note <> '' then E'\nComment: ' || v_note else '' end || v_more);
    elsif new.status = 'Not my subject' then
      perform public._mail(new.assigned_by, 'not mine', 'Not my subject: ' || v_title, v_who || E' says this letter is not their subject and has sent it back to you.\n\n' || v_lines
        || E'\nThey wrote: ' || v_note || E'\n\nSign in, press "To review" and give it to the right person.');
    elsif new.status = 'Unassigned' then
      perform public._mail(new.assignee_email, 'taken', 'No longer with you: ' || v_title, v_who || E' has replied to this letter. It is no longer assigned to you, and you need not act on it.\n\n' || v_lines);
    end if;

  elsif v_step->>'what' = 'Receipt check: Enclosure missing' then
    -- Whoever uploaded the letter has to add it; when that is nobody who can, whoever assigned it.
    v_up := lower(trim(coalesce(d.uploaded_by_email, '')));
    if v_up = lower(trim(new.assignee_email)) or not exists (select 1 from public.staff s where lower(trim(s.email)) = v_up) then v_up := lower(trim(new.assigned_by)); end if;
    v_more := v_who || ' checked this letter on receipt: an enclosure is missing.' || case when v_note <> '' then E'\n' || v_note else '' end || E'\n\n' || v_lines;
    perform public._mail(v_up, 'enclosure', 'Please add the missing enclosure: ' || v_title, v_more || E'\nPlease sign in, press "To do" and then "Add enclosure".');
    if lower(trim(new.assigned_by)) <> v_up then
      perform public._mail(new.assigned_by, 'enclosure', 'Enclosure missing: ' || v_title, v_more || E'\n' || public._staff_name(v_up) || ' has been asked to upload it.');
    end if;
  elsif v_step->>'what' like 'Receipt check: %' then
    perform public._mail(new.assigned_by, 'receipt', substr(v_step->>'what', 16) || ': ' || v_title, v_who || ' checked this letter on receipt: ' || lower(substr(v_step->>'what', 16)) || '.'
      || case when v_note <> '' then E'\n' || v_note else '' end || E'\n\n' || v_lines || E'\nPlease ask the sender for a correct copy (Office Manual 11.2.2).');
  elsif v_step->>'what' = 'Missing enclosure added' then
    perform public._mail(new.assignee_email, 'enclosure', 'Enclosure added: ' || v_title, E'The missing enclosure of this letter has been uploaded.\n\n' || v_lines
      || E'\nSign in and press "To do" to open it: it is under "Enclosures" on the letter.');
  end if;
  return null;
exception when others then raise warning 'No email about letter %: %', new.id, sqlerrm; return null;
end;
$$;
create constraint trigger mail_on_letter after insert or update on public.letter_actions deferrable initially deferred for each row execute function public._mail_on_letter();

-- An enclosure came: nobody misses it any more.
create function public._enclosure_came() returns trigger language plpgsql security definer set search_path to 'public' as $$
begin
  update public.letter_actions a set
    receipt_issue = nullif(trim(both '; ' from regexp_replace(regexp_replace(a.receipt_issue, 'Enclosure missing.*?(?=; (Not signed|Not legible|Not my subject|Enclosure missing)|$)', '', 'g'), '(; )+', '; ', 'g')), ''),
    history = public._append_letter_step(a.history, 'Missing enclosure added', public._staff_name(new.uploaded_by_email), coalesce(new.title, ''))
  where a.document_id = new.enclosure_of and a.receipt_issue like '%Enclosure missing%' and a.status in ('Assigned', 'Returned') and lower(trim(a.assignee_email)) <> lower(trim(coalesce(new.uploaded_by_email, '')));
  return null;
exception when others then raise warning 'The missing enclosure still shows: %', sqlerrm; return null;
end;
$$;
create trigger enclosure_came after insert on public.documents for each row when (new.enclosure_of is not null) execute function public._enclosure_came();

-- A letter in DIET's registers without its number: its clerk is asked for it.
create function public._mail_on_diary() returns trigger language plpgsql security definer set search_path to 'public' as $$
declare r public.diary_register; v_to text;
begin
  select * into r from public.diary_register where id = new.id;
  if r.id is null or r.office <> 'DIET' or coalesce(r.diary_no, '') <> '' then return null; end if;
  for v_to in select public._mail_clerks('^\s*diary') loop
    perform public._mail(v_to, 'diary', 'Diary number needed: ' || coalesce(r.subject, ''), public._staff_name(coalesce(r.entered_by, '')) || E' has entered a letter that needs a diary number.\n\nSubject: ' || coalesce(r.subject, '')
      || case when coalesce(r.letter_no, '') <> '' then E'\nLetter No.: ' || r.letter_no else '' end || case when r.letter_dated is not null then E'\nDated: ' || public._fmt_ist_date(r.letter_dated) else '' end
      || case when coalesce(r.from_office, '') <> '' then E'\nFrom: ' || r.from_office else '' end || case when coalesce(r.marked_to, '') <> '' then E'\nGiven to: ' || r.marked_to else '' end
      || E'\n\nEnter it in the office diary, then sign in, press "To do" and then "Add diary no." to type the number.');
  end loop;
  return null;
exception when others then raise warning 'No email to the Diary Clerk: %', sqlerrm; return null;
end;
$$;
create constraint trigger mail_on_diary after insert on public.diary_register deferrable initially deferred for each row execute function public._mail_on_diary();

create function public._mail_on_despatch() returns trigger language plpgsql security definer set search_path to 'public' as $$
declare r public.despatch_register; v_to text;
begin
  select * into r from public.despatch_register where id = new.id;
  if r.id is null or r.office <> 'DIET' or coalesce(r.despatch_no, '') <> '' or r.issued_at is not null then return null; end if;
  for v_to in select public._mail_clerks('^\s*(despatch|dispatch)') loop
    perform public._mail(v_to, 'despatch', 'Dispatch number needed: ' || coalesce(r.subject, ''), E'This letter needs a dispatch number.\n\nSubject: ' || coalesce(r.subject, '') || E'\nTo: ' || coalesce(r.addressed_to, '')
      || case when r.issue_by is not null then E'\nIssue by: ' || public._fmt_ist_date(r.issue_by) else '' end || case when coalesce(r.approved_by, '') <> '' then E'\nApproved by: ' || r.approved_by else '' end
      || E'\n\nEnter it in the office despatch register, then sign in, press "To do" and then "Record issue" to type the number.');
  end loop;
  return null;
exception when others then raise warning 'No email to the Dispatch Clerk: %', sqlerrm; return null;
end;
$$;
create constraint trigger mail_on_despatch after insert on public.despatch_register deferrable initially deferred for each row execute function public._mail_on_despatch();

create function public._mail_on_category() returns trigger language plpgsql security definer set search_path to 'public' as $$
declare v_to text;
begin
  for v_to in select lower(trim(s.email)) from public.staff s where s.role = 'Administrator' loop
    perform public._mail(v_to, 'category', 'New category requested: ' || coalesce(new.category_asked_for, ''), public._staff_name(coalesce(new.requested_by, '')) || E' uploaded a document and asked for a new category.\n\nCategory asked for: '
      || coalesce(new.category_asked_for, '') || E'\nDocument: ' || coalesce(new.document_title, '') || E'\n\nTo approve or decline, sign in and open Categories.');
  end loop;
  return null;
exception when others then raise warning 'No email about the category: %', sqlerrm; return null;
end;
$$;
create trigger mail_on_category after insert on public.category_requests for each row execute function public._mail_on_category();

-- "Email this document to the coordinator", ticked by an Uploader, who cannot send it for action.
create function public.mail_document(p_doc_id uuid) returns jsonb language plpgsql security definer set search_path to 'public' as $$
declare v_me text := lower(trim(coalesce(public.current_user_email(), ''))); d public.documents; v_name text;
begin
  select * into d from public.documents where id = p_doc_id;
  if auth.uid() is null or d.id is null or not coalesce(public.is_registered_staff(), false) or lower(trim(coalesce(d.uploaded_by_email, ''))) <> v_me then raise exception 'Document not found.'; end if;
  v_name := coalesce(nullif(d.coordinator, ''), 'the coordinator');
  if exists (select 1 from public.mail_outbox where event = 'document' and attach_document = d.id and created_at > now() - interval '1 hour') then return jsonb_build_object('message', ''); end if;
  if not public._mail(d.coordinator_email, 'document', d.title, 'Dear ' || v_name || E',\n\nA document concerning you has been uploaded to eDak by ' || public._staff_name(v_me) || E'.\n\nSubject: ' || coalesce(d.title, '')
    || E'\nCategory: ' || coalesce(d.category, '') || case when coalesce(d.reference_number, '') <> '' then E'\nReference number: ' || d.reference_number else '' end
    || case when d.issue_date is not null then E'\nIssue date: ' || public._fmt_ist_date(d.issue_date) else '' end || case when coalesce(d.sender, '') <> '' then E'\nSender: ' || d.sender else '' end, d.id) then
    return jsonb_build_object('message', ' No email was sent: ' || v_name || case when lower(trim(coalesce(d.coordinator_email, ''))) = v_me then ' is you.' else ' has no email address.' end);
  end if;
  return jsonb_build_object('message', ' It is being emailed to ' || v_name || '.');
end;
$$;

-- "Email the Diary Clerk", ticked while a document is edited: it is entered in the register without a number, which asks for it.
create function public.diary_ask(p_doc_id uuid) returns jsonb language plpgsql security definer set search_path to 'public' as $$
declare v_me text := lower(trim(coalesce(public.current_user_email(), ''))); d public.documents;
begin
  select * into d from public.documents where id = p_doc_id;
  if auth.uid() is null or d.id is null or coalesce(nullif(d.office, ''), 'DIET') <> 'DIET' or d.is_unsigned or not coalesce(public.is_registered_staff(), false)
    or not coalesce(public.is_admin() or public.is_role_manager() or public.user_staff_role(v_me) = 'Publisher' or public.is_office_head_of(v_me, 'DIET') or lower(trim(d.uploaded_by_email)) = v_me, false) then
    raise exception 'Document not found.';
  end if;
  if exists (select 1 from public.diary_register where document_id = d.id and office = 'DIET') then return jsonb_build_object('message', ' It is in the diary register already.'); end if;
  insert into public.diary_register (office, year, received_on, mode, document_id, serial_no, letter_no, letter_dated, from_office, subject, marked_to, entered_by)
  values ('DIET', extract(year from now() at time zone 'Asia/Kolkata')::int, now(), 'Website', d.id, d.serial_no, d.reference_number, d.issue_date, d.sender, d.title, d.coordinator, v_me);
  return jsonb_build_object('message', ' It is in the diary register, and the Diary Clerk is asked for its number.');
end;
$$;

-- The same messages for WhatsApp: what the signed-in person's last change told others, one for each person.
create function public.mail_offers() returns jsonb language plpgsql security definer set search_path to 'public' as $$
declare v_me text := lower(trim(coalesce(public.current_user_email(), ''))); v jsonb;
begin
  if auth.uid() is null or v_me = '' then return '[]'; end if;
  with mine as (
    update public.mail_outbox set offered = true where actor = v_me and not offered and event <> 'test' returning *
  ), texts as (
    select to_email, string_agg('*' || subject || E'*\n\n' || body, E'\n\n---\n\n' order by id) as t from mine where created_at > now() - interval '3 minutes' group by to_email
  )
  select coalesce(jsonb_agg(jsonb_build_object('email', to_email, 'name', coalesce(nullif(s.name, ''), to_email),
    'number', case when public.mobile_key(s.mobile) <> '' then '91' || public.mobile_key(s.mobile) else '' end,
    'text', left(E'[DIET Chamba]\n' || t || E'\n\nSign in: https://atulchamba.github.io/eDak/staff.html', 1500)) order by to_email), '[]') into v
  from texts left join lateral (select x.name, x.mobile from public.staff x where lower(trim(x.email)) = to_email limit 1) s on true;
  return v;
end;
$$;

/* ---------------- every morning: letters past their date ---------------- */

create function public._mail_morning() returns integer language plpgsql security definer set search_path to 'public' as $$
declare r record; n integer := 0;
begin
  update public.mail_outbox set status = 'expired' where status in ('waiting', 'sending') and created_at < now() - interval '2 days';
  delete from public.mail_outbox where created_at < now() - interval '60 days';
  for r in select lower(trim(a.assignee_email)) as mail, array_agg(a.id) as ids, count(*) as c,
      string_agg('- ' || coalesce(nullif(d.title, ''), 'Letter') || ' (from ' || public._staff_name(a.assigned_by) || '), due ' || public._fmt_ist_date(a.due_date), E'\n' order by a.due_date) as list
    from public.letter_actions a join public.documents d on d.id = a.document_id
    where a.status in ('Assigned', 'Returned') and (a.due_date at time zone 'Asia/Kolkata')::date < (now() at time zone 'Asia/Kolkata')::date
      and coalesce(a.last_reminder, '-infinity') < now() - interval '60 hours'
      and exists (select 1 from public.staff s where lower(trim(s.email)) = lower(trim(a.assignee_email)))
    group by 1 loop
    if public._mail(r.mail, 'reminder', r.c || case when r.c = 1 then ' letter is' else ' letters are' end || ' past the due date',
      E'Please report the action taken on:\n' || r.list || E'\n\nSign in and press "To do".') then
      update public.letter_actions set last_reminder = now() where id = any(r.ids);
      n := n + 1;
    end if;
  end loop;
  return n;
end;
$$;

/* ---------------- for the Edge Function "mail" ---------------- */

create function public._mail_token(p_token text) returns void language plpgsql stable security definer set search_path to 'public' as $$
begin
  if not exists (select 1 from public.backup_state where token = p_token) then raise exception 'Not allowed.'; end if;
end;
$$;
-- The next emails to send. Gmail allows 500 in a day, so 450 in any 24 hours; the others wait.
create function public.mail_take(p_token text) returns jsonb language plpgsql security definer set search_path to 'public' as $$
declare v_left integer; v jsonb;
begin
  perform public._mail_token(p_token);
  perform pg_advisory_xact_lock(hashtext('mail'));
  select 450 - count(*) into v_left from public.mail_outbox where (status = 'sent' and sent_at > now() - interval '24 hours') or (status = 'sending' and next_at > now());
  with t as (
    select id from public.mail_outbox where status in ('waiting', 'sending') and next_at <= now() and created_at > now() - interval '2 days' order by id limit greatest(least(v_left, 20), 0)
  ), u as (
    update public.mail_outbox m set status = 'sending', tries = tries + 1, next_at = now() + interval '10 minutes' from t where m.id = t.id returning m.*
  )
  select coalesce(jsonb_agg(jsonb_build_object('id', u.id, 'to', u.to_email, 'subject', u.subject, 'body', u.body,
    'file', case when d.r2_key is not null and coalesce(d.size_bytes, 0) <= 10485760 then jsonb_build_object('key', d.r2_key, 'name', d.file_name, 'type', d.mime_type) end) order by u.id), '[]') into v
  from u left join public.documents d on d.id = u.attach_document;
  return v;
end;
$$;
create function public.mail_done(p_token text, p_id bigint, p_error text default null) returns void language plpgsql security definer set search_path to 'public' as $$
begin
  perform public._mail_token(p_token);
  if p_id is not null then
    update public.mail_outbox set status = case when p_error is null then 'sent' when tries >= 5 then 'failed' else 'waiting' end, sent_at = case when p_error is null then now() end,
      error = left(p_error, 300), next_at = now() + tries * interval '15 minutes' where id = p_id;
  end if;
  update public.mail_state set last_at = case when p_error is null then now() else last_at end, note = coalesce(left(p_error, 300), '') where id = 1;
end;
$$;

/* ---------------- Owner tools ---------------- */

create function public.mail_status() returns jsonb language plpgsql stable security definer set search_path to 'public' as $$
begin
  perform public._require_admin();
  return (select jsonb_build_object('at', s.last_at, 'note', s.note,
    'sent', (select count(*) from public.mail_outbox where status = 'sent' and sent_at > now() - interval '24 hours'),
    'waiting', (select count(*) from public.mail_outbox where status in ('waiting', 'sending')),
    'failed', (select coalesce(jsonb_agg(f.to_email || ': ' || f.subject || coalesce(' (' || f.error || ')', '')), '[]') from (select * from public.mail_outbox where status in ('failed', 'expired') and created_at > now() - interval '7 days' order by id desc limit 20) f))
    from public.mail_state s where s.id = 1);
end;
$$;
create function public.mail_test() returns jsonb language plpgsql security definer set search_path to 'public' as $$
declare v_me text := public._require_admin();
begin
  insert into public.mail_outbox (actor, to_email, event, subject, body, offered) values (v_me, v_me, 'test', 'Test email from eDak', 'If you can read this, the emails of eDak work.', true);
  perform public._mail_go();
  return jsonb_build_object('to', v_me);
end;
$$;

/* ---------------- the message after an upload, the timers and who may call what ---------------- */

do $$
declare v_def text; v_new text; f record;
begin
  v_def := pg_get_functiondef('public.doc_save'::regproc);
  v_new := replace(v_def, ' (Coordinator saved; automatic action assignment emails activate in Step 10.)', '');
  if v_new = v_def then raise exception 'Stopped, nothing was changed: doc_save is not as expected'; end if;
  execute v_new;
  for f in select p.oid::regprocedure as sig, p.proname from pg_proc p where p.pronamespace = 'public'::regnamespace
    and (p.proname like '\_mail%' or p.proname in ('_enclosure_came', 'diary_ask', 'mail_document', 'mail_offers', 'mail_take', 'mail_done', 'mail_status', 'mail_test')) loop
    execute format('revoke all on function %s from public, anon, authenticated', f.sig);
    if f.proname in ('mail_take', 'mail_done') then execute format('grant execute on function %s to service_role', f.sig);
    elsif f.proname !~ '^_' then execute format('grant execute on function %s to authenticated', f.sig); end if;
  end loop;
end;
$$;
