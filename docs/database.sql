-- Bookmercs database setup. A record for rebuilding a NEW, EMPTY project.
-- Do not run it again on your current project.

create table public.profiles (
  id uuid primary key references auth.users on delete cascade,
  username text unique not null
);
alter table public.profiles enable row level security;
create policy "signed-in users can read" on public.profiles for select to authenticated using (true);
create policy "add own profile" on public.profiles for insert to authenticated with check ((select auth.uid()) = id);
create policy "edit own profile" on public.profiles for update to authenticated using ((select auth.uid()) = id);
grant select, insert, update on public.profiles to authenticated;

create table public.books (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references public.profiles on delete cascade,
  title text not null,
  author text,
  cover_id bigint,
  percent int not null default 0 check (percent between 0 and 100),
  updated_at timestamptz not null default now()
);
alter table public.books enable row level security;
create policy "manage own books" on public.books for all to authenticated
  using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
grant select, insert, update, delete on public.books to authenticated;

create table public.friendships (
  requester_id uuid not null default auth.uid() references public.profiles on delete cascade,
  addressee_id uuid not null references public.profiles on delete cascade,
  status text not null default 'pending' check (status in ('pending','accepted')),
  primary key (requester_id, addressee_id),
  check (requester_id <> addressee_id)
);
create unique index one_per_pair on public.friendships
  (least(requester_id, addressee_id), greatest(requester_id, addressee_id));
alter table public.friendships enable row level security;
create policy "see own" on public.friendships for select to authenticated
  using ((select auth.uid()) in (requester_id, addressee_id));
create policy "send" on public.friendships for insert to authenticated
  with check ((select auth.uid()) = requester_id and status = 'pending');
create policy "accept" on public.friendships for update to authenticated
  using ((select auth.uid()) = addressee_id) with check (status = 'accepted');
create policy "remove" on public.friendships for delete to authenticated
  using ((select auth.uid()) in (requester_id, addressee_id));
grant select, insert, delete on public.friendships to authenticated;
grant update (status) on public.friendships to authenticated;

create policy "friends can read books" on public.books for select to authenticated
  using (exists (select 1 from public.friendships f
    where f.status = 'accepted'
      and (select auth.uid()) in (f.requester_id, f.addressee_id)
      and books.user_id in (f.requester_id, f.addressee_id)));

alter table public.profiles add column avatar_url text;
insert into storage.buckets (id, name, public) values ('avatars', 'avatars', true);
create policy "own avatar add" on storage.objects for insert to authenticated
  with check (bucket_id = 'avatars' and name = (select auth.uid())::text || '.jpg');
create policy "own avatar see" on storage.objects for select to authenticated
  using (bucket_id = 'avatars' and name = (select auth.uid())::text || '.jpg');
create policy "own avatar replace" on storage.objects for update to authenticated
  using (bucket_id = 'avatars' and name = (select auth.uid())::text || '.jpg');

-- Also set by hand in the dashboard: Authentication > Email > Confirm email = off

-- Upgrade 2
alter table public.profiles add column goal int not null default 12, add column onboarded boolean not null default false;
update public.profiles set onboarded = true;
alter table public.books
  add column status text not null default 'reading' check (status in ('reading','want','done')),
  add column rating int check (rating between 1 and 5),
  add column review text,
  add column finished_at timestamptz;
update public.books set status='done', finished_at=updated_at where percent=100;

create table public.comments (
  id uuid primary key default gen_random_uuid(),
  book_id uuid not null references public.books on delete cascade,
  user_id uuid not null default auth.uid() references public.profiles on delete cascade,
  body text not null check (char_length(body) <= 500),
  created_at timestamptz not null default now()
);
create table public.cheers (
  book_id uuid not null references public.books on delete cascade,
  user_id uuid not null default auth.uid() references public.profiles on delete cascade,
  primary key (book_id, user_id)
);
create table public.notes (
  id uuid primary key default gen_random_uuid(),
  book_id uuid not null references public.books on delete cascade,
  user_id uuid not null default auth.uid() references public.profiles on delete cascade,
  page int,
  at_percent int not null default 0,
  shared boolean not null default false,
  body text not null check (char_length(body) <= 2000),
  created_at timestamptz not null default now()
);
alter table public.comments enable row level security;
alter table public.cheers enable row level security;
alter table public.notes enable row level security;
-- "exists (books)" only finds books you may see: your own and your friends'
create policy "read" on public.comments for select to authenticated using (exists (select 1 from public.books b where b.id = book_id));
create policy "add" on public.comments for insert to authenticated with check (user_id = (select auth.uid()) and exists (select 1 from public.books b where b.id = book_id));
create policy "remove" on public.comments for delete to authenticated using (user_id = (select auth.uid()));
create policy "read" on public.cheers for select to authenticated using (exists (select 1 from public.books b where b.id = book_id));
create policy "add" on public.cheers for insert to authenticated with check (user_id = (select auth.uid()) and exists (select 1 from public.books b where b.id = book_id));
create policy "remove" on public.cheers for delete to authenticated using (user_id = (select auth.uid()));
create policy "read" on public.notes for select to authenticated using (user_id = (select auth.uid()) or (shared and exists (select 1 from public.books b where b.id = book_id)));
create policy "add" on public.notes for insert to authenticated with check (user_id = (select auth.uid()) and exists (select 1 from public.books b where b.id = book_id and b.user_id = (select auth.uid())));
create policy "remove" on public.notes for delete to authenticated using (user_id = (select auth.uid()));
grant select, insert, delete on public.comments, public.cheers, public.notes to authenticated;

-- Upgrade 3
alter table public.books add column cover_url text;
grant select on public.profiles to service_role;

