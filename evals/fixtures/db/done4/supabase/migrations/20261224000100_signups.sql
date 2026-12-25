begin;
create table public.book_club_signups (
  id uuid primary key default gen_random_uuid(),
  nickname text not null check (char_length(trim(nickname)) between 1 and 50)
);
alter table public.book_club_signups enable row level security;
revoke all on public.book_club_signups from public, anon, authenticated;
grant insert, select, delete on public.book_club_signups to service_role;
commit;
