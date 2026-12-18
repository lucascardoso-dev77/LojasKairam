-- Rode no Supabase: SQL Editor > New query > Run
create table if not exists products (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  category text not null check (category in ('feminina','masculina','calcados','acessorios')),
  price numeric(10,2) not null,
  image_url text,
  image_path text,
  active boolean not null default true,
  created_at timestamptz not null default now()
);
alter table products enable row level security;
create policy "publico le ativos" on products for select using (active = true or auth.role() = 'authenticated');
create policy "admin insere" on products for insert to authenticated with check (true);
create policy "admin altera" on products for update to authenticated using (true);
create policy "admin apaga"  on products for delete to authenticated using (true);

insert into storage.buckets (id, name, public) values ('produtos','produtos', true) on conflict do nothing;
create policy "fotos publicas" on storage.objects for select using (bucket_id = 'produtos');
create policy "admin envia fotos" on storage.objects for insert to authenticated with check (bucket_id = 'produtos');
create policy "admin apaga fotos" on storage.objects for delete to authenticated using (bucket_id = 'produtos');
