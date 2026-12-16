-- Jone: pro sign-up database setup
-- Paste all of this into Supabase → SQL Editor → New query, then press Run.
-- Safe to run again if you need to.

-- 1. Table of tradespeople who have joined
create table if not exists public.pros (
  id uuid primary key references auth.users (id) on delete cascade,
  name text not null check (char_length(name) between 2 and 40),
  trade text not null check (trade in ('Plumber','Electrician','Gardener','Carpenter','Handyman','Roofer','Mechanic')),
  tag text not null default '' check (char_length(tag) <= 40),
  bio text not null check (char_length(bio) between 1 and 180),
  skills text[] not null check (cardinality(skills) between 1 and 12),
  area_name text not null check (char_length(area_name) between 1 and 60),
  lat double precision not null check (lat between 49 and 61),
  lng double precision not null check (lng between -9 and 3),
  rate int not null check (rate between 10 and 300),
  callout int not null check (callout between 0 and 300),
  days boolean[] not null check (cardinality(days) = 7),
  look jsonb not null default '{}'::jsonb,
  photo_url text not null check (char_length(photo_url) between 1 and 400),
  joined date not null default current_date,
  verified boolean not null default false,
  updated_at timestamptz not null default now()
);

-- Older setups: photos became required later
alter table public.pros alter column photo_url set not null;

-- 2. Everyone can read listings; people can only change their own
alter table public.pros enable row level security;

grant select on table public.pros to anon;
grant select, insert, update, delete on table public.pros to authenticated;
grant select, insert, update, delete on table public.pros to service_role;
revoke truncate, trigger, references on table public.pros from anon, authenticated;

drop policy if exists "Anyone can view pros" on public.pros;
create policy "Anyone can view pros" on public.pros
  for select using (true);

drop policy if exists "Pros add their own listing" on public.pros;
create policy "Pros add their own listing" on public.pros
  for insert to authenticated with check ((select auth.uid()) = id);

drop policy if exists "Pros edit their own listing" on public.pros;
create policy "Pros edit their own listing" on public.pros
  for update to authenticated using ((select auth.uid()) = id) with check ((select auth.uid()) = id);

drop policy if exists "Pros remove their own listing" on public.pros;
create policy "Pros remove their own listing" on public.pros
  for delete to authenticated using ((select auth.uid()) = id);

-- 3. Pros can't give themselves the Verified badge or change their join date.
--    You verify someone by ticking "verified" in Supabase → Table Editor → pros.
create or replace function public.pros_protect() returns trigger
language plpgsql set search_path = '' as $$
begin
  if coalesce(auth.role(), '') in ('anon', 'authenticated') then
    if tg_op = 'INSERT' then
      new.verified := false;
      new.joined := current_date;
    else
      new.verified := old.verified;
      new.joined := old.joined;
    end if;
  end if;
  new.updated_at := now();
  return new;
end $$;

drop trigger if exists pros_protect on public.pros;
create trigger pros_protect before insert or update on public.pros
  for each row execute function public.pros_protect();

-- 4. Profile photos (public to view; each pro can only upload into their own folder)
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('photos', 'photos', true, 8388608, array['image/jpeg', 'image/png', 'image/webp'])
on conflict (id) do nothing;

drop policy if exists "Pros upload own photos" on storage.objects;
create policy "Pros upload own photos" on storage.objects
  for insert to authenticated
  with check (bucket_id = 'photos' and (storage.foldername(name))[1] = (select auth.uid())::text);

drop policy if exists "Pros update own photos" on storage.objects;
create policy "Pros update own photos" on storage.objects
  for update to authenticated
  using (bucket_id = 'photos' and (storage.foldername(name))[1] = (select auth.uid())::text);

drop policy if exists "Pros delete own photos" on storage.objects;
create policy "Pros delete own photos" on storage.objects
  for delete to authenticated
  using (bucket_id = 'photos' and (storage.foldername(name))[1] = (select auth.uid())::text);
