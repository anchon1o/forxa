-- =========================================================
-- Forxa · táboas e permisos en Supabase (proxecto "xogos")
-- Prefixo de táboas: fx_
-- Executar unha soa vez en: SQL Editor → New query → Run
-- =========================================================

-- 1) Táboa de proxectos
create table if not exists public.fx_projects (
  id          uuid primary key default gen_random_uuid(),
  owner       uuid not null default auth.uid() references auth.users(id) on delete cascade,
  name        text not null default 'Sen nome',
  data        jsonb not null,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);
create index if not exists fx_projects_owner_idx on public.fx_projects (owner, updated_at desc);

-- 2) Seguridade: cada persoa só ve e edita os seus proxectos
alter table public.fx_projects enable row level security;

drop policy if exists "fx_projects_select_own" on public.fx_projects;
drop policy if exists "fx_projects_insert_own" on public.fx_projects;
drop policy if exists "fx_projects_update_own" on public.fx_projects;
drop policy if exists "fx_projects_delete_own" on public.fx_projects;

create policy "fx_projects_select_own" on public.fx_projects
  for select to authenticated using (auth.uid() = owner);
create policy "fx_projects_insert_own" on public.fx_projects
  for insert to authenticated with check (auth.uid() = owner);
create policy "fx_projects_update_own" on public.fx_projects
  for update to authenticated using (auth.uid() = owner) with check (auth.uid() = owner);
create policy "fx_projects_delete_own" on public.fx_projects
  for delete to authenticated using (auth.uid() = owner);

-- 3) Almacén de ficheiros (imaxes e fontes), privado
insert into storage.buckets (id, name, public)
values ('forxa', 'forxa', false)
on conflict (id) do nothing;

-- Cada persoa só accede á súa carpeta: forxa/<id-de-usuario>/...
drop policy if exists "forxa_select_own" on storage.objects;
drop policy if exists "forxa_insert_own" on storage.objects;
drop policy if exists "forxa_update_own" on storage.objects;
drop policy if exists "forxa_delete_own" on storage.objects;

create policy "forxa_select_own" on storage.objects
  for select to authenticated
  using (bucket_id = 'forxa' and (storage.foldername(name))[1] = auth.uid()::text);
create policy "forxa_insert_own" on storage.objects
  for insert to authenticated
  with check (bucket_id = 'forxa' and (storage.foldername(name))[1] = auth.uid()::text);
create policy "forxa_update_own" on storage.objects
  for update to authenticated
  using (bucket_id = 'forxa' and (storage.foldername(name))[1] = auth.uid()::text);
create policy "forxa_delete_own" on storage.objects
  for delete to authenticated
  using (bucket_id = 'forxa' and (storage.foldername(name))[1] = auth.uid()::text);

-- 4) (Opcional) Límite duro no almacén: 2 MB por ficheiro e só imaxes e fontes
update storage.buckets
set file_size_limit = 2097152,
    allowed_mime_types = array['image/webp','image/png','image/jpeg','image/svg+xml','image/gif',
                               'font/ttf','font/otf','font/woff','font/woff2',
                               'application/font-woff','application/x-font-ttf','application/octet-stream']
where id = 'forxa';
