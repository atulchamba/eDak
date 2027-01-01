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
  perform net.http_post(url := 'https://fwkukunbbymydgmdwebe.supabase.co/functions/v1/mail', body := '{}'::jsonb,
    headers := jsonb_build_object('Content-Type', 'application/json', 'x-mail-token', (select token from public.backup_state where id = 1)), timeout_milliseconds := 60000);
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
do $$
begin
  -- 8:00 in the morning in India; and every 10 minutes, only when something still waits.
  perform cron.schedule('edak-mail-morning', '30 2 * * *', 'select public._mail_morning()');
  perform cron.schedule('edak-mail-again', '*/10 * * * *', $job$select public._mail_go() where exists (select 1 from public.mail_outbox where status in ('waiting', 'sending') and next_at <= now() and created_at > now() - interval '2 days')$job$);
exception when others then raise warning 'No timers for the emails: %', sqlerrm;
end;
$$;