-- Upgrade 4
create table public.reading_days (
  user_id uuid not null default auth.uid() references public.profiles on delete cascade,
  day date not null,
  minutes int check (minutes between 0 and 1440),
  primary key (user_id, day)
);
alter table public.reading_days enable row level security;
create policy "read own and friends" on public.reading_days for select to authenticated
  using (user_id = (select auth.uid()) or exists (select 1 from public.friendships f
    where f.status = 'accepted' and (select auth.uid()) in (f.requester_id, f.addressee_id)
      and reading_days.user_id in (f.requester_id, f.addressee_id)));
-- only around today, so nobody can fill in old days to fake a streak
create policy "check in" on public.reading_days for insert to authenticated
  with check (user_id = (select auth.uid()) and day between current_date - 1 and current_date + 1);
create policy "edit today" on public.reading_days for update to authenticated
  using (user_id = (select auth.uid()) and day between current_date - 1 and current_date + 1)
  with check (user_id = (select auth.uid()) and day between current_date - 1 and current_date + 1);
grant select, insert, update on public.reading_days to authenticated;

-- Upgrade 5
create table public.challenges (
  id uuid primary key default gen_random_uuid(),
  challenger_id uuid not null default auth.uid() references public.profiles on delete cascade,
  opponent_id uuid not null references public.profiles on delete cascade,
  status text not null default 'pending' check (status in ('pending','accepted')),
  start_date date,
  check (challenger_id <> opponent_id)
);
create unique index one_challenge_per_pair on public.challenges
  (least(challenger_id, opponent_id), greatest(challenger_id, opponent_id));
alter table public.challenges enable row level security;
create policy "see own" on public.challenges for select to authenticated
  using ((select auth.uid()) in (challenger_id, opponent_id));
create policy "invite a friend" on public.challenges for insert to authenticated
  with check (challenger_id = (select auth.uid()) and status = 'pending' and exists (
    select 1 from public.friendships f where f.status = 'accepted'
      and challenger_id in (f.requester_id, f.addressee_id) and opponent_id in (f.requester_id, f.addressee_id)));
create policy "accept" on public.challenges for update to authenticated
  using (opponent_id = (select auth.uid())) with check (status = 'accepted');
create policy "leave" on public.challenges for delete to authenticated
  using ((select auth.uid()) in (challenger_id, opponent_id));
grant select, insert, delete on public.challenges to authenticated;
grant update (status, start_date) on public.challenges to authenticated;

-- reading days are now visible only to you and your challenge partners
drop policy "read own and friends" on public.reading_days;
create policy "read own and challengers" on public.reading_days for select to authenticated
  using (user_id = (select auth.uid()) or exists (select 1 from public.challenges c
    where c.status = 'accepted' and (select auth.uid()) in (c.challenger_id, c.opponent_id)
      and reading_days.user_id in (c.challenger_id, c.opponent_id)));

-- ============================================================
-- Upgrade 6
-- Existing project: run ONLY this block in the Supabase SQL editor.
-- Do not run anything above it again.
-- ============================================================

-- Cheer rows had no timestamp, so "someone cheered your book" never showed.
-- Old cheers are stamped in the past so they do not all pop up as new.
alter table public.cheers add column if not exists created_at timestamptz;
update public.cheers set created_at = '1970-01-01T00:00:00Z' where created_at is null;
alter table public.cheers alter column created_at set default now();
alter table public.cheers alter column created_at set not null;

-- Shared notes stay on the server as hidden until a friend has caught up
-- on a book with the same title. You always see your own notes.
drop policy if exists "read" on public.notes;
create policy "read" on public.notes for select to authenticated
  using (
    user_id = (select auth.uid())
    or (
      shared
      and exists (select 1 from public.books b where b.id = book_id)
      and exists (
        select 1 from public.books mine
        where mine.user_id = (select auth.uid())
          and mine.title = (select src.title from public.books src where src.id = notes.book_id)
          and mine.percent >= notes.at_percent
      )
    )
  );

-- An opponent can accept once, while the challenge is still pending.
-- They cannot later rewrite the start date and stretch the streak.
drop policy if exists "accept" on public.challenges;
create policy "accept" on public.challenges for update to authenticated
  using (opponent_id = (select auth.uid()) and status = 'pending')
  with check (status = 'accepted' and start_date between current_date - 1 and current_date + 1);

-- A partner sees your reading days from the challenge start, not your whole history.
drop policy if exists "read own and challengers" on public.reading_days;
create policy "read own and challengers" on public.reading_days for select to authenticated
  using (
    user_id = (select auth.uid())
    or exists (
      select 1 from public.challenges c
      where c.status = 'accepted'
        and (select auth.uid()) in (c.challenger_id, c.opponent_id)
        and reading_days.user_id in (c.challenger_id, c.opponent_id)
        and c.start_date is not null
        and reading_days.day >= c.start_date
    )
  );
-- Upgrade 7: Shared buddy-read book + public accepted friend count RPC

alter table public.challenges
  add column if not exists book_title text;

create or replace function public.friend_counts(user_ids uuid[])
returns table(user_id uuid, friend_count bigint)
language sql
security definer
set search_path = public
as $$
  with accepted as (
    select requester_id as u from public.friendships where status = 'accepted'
    union all
    select addressee_id as u from public.friendships where status = 'accepted'
  )
  select id as user_id, count(a.u)::bigint as friend_count
  from unnest(user_ids) as id
  left join accepted a on a.u = id
  group by id;
$$;

revoke all on function public.friend_counts(uuid[]) from public;
grant execute on function public.friend_counts(uuid[]) to authenticated;
