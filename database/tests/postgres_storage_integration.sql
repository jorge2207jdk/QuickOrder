-- Pruebas de integración de policies Storage en PostgreSQL CI.
-- Ejecutar después del bootstrap, migraciones 0001-0004 y pruebas RLS base.
\set ON_ERROR_STOP on

create or replace function public.storage_test_assert(condition boolean, failure_message text)
returns void
language plpgsql
as $function$
begin
  if condition is distinct from true then
    raise exception 'Storage assertion failed: %', failure_message;
  end if;
end;
$function$;

create or replace function public.storage_test_expect_sqlstate(statement text, expected_state text)
returns void
language plpgsql
as $function$
declare
  actual_state text;
begin
  begin
    execute statement;
  exception when others then
    get stacked diagnostics actual_state = returned_sqlstate;
    if actual_state = expected_state then
      return;
    end if;
    raise exception 'Expected SQLSTATE %, got % while executing: %',
      expected_state, actual_state, statement;
  end;
  raise exception 'Expected SQLSTATE %, but statement succeeded: %',
    expected_state, statement;
end;
$function$;

insert into storage.buckets (id, name, public) values ('other-bucket', 'other-bucket', false);

select public.storage_test_assert(
  (select public and file_size_limit = 5242880
          and allowed_mime_types = array['image/jpeg','image/png','image/webp']::text[]
   from storage.buckets where id = 'restaurant-public'),
  'El bucket debe ser público, limitar a 5 MiB y aceptar solo JPEG/PNG/WebP'
);

