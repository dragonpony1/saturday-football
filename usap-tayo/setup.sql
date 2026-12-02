-- Usap Tayo: paste this whole thing into Supabase → SQL Editor → Run. One time only.

create table if not exists usap_events (
  id uuid primary key,
  pair text not null,           -- pair code from the link
  type text not null,           -- 'profile' | 'msg' | 'react' | 'save' | 'unsave'
  data jsonb not null default '{}',
  who text,
  audio text,                   -- voice clip as a data URL (kept out of list loads)
  created_at timestamptz not null default now()
);

create index if not exists usap_events_pair on usap_events (pair, created_at);

alter table usap_events enable row level security;

drop policy if exists "pair can read and write" on usap_events;
create policy "pair can read and write" on usap_events
  for all using (true) with check (true);

alter publication supabase_realtime add table usap_events;
