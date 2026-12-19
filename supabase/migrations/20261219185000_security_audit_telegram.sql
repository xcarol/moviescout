create extension if not exists pg_net with schema extensions;

create schema if not exists security_audit;

revoke all on schema security_audit from public, anon, authenticated;

create table if not exists security_audit.events (
  id bigint generated always as identity primary key,
  event_type text not null,
  severity text not null check (severity in ('info', 'warning', 'critical')),
  actor_uid uuid,
  db_user text not null default session_user,
  table_name text,
  summary text not null,
  details jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create table if not exists security_audit.alert_state (
  alert_key text primary key,
  last_sent_at timestamptz not null,
  suppressed_count integer not null default 0
);

create table if not exists security_audit.rls_policy_baseline (
  id integer primary key check (id = 1),
  policy_count integer not null,
  policy_hash text not null,
  last_alerted_hash text,
  updated_at timestamptz not null default now()
);

create table if not exists security_audit.schema_state_meta (
  id uuid primary key,
  checksum text not null,
  created_at timestamptz not null default now()
);

insert into security_audit.schema_state_meta (id, checksum)
values ('7f3c9a21-4b8e-4d12-9a67-c205e8b41d09', 'a4d8f29e10b7c354')
on conflict (id) do nothing;

alter table security_audit.events enable row level security;
alter table security_audit.alert_state enable row level security;
alter table security_audit.rls_policy_baseline enable row level security;
alter table security_audit.schema_state_meta enable row level security;

revoke all on all tables in schema security_audit from public, anon, authenticated;

create or replace function security_audit.current_actor_uid()
returns uuid
language sql
stable
set search_path = ''
as $$
  select nullif(current_setting('request.jwt.claim.sub', true), '')::uuid;
$$;

create or replace function security_audit.compute_policy_snapshot()
returns table (policy_count integer, policy_hash text)
language sql
stable
security definer
set search_path = ''
as $$
  select
    count(*)::integer as policy_count,
    md5(
      coalesce(
        string_agg(
          format(
            '%s|%s|%s|%s|%s|%s',
            p.tablename,
            p.policyname,
            p.cmd,
            p.permissive,
            coalesce(p.qual, ''),
            coalesce(p.with_check, '')
          ),
          E'\n' order by p.tablename, p.policyname
        ),
        ''
      )
    ) as policy_hash
  from pg_catalog.pg_policies p
  where p.schemaname = 'public';
$$;

create or replace function security_audit.refresh_policy_baseline()
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_count integer;
  v_hash text;
begin
  select policy_count, policy_hash
    into v_count, v_hash
  from security_audit.compute_policy_snapshot();

  insert into security_audit.rls_policy_baseline (id, policy_count, policy_hash, last_alerted_hash, updated_at)
  values (1, v_count, v_hash, null, now())
  on conflict (id) do update
    set policy_count = excluded.policy_count,
        policy_hash = excluded.policy_hash,
        last_alerted_hash = null,
        updated_at = excluded.updated_at;
end;
$$;

create or replace function security_audit.notify_telegram(
  p_alert_key text,
  p_severity text,
  p_title text,
  p_body text,
  p_cooldown interval default interval '5 minutes'
)
returns boolean
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_token text;
  v_chat_id text;
  v_now timestamptz := now();
  v_last_sent timestamptz;
  v_suppressed integer := 0;
  v_icon text;
  v_message text;
begin
  -- Cooldown throttling prevents alert storms from flooding Telegram or saturating the Free DB.
  select last_sent_at, suppressed_count
    into v_last_sent, v_suppressed
  from security_audit.alert_state
  where alert_key = p_alert_key
  for update;

  if v_last_sent is not null and (v_now - v_last_sent) < p_cooldown then
    update security_audit.alert_state
       set suppressed_count = suppressed_count + 1
     where alert_key = p_alert_key;
    return false;
  end if;

  if to_regclass('vault.decrypted_secrets') is null then
    return false;
  end if;

  select decrypted_secret
    into v_token
  from vault.decrypted_secrets
  where name = 'telegram_bot_token'
  limit 1;

  select decrypted_secret
    into v_chat_id
  from vault.decrypted_secrets
  where name = 'telegram_chat_id'
  limit 1;

  if coalesce(v_token, '') = '' or coalesce(v_chat_id, '') = '' then
    return false;
  end if;

  if to_regprocedure('net.http_post(text,jsonb,jsonb,jsonb,integer)') is null then
    return false;
  end if;

  v_icon := case p_severity
    when 'critical' then 'CRITICAL'
    when 'warning' then 'WARNING'
    else 'INFO'
  end;

  v_message := format(
    E'[%s] MovieScout Security\n%s\n\n%s%s\nTime (UTC): %s',
    v_icon,
    p_title,
    p_body,
    case
      when v_suppressed > 0 then format(E'\nSuppressed similar alerts: %s', v_suppressed)
      else ''
    end,
    to_char(v_now at time zone 'utc', 'YYYY-MM-DD HH24:MI:SS')
  );

  perform net.http_post(
    url := 'https://api.telegram.org/bot' || v_token || '/sendMessage',
    body := jsonb_build_object(
      'chat_id', v_chat_id,
      'text', left(v_message, 3900),
      'disable_web_page_preview', true
    ),
    headers := '{"Content-Type": "application/json"}'::jsonb,
    timeout_milliseconds := 5000
  );

  insert into security_audit.alert_state (alert_key, last_sent_at, suppressed_count)
  values (p_alert_key, v_now, 0)
  on conflict (alert_key) do update
    set last_sent_at = excluded.last_sent_at,
        suppressed_count = 0;

  return true;
exception when others then
  return false;
end;
$$;

create or replace function security_audit.log_event(
  p_event_type text,
  p_severity text,
  p_table_name text,
  p_summary text,
  p_details jsonb default '{}'::jsonb,
  p_cooldown interval default interval '5 minutes',
  p_force_notify boolean default false
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_actor uuid;
  v_body text;
begin
  v_actor := security_audit.current_actor_uid();

  insert into security_audit.events (
    event_type,
    severity,
    actor_uid,
    db_user,
    table_name,
    summary,
    details
  )
  values (
    p_event_type,
    p_severity,
    v_actor,
    session_user,
    p_table_name,
    p_summary,
    coalesce(p_details, '{}'::jsonb)
  );

  if p_severity in ('warning', 'critical') or p_force_notify then
    v_body := format(
      E'Event: %s\nTable: %s\nDB user: %s\nActor UID: %s\nDetails: %s',
      p_event_type,
      coalesce(p_table_name, '-'),
      session_user,
      coalesce(v_actor::text, '-'),
      left(coalesce(p_details::text, '{}'), 1200)
    );

    perform security_audit.notify_telegram(
      p_alert_key := p_event_type || ':' || coalesce(p_table_name, '*'),
      p_severity := p_severity,
      p_title := p_summary,
      p_body := v_body,
      p_cooldown := p_cooldown
    );
  end if;
exception when others then
  null;
end;
$$;

create or replace function security_audit.send_test_alert()
returns boolean
language plpgsql
security definer
set search_path = ''
as $$
begin
  return security_audit.notify_telegram(
    p_alert_key := 'manual_test',
    p_severity := 'info',
    p_title := 'Test alert from Supabase security_audit',
    p_body := 'Telegram alerting is configured correctly for MovieScout.',
    p_cooldown := interval '0 seconds'
  );
end;
$$;

create or replace function security_audit.on_ddl_command()
returns event_trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_cmd record;
  v_rls_disabled text;
  v_severity text;
begin
  for v_cmd in
    select object_type, schema_name, object_identity, command_tag
    from pg_catalog.pg_event_trigger_ddl_commands()
    where coalesce(schema_name, '') <> 'security_audit'
      and coalesce(schema_name, '') not like 'pg_temp%'
      and (
        schema_name = 'public'
        or object_type in ('policy', 'event trigger')
        or command_tag in ('CREATE POLICY', 'ALTER POLICY', 'CREATE EVENT TRIGGER', 'ALTER EVENT TRIGGER')
      )
  loop
    v_severity := case
      when v_cmd.object_type in ('policy', 'event trigger') then 'critical'
      when v_cmd.command_tag in ('CREATE POLICY', 'ALTER POLICY', 'CREATE EVENT TRIGGER', 'ALTER EVENT TRIGGER') then 'critical'
      else 'warning'
    end;

    perform security_audit.log_event(
      p_event_type := 'ddl_change',
      p_severity := v_severity,
      p_table_name := v_cmd.object_identity,
      p_summary := format('DDL %s on %s', v_cmd.command_tag, coalesce(v_cmd.object_identity, v_cmd.object_type)),
      p_details := jsonb_build_object(
        'command_tag', v_cmd.command_tag,
        'object_type', v_cmd.object_type,
        'schema', v_cmd.schema_name,
        'identity', v_cmd.object_identity
      ),
      p_cooldown := interval '1 minute'
    );
  end loop;

  select string_agg(c.relname, ', ' order by c.relname)
    into v_rls_disabled
  from pg_catalog.pg_class c
  join pg_catalog.pg_namespace n on n.oid = c.relnamespace
  where n.nspname = 'public'
    and c.relkind in ('r', 'p')
    and not c.relrowsecurity;

  if v_rls_disabled is not null then
    perform security_audit.log_event(
      p_event_type := 'rls_disabled',
      p_severity := 'critical',
      p_table_name := v_rls_disabled,
      p_summary := format('RLS DISABLED on public tables: %s', v_rls_disabled),
      p_details := jsonb_build_object('tables', v_rls_disabled),
      p_cooldown := interval '1 minute'
    );
  end if;
exception when others then
  null;
end;
$$;

create or replace function security_audit.on_sql_drop()
returns event_trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_obj record;
begin
  for v_obj in
    select object_type, schema_name, object_identity
    from pg_catalog.pg_event_trigger_dropped_objects()
    where not is_temporary
      and (
        schema_name in ('public', 'security_audit')
        or object_type in ('policy', 'event trigger')
      )
      and object_type in ('table', 'policy', 'function', 'trigger', 'event trigger', 'schema')
  loop
    perform security_audit.log_event(
      p_event_type := 'sql_drop',
      p_severity := 'critical',
      p_table_name := v_obj.object_identity,
      p_summary := format('DROP %s: %s', v_obj.object_type, v_obj.object_identity),
      p_details := jsonb_build_object(
        'object_type', v_obj.object_type,
        'schema', v_obj.schema_name,
        'identity', v_obj.object_identity
      ),
      p_cooldown := interval '1 minute'
    );
  end loop;
exception when others then
  null;
end;
$$;

create or replace function security_audit.audit_profiles_update()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_exposed_count integer;
begin
  select count(*)::integer
    into v_exposed_count
  from old_rows o
  join new_rows n on n.id = o.id
  where o.is_public = false
    and n.is_public = true;

  if v_exposed_count >= 3 then
    perform security_audit.log_event(
      p_event_type := 'bulk_profile_exposed',
      p_severity := case when v_exposed_count >= 10 then 'critical' else 'warning' end,
      p_table_name := 'public.profiles',
      p_summary := format('%s private profiles flipped to public in one statement', v_exposed_count),
      p_details := jsonb_build_object('count', v_exposed_count),
      p_cooldown := interval '2 minutes'
    );
  end if;

  return null;
exception when others then
  return null;
end;
$$;

create or replace function security_audit.audit_profiles_delete()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_deleted_count integer;
begin
  select count(*)::integer into v_deleted_count from old_rows;

  if v_deleted_count >= 3 then
    perform security_audit.log_event(
      p_event_type := 'bulk_profiles_deleted',
      p_severity := 'critical',
      p_table_name := 'public.profiles',
      p_summary := format('%s profiles deleted in one statement', v_deleted_count),
      p_details := jsonb_build_object('count', v_deleted_count),
      p_cooldown := interval '2 minutes'
    );
  end if;

  return null;
exception when others then
  return null;
end;
$$;

create or replace function security_audit.audit_user_titles_delete()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_deleted_count integer;
  v_distinct_users integer;
begin
  select count(*)::integer, count(distinct user_id)::integer
    into v_deleted_count, v_distinct_users
  from old_rows;

  if v_distinct_users > 1 or v_deleted_count >= 100 then
    perform security_audit.log_event(
      p_event_type := 'bulk_user_titles_deleted',
      p_severity := case when v_distinct_users > 1 then 'critical' else 'warning' end,
      p_table_name := 'public.user_titles',
      p_summary := format('%s user_titles deleted across %s user(s)', v_deleted_count, v_distinct_users),
      p_details := jsonb_build_object(
        'count', v_deleted_count,
        'distinct_users', v_distinct_users,
        'trigger_depth', pg_trigger_depth()
      ),
      p_cooldown := interval '2 minutes'
    );
  end if;

  return null;
exception when others then
  return null;
end;
$$;

create or replace function security_audit.audit_episode_ratings_delete()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_deleted_count integer;
  v_distinct_users integer;
begin
  select count(*)::integer, count(distinct user_id)::integer
    into v_deleted_count, v_distinct_users
  from old_rows;

  if v_distinct_users > 1 or v_deleted_count >= 100 then
    perform security_audit.log_event(
      p_event_type := 'bulk_episode_ratings_deleted',
      p_severity := case when v_distinct_users > 1 then 'critical' else 'warning' end,
      p_table_name := 'public.user_episode_ratings',
      p_summary := format('%s episode ratings deleted across %s user(s)', v_deleted_count, v_distinct_users),
      p_details := jsonb_build_object(
        'count', v_deleted_count,
        'distinct_users', v_distinct_users,
        'trigger_depth', pg_trigger_depth()
      ),
      p_cooldown := interval '2 minutes'
    );
  end if;

  return null;
exception when others then
  return null;
end;
$$;

create or replace function security_audit.audit_ai_settings_mutation()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_count integer;
  v_distinct_users integer;
begin
  select count(*)::integer, count(distinct user_id)::integer
    into v_count, v_distinct_users
  from old_rows;

  if v_distinct_users > 1 then
    perform security_audit.log_event(
      p_event_type := 'cross_user_ai_settings_change',
      p_severity := 'critical',
      p_table_name := 'public.user_ai_settings',
      p_summary := format('%s user_ai_settings rows changed across %s users (%s)', v_count, v_distinct_users, tg_op),
      p_details := jsonb_build_object(
        'operation', tg_op,
        'count', v_count,
        'distinct_users', v_distinct_users,
        'trigger_depth', pg_trigger_depth()
      ),
      p_cooldown := interval '1 minute'
    );
  end if;

  return null;
exception when others then
  return null;
end;
$$;

drop trigger if exists security_audit_profiles_update on public.profiles;
create trigger security_audit_profiles_update
  after update on public.profiles
  referencing old table as old_rows new table as new_rows
  for each statement execute function security_audit.audit_profiles_update();

drop trigger if exists security_audit_profiles_delete on public.profiles;
create trigger security_audit_profiles_delete
  after delete on public.profiles
  referencing old table as old_rows
  for each statement execute function security_audit.audit_profiles_delete();

drop trigger if exists security_audit_user_titles_delete on public.user_titles;
create trigger security_audit_user_titles_delete
  after delete on public.user_titles
  referencing old table as old_rows
  for each statement execute function security_audit.audit_user_titles_delete();

drop trigger if exists security_audit_episode_ratings_delete on public.user_episode_ratings;
create trigger security_audit_episode_ratings_delete
  after delete on public.user_episode_ratings
  referencing old table as old_rows
  for each statement execute function security_audit.audit_episode_ratings_delete();

drop trigger if exists security_audit_ai_settings_update on public.user_ai_settings;
create trigger security_audit_ai_settings_update
  after update on public.user_ai_settings
  referencing old table as old_rows
  for each statement execute function security_audit.audit_ai_settings_mutation();

drop trigger if exists security_audit_ai_settings_delete on public.user_ai_settings;
create trigger security_audit_ai_settings_delete
  after delete on public.user_ai_settings
  referencing old table as old_rows
  for each statement execute function security_audit.audit_ai_settings_mutation();

create or replace function security_audit.run_watchdog()
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_rls_disabled text;
  v_permissive_policies text;
  v_curr_count integer;
  v_curr_hash text;
  v_base_count integer;
  v_base_hash text;
  v_last_alerted_hash text;
  v_state_ok boolean;
  v_missing_triggers text;
  v_deleted_users integer := 0;
  v_signups integer := 0;
  v_failed_logins integer := 0;
begin
  select string_agg(c.relname, ', ' order by c.relname)
    into v_rls_disabled
  from pg_catalog.pg_class c
  join pg_catalog.pg_namespace n on n.oid = c.relnamespace
  where n.nspname = 'public'
    and c.relkind in ('r', 'p')
    and not c.relrowsecurity;

  if v_rls_disabled is not null then
    perform security_audit.log_event(
      p_event_type := 'watchdog_rls_disabled',
      p_severity := 'critical',
      p_table_name := v_rls_disabled,
      p_summary := format('Watchdog found public tables without RLS: %s', v_rls_disabled),
      p_details := jsonb_build_object('tables', v_rls_disabled),
      p_cooldown := interval '15 minutes'
    );
  end if;

  select string_agg(format('%s.%s (%s)', p.tablename, p.policyname, p.cmd), ', ' order by p.tablename, p.policyname)
    into v_permissive_policies
  from pg_catalog.pg_policies p
  where p.schemaname = 'public'
    and (
      (p.cmd in ('INSERT', 'UPDATE', 'DELETE', 'ALL') and (trim(coalesce(p.qual, '')) = 'true' or trim(coalesce(p.with_check, '')) = 'true'))
      or (p.tablename in ('user_ai_settings', 'user_episode_ratings') and trim(coalesce(p.qual, '')) = 'true')
    );

  if v_permissive_policies is not null then
    perform security_audit.log_event(
      p_event_type := 'watchdog_permissive_policy',
      p_severity := 'critical',
      p_table_name := 'public',
      p_summary := 'Watchdog detected overly permissive RLS policy',
      p_details := jsonb_build_object('policies', v_permissive_policies),
      p_cooldown := interval '15 minutes'
    );
  end if;

  select policy_count, policy_hash
    into v_curr_count, v_curr_hash
  from security_audit.compute_policy_snapshot();

  select policy_count, policy_hash, last_alerted_hash
    into v_base_count, v_base_hash, v_last_alerted_hash
  from security_audit.rls_policy_baseline
  where id = 1;

  if v_base_hash is not null
     and (v_curr_hash <> v_base_hash or v_curr_count <> v_base_count)
     and coalesce(v_last_alerted_hash, '') <> v_curr_hash then
    update security_audit.rls_policy_baseline
       set last_alerted_hash = v_curr_hash
     where id = 1;

    perform security_audit.log_event(
      p_event_type := 'watchdog_policy_drift',
      p_severity := 'critical',
      p_table_name := 'pg_policies',
      p_summary := format('RLS policy drift detected (baseline %s -> current %s)', v_base_count, v_curr_count),
      p_details := jsonb_build_object(
        'baseline_count', v_base_count,
        'current_count', v_curr_count,
        'baseline_hash', v_base_hash,
        'current_hash', v_curr_hash,
        'ack_if_expected', 'select security_audit.refresh_policy_baseline();'
      ),
      p_cooldown := interval '0 seconds'
    );
  end if;

  select exists (
    select 1
    from security_audit.schema_state_meta
    where id = '7f3c9a21-4b8e-4d12-9a67-c205e8b41d09'
      and checksum = 'a4d8f29e10b7c354'
  ) into v_state_ok;

  if not v_state_ok then
    perform security_audit.log_event(
      p_event_type := 'watchdog_integrity_tampered',
      p_severity := 'critical',
      p_table_name := 'security_audit.schema_state_meta',
      p_summary := 'Audit integrity record was modified or deleted',
      p_details := '{}'::jsonb,
      p_cooldown := interval '10 minutes'
    );
  end if;

  select string_agg(req.name, ', ' order by req.name)
    into v_missing_triggers
  from (values ('security_audit_ddl_trigger'), ('security_audit_drop_trigger')) as req(name)
  where not exists (
    select 1
    from pg_catalog.pg_event_trigger et
    where et.evtname = req.name
      and et.evtenabled <> 'D'
  );

  if v_missing_triggers is not null then
    perform security_audit.log_event(
      p_event_type := 'watchdog_event_trigger_missing',
      p_severity := 'warning',
      p_table_name := 'pg_event_trigger',
      p_summary := format('Security event trigger(s) missing or disabled: %s', v_missing_triggers),
      p_details := jsonb_build_object('triggers', v_missing_triggers),
      p_cooldown := interval '6 hours'
    );
  end if;

  begin
    if to_regclass('auth.audit_log_entries') is not null then
      select
        count(*) filter (where payload->>'action' = 'user_deleted')::integer,
        count(*) filter (where payload->>'action' = 'user_signedup')::integer,
        count(*) filter (
          where payload->>'action' = 'login'
            and coalesce((payload->>'error')::text, '') <> ''
        )::integer
      into v_deleted_users, v_signups, v_failed_logins
      from auth.audit_log_entries
      where created_at >= now() - interval '15 minutes';

      if v_deleted_users >= 3 then
        perform security_audit.log_event(
          p_event_type := 'watchdog_auth_user_deletions',
          p_severity := 'critical',
          p_table_name := 'auth.audit_log_entries',
          p_summary := format('%s user deletions in the last 15 minutes', v_deleted_users),
          p_details := jsonb_build_object('user_deleted', v_deleted_users),
          p_cooldown := interval '15 minutes'
        );
      end if;

      if v_signups >= 20 then
        perform security_audit.log_event(
          p_event_type := 'watchdog_auth_signup_spike',
          p_severity := 'warning',
          p_table_name := 'auth.audit_log_entries',
          p_summary := format('%s new signups in the last 15 minutes', v_signups),
          p_details := jsonb_build_object('user_signedup', v_signups),
          p_cooldown := interval '15 minutes'
        );
      end if;

      if v_failed_logins >= 15 then
        perform security_audit.log_event(
          p_event_type := 'watchdog_auth_failed_logins',
          p_severity := 'warning',
          p_table_name := 'auth.audit_log_entries',
          p_summary := format('%s failed logins in the last 15 minutes', v_failed_logins),
          p_details := jsonb_build_object('failed_logins', v_failed_logins),
          p_cooldown := interval '15 minutes'
        );
      end if;
    end if;
  exception when others then
    null;
  end;

  delete from security_audit.events
  where created_at < now() - interval '30 days';
end;
$$;

revoke all on all functions in schema security_audit from public, anon, authenticated;

select security_audit.refresh_policy_baseline();

-- Install DDL event triggers last so this migration does not emit false alerts for itself.
do $$
begin
  drop event trigger if exists security_audit_ddl_trigger;
  create event trigger security_audit_ddl_trigger
    on ddl_command_end
    execute function security_audit.on_ddl_command();

  drop event trigger if exists security_audit_drop_trigger;
  create event trigger security_audit_drop_trigger
    on sql_drop
    execute function security_audit.on_sql_drop();
exception when insufficient_privilege then
  raise notice 'Skipping event trigger creation: insufficient privilege for role %', current_user;
end;
$$;

do $$
begin
  if exists (select 1 from pg_catalog.pg_extension where extname = 'pg_cron') then
    perform cron.unschedule(jobid)
    from cron.job
    where jobname = 'moviescout-security-watchdog';

    perform cron.schedule(
      'moviescout-security-watchdog',
      '*/10 * * * *',
      $cron$select security_audit.run_watchdog();$cron$
    );
  else
    raise notice 'pg_cron extension is not enabled yet. Enable pg_cron in Supabase Dashboard and schedule security_audit.run_watchdog().';
  end if;
exception when others then
  raise notice 'Could not schedule pg_cron job automatically: %', sqlerrm;
end;
$$;
