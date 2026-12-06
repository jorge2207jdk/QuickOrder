-- Entorno PostgreSQL de CI que simula únicamente las piezas de Supabase Auth
-- usadas por las migraciones. No sustituye las pruebas dentro de Supabase real.
create role anon nologin;
create role authenticated nologin;

create schema auth;
grant usage on schema auth to anon, authenticated;

create table auth.users (
  id uuid primary key
);

create function auth.uid()
returns uuid
language sql
stable
as $function$
  select nullif(current_setting('request.jwt.claim.sub', true), '')::uuid;
$function$;

grant execute on function auth.uid() to anon, authenticated;

-- Esquema mínimo para probar las policies de Supabase Storage en CI.
-- No pretende reproducir el servicio de almacenamiento ni sus APIs.
create schema storage;

create table storage.buckets (
  id text primary key,
  name text not null,
  public boolean not null default false,
  file_size_limit bigint,
  allowed_mime_types text[]
);

create table storage.objects (
  id uuid primary key default gen_random_uuid(),
  bucket_id text not null references storage.buckets(id),
  name text not null,
  owner_id text,
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  unique (bucket_id, name)
);

alter table storage.objects enable row level security;
grant usage on schema storage to anon, authenticated;
grant select on storage.objects to authenticated;
grant insert, update, delete on storage.objects to authenticated;