-- Owner A puede crear un objeto dentro de su restaurante.
set role authenticated;
select set_config('request.jwt.claim.sub', '11111111-1111-4111-8111-111111111111', false);
select public.storage_test_assert(
  auth.uid() = '11111111-1111-4111-8111-111111111111'::uuid,
  'Storage test debe conservar la identidad de Auth'
);
select public.storage_test_assert(
  public.has_restaurant_role('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa'::uuid, array['owner','admin','manager']),
  'El usuario A debe tener rol de owner en el restaurante A'
);
select public.storage_test_assert(
  'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa/logos/logo.webp'
    ~ '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}/(logos|products|categories)/[A-Za-z0-9][A-Za-z0-9._-]{0,119} (bucket_id, name, metadata)
values (
  'restaurant-public',
  'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa/logos/logo.webp',
  '{"mimetype":"image/webp","size":1024}'::jsonb
);
select public.storage_test_assert(
  (select count(*) = 1 from storage.objects
   where bucket_id = 'restaurant-public'
     and name = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa/logos/logo.webp'),
  'Owner debe poder subir a su propia carpeta'
);

-- Owner A no puede subir a C, donde no tiene membresía.
select public.storage_test_expect_sqlstate(
  $sql$insert into storage.objects (bucket_id, name)
       values ('restaurant-public', 'cccccccc-cccc-4ccc-8ccc-cccccccccccc/products/other.webp')$sql$,
  '42501'
);

-- Rutas mal formadas y categorías no permitidas deben ser rechazadas.
select public.storage_test_expect_sqlstate(
  $sql$insert into storage.objects (bucket_id, name)
       values ('restaurant-public', 'not-a-uuid/products/bad.webp')$sql$,
  '42501'
);
select public.storage_test_expect_sqlstate(
  $sql$insert into storage.objects (bucket_id, name)
       values ('restaurant-public', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa/private/bad.webp')$sql$,
  '42501'
);
select public.storage_test_expect_sqlstate(
  $sql$insert into storage.objects (bucket_id, name)
       values ('restaurant-public', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa/products/../escape.webp')$sql$,
  '42501'
);
select public.storage_test_expect_sqlstate(
  $sql$insert into storage.objects (bucket_id, name)
       values ('other-bucket', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa/products/bad.webp')$sql$,
  '42503'
);

-- UPDATE permite sustituir metadatos en el mismo tenant, pero no mover el objeto a C.
update storage.objects
set metadata = '{"mimetype":"image/webp","size":2048}'::jsonb
where bucket_id = 'restaurant-public'
  and name = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa/logos/logo.webp';
select public.storage_test_assert(
  (select metadata->>'size' = '2048' from storage.objects
   where bucket_id = 'restaurant-public'
     and name = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa/logos/logo.webp'),
  'Owner puede reemplazar metadatos de su objeto'
);
select public.storage_test_expect_sqlstate(
  $sql$update storage.objects
       set name = 'cccccccc-cccc-4ccc-8ccc-cccccccccccc/products/moved.webp'
       where bucket_id = 'restaurant-public'
         and name = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa/logos/logo.webp'$sql$,
  '42501'
);

-- Empleado A no puede listar ni borrar objetos del restaurante.
reset role;
set role authenticated;
select set_config('request.jwt.claim.sub', '33333333-3333-4333-8333-333333333333', false);
select public.storage_test_assert(
  (select count(*) = 0 from storage.objects
   where bucket_id = 'restaurant-public'
     and name = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa/logos/logo.webp'),
  'Employee no puede listar archivos del tenant'
);
select public.storage_test_expect_sqlstate(
  $sql$insert into storage.objects (bucket_id, name)
       values ('restaurant-public', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa/products/employee.webp')$sql$,
  '42501'
);
delete from storage.objects
where bucket_id = 'restaurant-public'
  and name = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa/logos/logo.webp';
select public.storage_test_assert(
  (select count(*) = 1 from storage.objects
   where bucket_id = 'restaurant-public'
     and name = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa/logos/logo.webp'),
  'Employee no puede borrar archivos del restaurante'
);

-- Manager C puede administrar imágenes de C, no de A.
insert into storage.objects (bucket_id, name, metadata)
values (
  'restaurant-public',
  'cccccccc-cccc-4ccc-8ccc-cccccccccccc/products/manager.webp',
  '{"mimetype":"image/png","size":512}'::jsonb
);
select public.storage_test_assert(
  (select count(*) = 1 from storage.objects
   where bucket_id = 'restaurant-public'
     and name = 'cccccccc-cccc-4ccc-8ccc-cccccccccccc/products/manager.webp'),
  'Manager puede subir imágenes a su propio restaurante'
);
select public.storage_test_expect_sqlstate(
  $sql$insert into storage.objects (bucket_id, name)
       values ('restaurant-public', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa/products/manager-cross.webp')$sql$,
  '42501'
);
update storage.objects
set metadata = '{"mimetype":"image/png","size":1024}'::jsonb
where bucket_id = 'restaurant-public'
  and name = 'cccccccc-cccc-4ccc-8ccc-cccccccccccc/products/manager.webp';
delete from storage.objects
where bucket_id = 'restaurant-public'
  and name = 'cccccccc-cccc-4ccc-8ccc-cccccccccccc/products/manager.webp';

-- Un visitante anónimo no puede escribir ni listar objetos mediante SQL.
reset role;
set role anon;
select public.storage_test_expect_sqlstate(
  $sql$insert into storage.objects (bucket_id, name)
       values ('restaurant-public', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa/products/anon.webp')$sql$,
  '42501'
);
select public.storage_test_expect_sqlstate(
  'select * from storage.objects',
  '42501'
);
reset role;

-- El owner A finalmente puede borrar el objeto de su restaurante.
set role authenticated;
select set_config('request.jwt.claim.sub', '11111111-1111-4111-8111-111111111111', false);
delete from storage.objects
where bucket_id = 'restaurant-public'
  and name = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa/logos/logo.webp';
select public.storage_test_assert(
  (select count(*) = 0 from storage.objects
   where bucket_id = 'restaurant-public'
     and name = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa/logos/logo.webp'),
  'Owner puede borrar objeto de su restaurante'
);
reset role;

select 'PostgreSQL Storage policy integration checks passed' as result;
,
  'La ruta de imagen de prueba debe cumplir el patrón permitido'
);
select public.storage_test_assert(
  'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa/logos/logo.webp' !~ '\\.\\.',
  'La ruta válida no debe contener secuencias de dos puntos'
);
insert into storage.objects (bucket_id, name, metadata)
values (
  'restaurant-public',
  'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa/logos/logo.webp',
  '{"mimetype":"image/webp","size":1024}'::jsonb
);
select public.storage_test_assert(
  (select count(*) = 1 from storage.objects
   where bucket_id = 'restaurant-public'
     and name = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa/logos/logo.webp'),
  'Owner debe poder subir a su propia carpeta'
);

-- Owner A no puede subir a C, donde no tiene membresía.
select public.storage_test_expect_sqlstate(
  $sql$insert into storage.objects (bucket_id, name)
       values ('restaurant-public', 'cccccccc-cccc-4ccc-8ccc-cccccccccccc/products/other.webp')$sql$,
  '42501'
);

-- Rutas mal formadas y categorías no permitidas deben ser rechazadas.
select public.storage_test_expect_sqlstate(
  $sql$insert into storage.objects (bucket_id, name)
       values ('restaurant-public', 'not-a-uuid/products/bad.webp')$sql$,
  '42501'
);
select public.storage_test_expect_sqlstate(
  $sql$insert into storage.objects (bucket_id, name)
       values ('restaurant-public', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa/private/bad.webp')$sql$,
  '42501'
);
select public.storage_test_expect_sqlstate(
  $sql$insert into storage.objects (bucket_id, name)
       values ('restaurant-public', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa/products/../escape.webp')$sql$,
  '42501'
);
select public.storage_test_expect_sqlstate(
  $sql$insert into storage.objects (bucket_id, name)
       values ('other-bucket', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa/products/bad.webp')$sql$,
  '42503'
);

-- UPDATE permite sustituir metadatos en el mismo tenant, pero no mover el objeto a C.
update storage.objects
set metadata = '{"mimetype":"image/webp","size":2048}'::jsonb
where bucket_id = 'restaurant-public'
  and name = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa/logos/logo.webp';
select public.storage_test_assert(
  (select metadata->>'size' = '2048' from storage.objects
   where bucket_id = 'restaurant-public'
     and name = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa/logos/logo.webp'),
  'Owner puede reemplazar metadatos de su objeto'
);
select public.storage_test_expect_sqlstate(
  $sql$update storage.objects
       set name = 'cccccccc-cccc-4ccc-8ccc-cccccccccccc/products/moved.webp'
       where bucket_id = 'restaurant-public'
         and name = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa/logos/logo.webp'$sql$,
  '42501'
);

-- Empleado A no puede listar ni borrar objetos del restaurante.
reset role;
set role authenticated;
select set_config('request.jwt.claim.sub', '33333333-3333-4333-8333-333333333333', false);
select public.storage_test_assert(
  (select count(*) = 0 from storage.objects
   where bucket_id = 'restaurant-public'
     and name = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa/logos/logo.webp'),
  'Employee no puede listar archivos del tenant'
);
select public.storage_test_expect_sqlstate(
  $sql$insert into storage.objects (bucket_id, name)
       values ('restaurant-public', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa/products/employee.webp')$sql$,
  '42501'
);
delete from storage.objects
where bucket_id = 'restaurant-public'
  and name = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa/logos/logo.webp';
select public.storage_test_assert(
  (select count(*) = 1 from storage.objects
   where bucket_id = 'restaurant-public'
     and name = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa/logos/logo.webp'),
  'Employee no puede borrar archivos del restaurante'
);

-- Manager C puede administrar imágenes de C, no de A.
insert into storage.objects (bucket_id, name, metadata)
values (
  'restaurant-public',
  'cccccccc-cccc-4ccc-8ccc-cccccccccccc/products/manager.webp',
  '{"mimetype":"image/png","size":512}'::jsonb
);
select public.storage_test_assert(
  (select count(*) = 1 from storage.objects
   where bucket_id = 'restaurant-public'
     and name = 'cccccccc-cccc-4ccc-8ccc-cccccccccccc/products/manager.webp'),
  'Manager puede subir imágenes a su propio restaurante'
);
select public.storage_test_expect_sqlstate(
  $sql$insert into storage.objects (bucket_id, name)
       values ('restaurant-public', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa/products/manager-cross.webp')$sql$,
  '42501'
);
update storage.objects
set metadata = '{"mimetype":"image/png","size":1024}'::jsonb
where bucket_id = 'restaurant-public'
  and name = 'cccccccc-cccc-4ccc-8ccc-cccccccccccc/products/manager.webp';
delete from storage.objects
where bucket_id = 'restaurant-public'
  and name = 'cccccccc-cccc-4ccc-8ccc-cccccccccccc/products/manager.webp';

-- Un visitante anónimo no puede escribir ni listar objetos mediante SQL.
reset role;
set role anon;
select public.storage_test_expect_sqlstate(
  $sql$insert into storage.objects (bucket_id, name)
       values ('restaurant-public', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa/products/anon.webp')$sql$,
  '42501'
);
select public.storage_test_expect_sqlstate(
  'select * from storage.objects',
  '42501'
);
reset role;

-- El owner A finalmente puede borrar el objeto de su restaurante.
set role authenticated;
select set_config('request.jwt.claim.sub', '11111111-1111-4111-8111-111111111111', false);
delete from storage.objects
where bucket_id = 'restaurant-public'
  and name = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa/logos/logo.webp';
select public.storage_test_assert(
  (select count(*) = 0 from storage.objects
   where bucket_id = 'restaurant-public'
     and name = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa/logos/logo.webp'),
  'Owner puede borrar objeto de su restaurante'
);
reset role;

select 'PostgreSQL Storage policy integration checks passed' as result;
