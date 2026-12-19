\set ON_ERROR_STOP on

begin;

do $$
declare
  v_tables text;
begin
  select string_agg(c.relname, ', ' order by c.relname)
    into v_tables
  from pg_catalog.pg_class c
  join pg_catalog.pg_namespace n on n.oid = c.relnamespace
  where n.nspname = 'public'
    and c.relkind in ('r', 'p')
    and not c.relrowsecurity;

  if v_tables is not null then
    raise exception 'RLS disabled on public tables: %', v_tables;
  end if;
end;
$$;

do $$
begin
  if exists (
    select 1
    from pg_catalog.pg_class c
    join pg_catalog.pg_namespace n on n.oid = c.relnamespace
    where n.nspname = 'public'
      and c.relname = 'user_ai_settings'
  ) then
    null;
  else
    raise exception 'Expected public.user_ai_settings table to exist';
  end if;
end;
$$;

insert into auth.users (id, instance_id, aud, role, email, encrypted_password, raw_user_meta_data, created_at, updated_at)
values
  (
    '11111111-1111-1111-1111-111111111111',
    '00000000-0000-0000-0000-000000000000',
    'authenticated',
    'authenticated',
    'rls-user-a@example.invalid',
    '',
    '{"full_name": "RLS User A"}'::jsonb,
    now(),
    now()
  ),
  (
    '22222222-2222-2222-2222-222222222222',
    '00000000-0000-0000-0000-000000000000',
    'authenticated',
    'authenticated',
    'rls-user-b@example.invalid',
    '',
    '{"full_name": "RLS User B"}'::jsonb,
    now(),
    now()
  );

update public.profiles
   set is_public = false,
       providers_string = '8'
 where id in ('11111111-1111-1111-1111-111111111111', '22222222-2222-2222-2222-222222222222');

insert into public.user_ai_settings (user_id, active_provider, ai_translation_enabled, providers)
values
  ('11111111-1111-1111-1111-111111111111', 'gemini', true, '{"gemini":{"key":"enc-a"}}'::jsonb),
  ('22222222-2222-2222-2222-222222222222', 'gemini', false, '{"gemini":{"key":"enc-b"}}'::jsonb);

insert into public.user_titles (user_id, tmdb_id, media_type, list_name, name)
values
  ('11111111-1111-1111-1111-111111111111', 550, 'movie', 'watchlist', 'Private Title A');

insert into public.user_episode_ratings (user_id, show_tmdb_id, season_number, episode_number, episode_tmdb_id, rating)
values
  ('11111111-1111-1111-1111-111111111111', 1396, 1, 1, 62085, 9.0);

insert into public.user_comments (user_id, tmdb_id, media_type, comment, is_public)
values
  ('11111111-1111-1111-1111-111111111111', 550, 'movie', 'Private comment', false),
  ('11111111-1111-1111-1111-111111111111', 603, 'movie', 'Public comment', true);

-- Verify anon isolation.
set local role anon;
set local "request.jwt.claim.sub" = '';
set local "request.jwt.claims" = '{"role":"anon"}';

do $$
declare
  v_count integer;
begin
  select count(*) into v_count from public.profiles
   where id = '11111111-1111-1111-1111-111111111111';
  if v_count <> 0 then raise exception 'anon read private profile'; end if;

  select count(*) into v_count from public.user_ai_settings;
  if v_count <> 0 then raise exception 'anon read user_ai_settings'; end if;

  select count(*) into v_count from public.user_titles
   where user_id = '11111111-1111-1111-1111-111111111111';
  if v_count <> 0 then raise exception 'anon read private user_titles'; end if;

  select count(*) into v_count from public.user_episode_ratings;
  if v_count <> 0 then raise exception 'anon read user_episode_ratings'; end if;

  select count(*) into v_count from public.user_comments
   where is_public = false and user_id = '11111111-1111-1111-1111-111111111111';
  if v_count <> 0 then raise exception 'anon read private user_comments'; end if;

  select count(*) into v_count from public.user_comments
   where is_public = true and tmdb_id = 603 and user_id = '11111111-1111-1111-1111-111111111111';
  if v_count <> 1 then raise exception 'anon could not read public comment'; end if;

  begin
    perform * from security_audit.events limit 1;
    raise exception 'anon unexpectedly accessed security_audit.events';
  exception when insufficient_privilege then
    null;
  end;

  begin
    perform security_audit.run_watchdog();
    raise exception 'anon unexpectedly executed security_audit.run_watchdog()';
  exception when insufficient_privilege then
    null;
  end;
end;
$$;

-- Verify cross-user isolation for authenticated user B trying to access user A data.
set local role authenticated;
set local "request.jwt.claim.sub" = '22222222-2222-2222-2222-222222222222';
set local "request.jwt.claims" = '{"sub":"22222222-2222-2222-2222-222222222222","role":"authenticated"}';

do $$
declare
  v_count integer;
begin
  select count(*) into v_count from public.profiles
   where id = '11111111-1111-1111-1111-111111111111';
  if v_count <> 0 then raise exception 'user B read private profile A'; end if;

  select count(*) into v_count from public.user_ai_settings
   where user_id = '11111111-1111-1111-1111-111111111111';
  if v_count <> 0 then raise exception 'user B read user A ai settings'; end if;

  select count(*) into v_count from public.user_ai_settings
   where user_id = '22222222-2222-2222-2222-222222222222';
  if v_count <> 1 then raise exception 'user B could not read own ai settings'; end if;

  select count(*) into v_count from public.user_titles
   where user_id = '11111111-1111-1111-1111-111111111111';
  if v_count <> 0 then raise exception 'user B read private user_titles A'; end if;

  select count(*) into v_count from public.user_episode_ratings
   where user_id = '11111111-1111-1111-1111-111111111111';
  if v_count <> 0 then raise exception 'user B read user A episode ratings'; end if;

  select count(*) into v_count from public.user_comments
   where is_public = false and user_id = '11111111-1111-1111-1111-111111111111';
  if v_count <> 0 then raise exception 'user B read private comment A'; end if;

  select count(*) into v_count from public.user_comments
   where is_public = true and tmdb_id = 603 and user_id = '11111111-1111-1111-1111-111111111111';
  if v_count <> 1 then raise exception 'user B could not read public comment A'; end if;

  update public.user_titles
     set name = 'tampered'
   where user_id = '11111111-1111-1111-1111-111111111111';
  get diagnostics v_count = row_count;
  if v_count <> 0 then raise exception 'user B updated user A title'; end if;

  delete from public.user_ai_settings
   where user_id = '11111111-1111-1111-1111-111111111111';
  get diagnostics v_count = row_count;
  if v_count <> 0 then raise exception 'user B deleted user A ai settings'; end if;

  begin
    insert into public.user_ai_settings (user_id, active_provider)
    values ('11111111-1111-1111-1111-111111111111', 'openai');
    raise exception 'user B inserted ai settings for user A';
  exception when insufficient_privilege then
    null;
  end;

  begin
    perform * from security_audit.events limit 1;
    raise exception 'authenticated user unexpectedly accessed security_audit.events';
  exception when insufficient_privilege then
    null;
  end;

  begin
    perform security_audit.run_watchdog();
    raise exception 'authenticated user unexpectedly executed security_audit.run_watchdog()';
  exception when insufficient_privilege then
    null;
  end;
end;
$$;

reset role;
reset "request.jwt.claim.sub";
reset "request.jwt.claims";

select security_audit.run_watchdog();

rollback;
