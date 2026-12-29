create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id, username, avatar_url, is_public)
  values (
    new.id,
    coalesce(
      nullif(trim(new.raw_user_meta_data->>'full_name'), ''),
      nullif(trim(new.raw_user_meta_data->>'name'), ''),
      nullif(trim(split_part(coalesce(new.email, ''), '@', 1)), '')
    ),
    coalesce(
      nullif(trim(new.raw_user_meta_data->>'avatar_url'), ''),
      nullif(trim(new.raw_user_meta_data->>'picture'), '')
    ),
    false
  )
  on conflict (id) do update set
    username = coalesce(nullif(trim(public.profiles.username), ''), excluded.username),
    avatar_url = coalesce(nullif(trim(public.profiles.avatar_url), ''), excluded.avatar_url);
  return new;
end;
$$;
