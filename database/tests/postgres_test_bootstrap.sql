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
