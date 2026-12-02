-- Mahj League setup. Paste this whole thing into Supabase → SQL Editor → Run.
-- Safe to run again later (it won't erase anything).
--
-- Admin PIN: your wife types this in the app to unlock the admin view.
-- >>> Change 1234 on the line below to your own PIN before you tap Run. <<<
create table if not exists league_settings (key text primary key, value text not null);
alter table league_settings enable row level security;
insert into league_settings values ('admin_pin', '1234')
  on conflict (key) do nothing;   -- to change the PIN later: update league_settings set value = 'NEW' where key = 'admin_pin';

create extension if not exists pgcrypto;

-- Members. Phone numbers stay private: nobody can read this table directly,
-- only through the functions below. Everyone else sees the roster view (no phones).
create table if not exists league_members (
  id uuid primary key default gen_random_uuid(),
  token uuid not null unique default gen_random_uuid(),   -- the "key" a phone keeps
  name text not null,
  phone text not null unique,                             -- digits only
  level text not null check (level in ('beginner','experienced','knows','master')),
  created_at timestamptz not null default now()
);
alter table league_members enable row level security;

create or replace view league_roster as
  select id, name, level, created_at from league_members;
grant select on league_roster to anon, authenticated;

create table if not exists league_events (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  day date not null,
  start_time time,
  location text not null default '',
  notes text not null default '',
  created_at timestamptz not null default now()
);
alter table league_events enable row level security;
drop policy if exists "anyone can read" on league_events;
create policy "anyone can read" on league_events for select using (true);

create table if not exists league_rsvps (
  event_id uuid not null references league_events(id) on delete cascade,
  member_id uuid not null references league_members(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (event_id, member_id)
);
alter table league_rsvps enable row level security;
drop policy if exists "anyone can read" on league_rsvps;
create policy "anyone can read" on league_rsvps for select using (true);

create table if not exists league_messages (
  id bigint generated always as identity primary key,
  member_id uuid references league_members(id) on delete set null,
  name text not null,
  body text not null,
  kind text not null default 'chat',          -- 'chat' or 'system'
  created_at timestamptz not null default now()
);
alter table league_messages enable row level security;
drop policy if exists "anyone can read" on league_messages;
create policy "anyone can read" on league_messages for select using (true);

-- "Sam joined the league" note in the chat
create or replace function league_member_joined() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  insert into league_messages (member_id, name, body, kind)
  values (new.id, new.name, new.name || ' joined the league', 'system');
  return new;
end $$;
drop trigger if exists league_member_joined on league_members;
create trigger league_member_joined after insert on league_members
  for each row execute function league_member_joined();

-- ---------- member functions ----------
create or replace function league_clean_phone(p text) returns text
language sql immutable as $$
  select regexp_replace(regexp_replace(coalesce(p,''), '\D', '', 'g'), '^1(\d{10})$', '\1')
$$;

create or replace function league_join(p_name text, p_phone text, p_level text)
returns table (id uuid, token uuid, name text, level text, existing boolean)
language plpgsql security definer set search_path = public as $$
declare ph text := league_clean_phone(p_phone);
begin
  if length(ph) < 10 then raise exception 'Please enter a full phone number'; end if;
  if length(trim(coalesce(p_name,''))) = 0 then raise exception 'Please enter your name'; end if;
  return query select m.id, m.token, m.name, m.level, true from league_members m where m.phone = ph;
  if found then return; end if;
  return query insert into league_members as m (name, phone, level)
    values (left(trim(p_name), 40), ph, p_level)
    returning m.id, m.token, m.name, m.level, false;
end $$;

create or replace function league_signin(p_phone text)
returns table (id uuid, token uuid, name text, level text, existing boolean)
language sql security definer set search_path = public as $$
  select m.id, m.token, m.name, m.level, true from league_members m
  where m.phone = league_clean_phone(p_phone)
$$;

create or replace function league_update_me(p_token uuid, p_name text, p_level text)
returns table (id uuid, token uuid, name text, level text, existing boolean)
language sql security definer set search_path = public as $$
  update league_members m set name = left(trim(p_name), 40), level = p_level
  where m.token = p_token and length(trim(p_name)) > 0
  returning m.id, m.token, m.name, m.level, true
$$;

create or replace function league_rsvp(p_token uuid, p_event uuid, p_going boolean)
returns void language plpgsql security definer set search_path = public as $$
declare mid uuid;
begin
  select m.id into mid from league_members m where m.token = p_token;
  if mid is null then raise exception 'Please register again'; end if;
  if p_going then
    insert into league_rsvps (event_id, member_id) values (p_event, mid) on conflict do nothing;
  else
    delete from league_rsvps r where r.event_id = p_event and r.member_id = mid;
  end if;
end $$;

-- ---------- admin functions (need the PIN) ----------
create or replace function league_admin_ok(p_pin text) returns boolean
language sql security definer set search_path = public as $$
  select exists (select 1 from league_settings where key = 'admin_pin' and value = p_pin)
$$;

create or replace function league_admin_check(p_pin text) returns boolean
language sql security definer set search_path = public as $$ select league_admin_ok(p_pin) $$;

create or replace function league_admin_members(p_pin text)
returns table (id uuid, name text, phone text, level text, created_at timestamptz)
language plpgsql security definer set search_path = public as $$
begin
  if not league_admin_ok(p_pin) then raise exception 'Wrong admin PIN'; end if;
  return query select m.id, m.name, m.phone, m.level, m.created_at from league_members m order by m.name;
end $$;

create or replace function league_delete_event(p_pin text, p_id uuid)
returns void language plpgsql security definer set search_path = public as $$
begin
  if not league_admin_ok(p_pin) then raise exception 'Wrong admin PIN'; end if;
  delete from league_events where id = p_id;
end $$;

create or replace function league_remove_member(p_pin text, p_id uuid)
returns void language plpgsql security definer set search_path = public as $$
begin
  if not league_admin_ok(p_pin) then raise exception 'Wrong admin PIN'; end if;
  delete from league_members where id = p_id;
end $$;

create or replace function league_delete_message(p_pin text, p_id bigint)
returns void language plpgsql security definer set search_path = public as $$
begin
  if not league_admin_ok(p_pin) then raise exception 'Wrong admin PIN'; end if;
  delete from league_messages where id = p_id;
end $$;

-- ---------- payments (version 1.1) ----------
alter table league_events add column if not exists cost numeric(8,2) not null default 0;
alter table league_rsvps add column if not exists paid boolean not null default false;

create or replace function league_mark_paid(p_pin text, p_event uuid, p_member uuid, p_paid boolean)
returns void language plpgsql security definer set search_path = public as $$
begin
  if not league_admin_ok(p_pin) then raise exception 'Wrong admin PIN'; end if;
  update league_rsvps set paid = p_paid where event_id = p_event and member_id = p_member;
end $$;

create or replace function league_get_venmo() returns text
language sql security definer set search_path = public as $$
  select value from league_settings where key = 'venmo'
$$;

create or replace function league_set_venmo(p_pin text, p_handle text)
returns void language plpgsql security definer set search_path = public as $$
begin
  if not league_admin_ok(p_pin) then raise exception 'Wrong admin PIN'; end if;
  insert into league_settings values ('venmo', regexp_replace(trim(coalesce(p_handle,'')), '^@', ''))
    on conflict (key) do update set value = excluded.value;
end $$;

-- ---------- event chats (version 1.3) ----------
alter table league_messages add column if not exists event_id uuid references league_events(id) on delete cascade;

drop function if exists league_say(uuid, text);
create or replace function league_say(p_token uuid, p_body text, p_event uuid)
returns void language plpgsql security definer set search_path = public as $$
declare mid uuid; nm text;
begin
  select m.id, m.name into mid, nm from league_members m where m.token = p_token;
  if mid is null then raise exception 'Please register again'; end if;
  if p_event is null then raise exception 'Only the organizer can post in league news'; end if;
  if length(trim(coalesce(p_body,''))) = 0 then return; end if;
  insert into league_messages (member_id, name, body, event_id) values (mid, nm, left(trim(p_body), 1000), p_event);
end $$;

create or replace function league_announce(p_pin text, p_token uuid, p_body text)
returns void language plpgsql security definer set search_path = public as $$
declare mid uuid; nm text;
begin
  if not league_admin_ok(p_pin) then raise exception 'Only the organizer can post in league news'; end if;
  select m.id, m.name into mid, nm from league_members m where m.token = p_token;
  if mid is null then raise exception 'Please register again'; end if;
  if length(trim(coalesce(p_body,''))) = 0 then return; end if;
  insert into league_messages (member_id, name, body) values (mid, nm, left(trim(p_body), 1000));
end $$;

-- ---------- private events (version 1.6) ----------
alter table league_events add column if not exists private boolean not null default false;

-- the public list only shows public events
drop policy if exists "anyone can read" on league_events;
create policy "anyone can read" on league_events for select using (not private);

-- chat messages in private events are hidden too (fetched below by people with the link)
drop policy if exists "anyone can read" on league_messages;
create policy "anyone can read" on league_messages for select
  using (event_id is null or exists (select 1 from league_events e where e.id = event_id and not e.private));

-- someone opening an event link
create or replace function league_event_by_id(p_id uuid) returns setof league_events
language sql security definer set search_path = public as $$
  select * from league_events where id = p_id
$$;

-- private events this member signed up for (so they still see them on a new phone)
create or replace function league_my_events(p_token uuid) returns setof league_events
language sql security definer set search_path = public as $$
  select e.* from league_events e
  join league_rsvps r on r.event_id = e.id
  join league_members m on m.id = r.member_id
  where m.token = p_token
$$;

-- the organizer sees everything
create or replace function league_admin_events(p_pin text) returns setof league_events
language plpgsql security definer set search_path = public as $$
begin
  if not league_admin_ok(p_pin) then raise exception 'Wrong admin PIN'; end if;
  return query select * from league_events order by day, start_time;
end $$;

-- chat for one event (works for private events when you have the link)
create or replace function league_event_messages(p_event uuid) returns setof league_messages
language sql security definer set search_path = public as $$
  select * from league_messages where event_id = p_event order by id desc limit 300
$$;



-- ---------- spot limit (version 1.7) ----------
alter table league_events add column if not exists max_spots int;   -- null = no limit

drop function if exists league_save_event(text, uuid, text, date, time, text, text, numeric, boolean);
create or replace function league_save_event(p_pin text, p_id uuid, p_title text, p_day date,
  p_time time, p_location text, p_notes text, p_cost numeric, p_private boolean, p_max int)
returns uuid language plpgsql security definer set search_path = public as $$
declare eid uuid;
begin
  if not league_admin_ok(p_pin) then raise exception 'Wrong admin PIN'; end if;
  if p_id is null then
    insert into league_events (title, day, start_time, location, notes, cost, private, max_spots)
    values (p_title, p_day, p_time, coalesce(p_location,''), coalesce(p_notes,''), coalesce(p_cost,0),
            coalesce(p_private,false), nullif(p_max, 0))
    returning id into eid;
  else
    update league_events set title = p_title, day = p_day, start_time = p_time,
      location = coalesce(p_location,''), notes = coalesce(p_notes,''), cost = coalesce(p_cost,0),
      private = coalesce(p_private,false), max_spots = nullif(p_max, 0)
      where id = p_id returning id into eid;
  end if;
  return eid;
end $$;

-- RSVP now stops when the night is full
create or replace function league_rsvp(p_token uuid, p_event uuid, p_going boolean)
returns void language plpgsql security definer set search_path = public as $$
declare mid uuid; cap int;
begin
  select m.id into mid from league_members m where m.token = p_token;
  if mid is null then raise exception 'Please register again'; end if;
  if p_going then
    select max_spots into cap from league_events where id = p_event for update;  -- one sign-up at a time
    if cap is not null and (select count(*) from league_rsvps where event_id = p_event) >= cap
       and not exists (select 1 from league_rsvps where event_id = p_event and member_id = mid) then
      raise exception 'Sorry, this night is full';
    end if;
    insert into league_rsvps (event_id, member_id) values (p_event, mid) on conflict do nothing;
  else
    delete from league_rsvps r where r.event_id = p_event and r.member_id = mid;
  end if;
end $$;

-- Live updates
do $$
declare t text;
begin
  foreach t in array array['league_events','league_rsvps','league_messages'] loop
    if not exists (select 1 from pg_publication_tables
                   where pubname = 'supabase_realtime' and tablename = t) then
      execute format('alter publication supabase_realtime add table %I', t);
    end if;
  end loop;
end $$;
