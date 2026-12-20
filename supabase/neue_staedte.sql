-- Elf neue Städte für die Städtetabelle (einmal im SQL Editor ausführen)
insert into public.cities (id, pop) values
  ('berlin',3755),('frankfurt',773),('stuttgart',633),('leipzig',616),('essen',584),('dresden',566),
  ('hannover',548),('duisburg',503),('bochum',364),('wuppertal',359),('bonn',336)
on conflict (id) do update set pop = excluded.pop;
select id, pop from public.cities order by pop desc;
