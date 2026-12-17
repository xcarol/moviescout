alter table public.user_comments
  add column if not exists is_public boolean default false not null;

drop policy if exists "Comments are viewable by everyone." on public.user_comments;
drop policy if exists "Comments are viewable if public or own." on public.user_comments;

create policy "Comments are viewable if public or own."
  on public.user_comments for select
  using ( is_public = true or auth.uid() = user_id );
