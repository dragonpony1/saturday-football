-- Paste this whole thing into Supabase → SQL Editor → Run. One time only.
create table if not exists ah_workbook (
  student text primary key,     -- lowercase name
  name text,
  data jsonb not null default '{}',
  updated_at timestamptz not null default now()
);
alter table ah_workbook enable row level security;
drop policy if exists "family can read and write" on ah_workbook;
create policy "family can read and write" on ah_workbook
  for all using (true) with check (true);
