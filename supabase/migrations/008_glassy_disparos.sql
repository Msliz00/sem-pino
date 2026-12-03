-- 008 · MS COMPANY (painel Action Forte): página "Filtro de base".
-- Registro dos disparos de CRM (GOL e FRESCO) e se a base disparada passou pelo filtro.
-- O cruzamento com as métricas de cada operação roda no navegador: as planilhas de métricas
-- não sobem para o banco; fica guardado só o resumo (quantidades), sem dado pessoal.
-- A base disparada (lista de contatos) vai para o bucket privado glassy-bases, pasta disparos/.

create table if not exists public.glassy_disparos (
  id uuid primary key default gen_random_uuid(),
  nome text not null check (char_length(btrim(nome)) between 2 and 120),
  responsaveis text[] not null
    check (cardinality(responsaveis) between 1 and 3 and responsaveis <@ array['Bekas', 'Lipe', 'Brunão']::text[]),
  casa text not null check (casa in ('GOL', 'FRESCO')),
  tipo text not null check (tipo in ('SMS', 'Ligação', 'WhatsApp')),
  data_disparo date not null default current_date,
  status text not null default 'ativa' check (status in ('ativa', 'encerrada')),
  base_caminho text not null check (base_caminho like 'disparos/%'),
  base_nome text not null check (char_length(base_nome) between 1 and 200),
  base_contatos integer check (base_contatos is null or base_contatos >= 0),
  base_bytes bigint check (base_bytes is null or base_bytes >= 0),
  base_hash text check (base_hash is null or base_hash ~ '^[0-9a-f]{64}$'),
  filtrada boolean not null default false,
  filtro jsonb check (filtro is null or (jsonb_typeof(filtro) = 'object' and pg_column_size(filtro) <= 8192)),
  criado_por uuid not null default auth.uid() references auth.users(id),
  criado_em timestamptz not null default now()
);
create index if not exists glassy_disparos_criado_em_idx on public.glassy_disparos (criado_em desc);
create index if not exists glassy_disparos_criado_por_idx on public.glassy_disparos (criado_por);
create index if not exists glassy_disparos_ativos_idx on public.glassy_disparos (status) where status = 'ativa';

alter table public.glassy_disparos enable row level security;
revoke all on public.glassy_disparos from anon, authenticated;
grant select, insert on public.glassy_disparos to authenticated;
grant update (status) on public.glassy_disparos to authenticated;

create policy "glassy_disparos_membros_leem" on public.glassy_disparos
  for select to authenticated using ((select public.glassy_eh_membro()));
create policy "glassy_disparos_membros_cadastram" on public.glassy_disparos
  for insert to authenticated
  with check ((select public.glassy_eh_membro()) and criado_por = (select auth.uid()));
-- membros podem encerrar/reabrir um disparo (só a coluna status tem permissão de update)
create policy "glassy_disparos_membros_mudam_status" on public.glassy_disparos
  for update to authenticated
  using ((select public.glassy_eh_membro()))
  with check ((select public.glassy_eh_membro()));
