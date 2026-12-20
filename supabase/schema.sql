-- Städte-Duell: Datenbank für die echte Städtetabelle.
-- In Supabase unter "SQL Editor" einfügen und einmal ausführen.

create table if not exists public.cities (
  id  text primary key,
  pop integer not null  -- Einwohner in Tausend (gerundet)
);
insert into public.cities (id, pop) values
  ('koeln',1084),('duesseldorf',631),('dortmund',595),('gelsenkirchen',263),
  ('muenchen',1510),('nuernberg',526),('hamburg',1892),('bremen',577),
  ('berlin',3755),('frankfurt',773),('stuttgart',633),('leipzig',616),('essen',584),('dresden',566),
  ('hannover',548),('duisburg',503),('bochum',364),('wuppertal',359),('bonn',336)
on conflict (id) do update set pop = excluded.pop;

create table if not exists public.runs (
  id         bigint generated always as identity primary key,
  day        date    not null,
  city       text    not null references public.cities(id),
  score      integer not null check (score between 0 and 2000000),
  wave       smallint not null check (wave between 1 and 12),
  device     uuid    not null,
  created_at timestamptz not null default now(),
  unique (day, device)            -- ein Wertungslauf pro Gerät und Tag
);
create index if not exists runs_day_city on public.runs (day, city);

-- Die App darf nur eintragen (für heute oder gestern, wegen Zeitzonen), nie lesen, ändern oder löschen.
alter table public.runs enable row level security;
alter table public.cities enable row level security;
drop policy if exists runs_insert on public.runs;
create policy runs_insert on public.runs for insert to anon
  with check (day between current_date - 1 and current_date + 1);
revoke all on public.runs from anon, authenticated;
grant insert (day, city, score, wave, device) on public.runs to anon;
revoke all on public.cities from anon, authenticated;

-- Tagesstand: Spielerzahl und Durchschnitt je Stadt (nur Summen, keine einzelnen Läufe).
create or replace function public.day_stats(d date)
returns table (city text, players integer, avg_score numeric)
language sql stable security definer set search_path = public as $$
  select r.city, count(*)::int, round(avg(r.score), 1)
  from runs r where r.day = d group by r.city;
$$;

-- Ligapunkte der Saison: Für jeden abgeschlossenen Spieltag bekommt eine Stadt
-- einen Punkt für jede Stadt, die sie in der Tageswertung schlägt.
-- Tageswertung = Durchschnitt × (1 + min(Spieler je 1.000 Einwohner, 8) × 2,5 %).
create or replace function public.season_table(from_day date, to_day date)
returns table (city text, points integer)
language sql stable security definer set search_path = public as $$
  with daily as (
    select r.day, r.city,
           avg(r.score) * (1 + least(count(*)::numeric / c.pop, 8) * 0.025) as s
    from runs r join cities c on c.id = r.city
    where r.day >= from_day and r.day < to_day
    group by r.day, r.city, c.pop
  ),
  pts as (
    select a.city, count(*)::int as p
    from daily a
    join cities b on b.id <> a.city
    left join daily o on o.day = a.day and o.city = b.id
    where o.s is null or a.s > o.s
    group by a.city
  )
  select c.id, coalesce(p.p, 0) from cities c left join pts p on p.city = c.id;
$$;

revoke all on function public.day_stats(date) from public;
revoke all on function public.season_table(date, date) from public;
grant execute on function public.day_stats(date) to anon;
grant execute on function public.season_table(date, date) to anon;
