-- 009 · Filtro de base: texto (copy) que foi disparado em cada campanha.
alter table public.glassy_disparos
  add column if not exists copy text
  check (copy is null or char_length(btrim(copy)) between 1 and 4000);
