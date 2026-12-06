-- Pruebas de integración SQL para PostgreSQL CI.
-- Ejecutar después de postgres_test_bootstrap.sql y migraciones 0001/0002.
\set ON_ERROR_STOP on

create or replace function public.test_assert(condition boolean, failure_message text)
returns void
language plpgsql
as $function$
begin
  if condition is distinct from true then
    raise exception 'Assertion failed: %', failure_message;
  end if;
end;
$function$;

create or replace function public.test_expect_sqlstate(statement text, expected_state text)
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

-- Auditar las funciones SECURITY DEFINER: propietario de confianza,
-- search_path vacío y EXECUTE limitado a authenticated.
do $audit$
declare
  fn record;
  expected_functions text[] := array[
    'is_restaurant_member(uuid)',
    'has_restaurant_role(uuid,text[])',
    'create_restaurant_with_owner(text,text,text,text)'
  ];
begin
  for fn in
    select
      p.oid,
      p.oid::regprocedure::text as signature,
      p.prosecdef,
      p.proconfig,
      owner_role.rolsuper,
      owner_role.rolbypassrls
    from pg_proc p
    join pg_namespace n on n.oid = p.pronamespace
    join pg_roles owner_role on owner_role.oid = p.proowner
    where n.nspname = 'public'
      and p.oid::regprocedure::text = any(expected_functions)
  loop
    if not fn.prosecdef then
      raise exception 'Function % must be SECURITY DEFINER', fn.signature;
    end if;
    if not (fn.rolsuper or fn.rolbypassrls) then
      raise exception 'Function % owner is not a trusted database role', fn.signature;
    end if;
    if not coalesce(fn.proconfig @> array['search_path=""'], false) then
      raise exception 'Function % must have an empty search_path', fn.signature;
    end if;
    if has_function_privilege('anon', fn.oid, 'EXECUTE') then
      raise exception 'anon must not execute %', fn.signature;
    end if;
    if not has_function_privilege('authenticated', fn.oid, 'EXECUTE') then
      raise exception 'authenticated must execute %', fn.signature;
    end if;
  end loop;

  if (
    select count(*)
    from pg_proc p
    join pg_namespace n on n.oid = p.pronamespace
    where n.nspname = 'public'
      and p.oid::regprocedure::text = any(expected_functions)
  ) <> cardinality(expected_functions) then
    raise exception 'One or more expected SECURITY DEFINER functions are missing';
  end if;
end;
$audit$;

insert into auth.users (id) values
  ('11111111-1111-4111-8111-111111111111'),
  ('22222222-2222-4222-8222-222222222222'),
  ('33333333-3333-4333-8333-333333333333');

-- El usuario A crea dos restaurantes y queda como owner de ambos.
set role authenticated;
select set_config('request.jwt.claim.sub', '11111111-1111-4111-8111-111111111111', false);
select public.create_restaurant_with_owner('Restaurante A', 'restaurante-a') as restaurant_a_id \gset
select public.create_restaurant_with_owner('Restaurante B', 'restaurante-b') as restaurant_b_id \gset
reset role;

-- El usuario B crea un tercer restaurante, aislado del usuario A.
set role authenticated;
select set_config('request.jwt.claim.sub', '22222222-2222-4222-8222-222222222222', false);
select public.create_restaurant_with_owner('Restaurante C', 'restaurante-c') as restaurant_c_id \gset
reset role;

-- Crear empleado, encargado y catálogo de prueba como administrador de la base de datos.
insert into public.restaurant_members (restaurant_id, user_id, role, is_active)
values (
  :'restaurant_a_id'::uuid,
  '33333333-3333-4333-8333-333333333333',
  'employee',
  true
);

insert into public.restaurant_members (restaurant_id, user_id, role, is_active)
values (
  :'restaurant_c_id'::uuid,
  '33333333-3333-4333-8333-333333333333',
  'manager',
  true
);

insert into public.categories (id, restaurant_id, name)
values
  ('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa', :'restaurant_a_id'::uuid, 'Categoría A'),
  ('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb', :'restaurant_b_id'::uuid, 'Categoría B'),
  ('cccccccc-cccc-4ccc-8ccc-cccccccccccc', :'restaurant_c_id'::uuid, 'Categoría C');

insert into public.products (id, restaurant_id, category_id, name, price, is_active)
values
  ('aaaaaaaa-0000-4000-8000-000000000001', :'restaurant_a_id'::uuid, 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa', 'Producto público A', 10, true),
  ('aaaaaaaa-0000-4000-8000-000000000002', :'restaurant_a_id'::uuid, 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa', 'Producto oculto A', 12, false),
  ('cccccccc-0000-4000-8000-000000000001', :'restaurant_c_id'::uuid, 'cccccccc-cccc-4ccc-8ccc-cccccccccccc', 'Producto privado C', 15, true);

update public.restaurants set is_published = true where id = :'restaurant_a_id'::uuid;

-- A solo ve sus dos restaurantes y no ve el restaurante privado de B.
set role authenticated;
select set_config('request.jwt.claim.sub', '11111111-1111-4111-8111-111111111111', false);
select public.test_assert(
  (select count(*) = 2 from public.restaurants where id in (:'restaurant_a_id'::uuid, :'restaurant_b_id'::uuid)),
  'Owner A debe ver sus dos restaurantes'
);
select public.test_assert(
  (select count(*) = 0 from public.restaurants where id = :'restaurant_c_id'::uuid),
  'Owner A no debe ver el restaurante privado de B'
);
select public.test_assert(
  (select count(*) = 0 from public.products where restaurant_id = :'restaurant_c_id'::uuid),
  'Owner A no debe ver productos privados de B'
);
select public.test_assert(
  (select count(*) = 2 from public.restaurant_members where restaurant_id = :'restaurant_a_id'::uuid),
  'Owner A puede listar el equipo de su restaurante'
);
select public.test_assert(
  (select count(*) = 1 from public.restaurant_members where restaurant_id = :'restaurant_b_id'::uuid),
  'Owner A puede listar miembros de su segundo restaurante'
);
select public.test_assert(
  (select count(*) = 0 from public.restaurant_members where restaurant_id = :'restaurant_c_id'::uuid),
  'Owner A no puede listar miembros de un restaurante ajeno'
);
select public.test_expect_sqlstate(
  'select created_by from public.restaurants',
  '42501'
);
select public.test_expect_sqlstate(
  'select sku from public.products',
  '42501'
);
select public.test_expect_sqlstate(
  'select created_at from public.products',
  '42501'
);

-- Un empleado puede leer el catálogo interno, pero no modificarlo.
reset role;
set role authenticated;
select set_config('request.jwt.claim.sub', '33333333-3333-4333-8333-333333333333', false);
select public.test_assert(
  (select count(*) = 1 from public.categories where id = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa'),
  'Empleado activo debe leer el catálogo de su restaurante'
);
select public.test_assert(
  (select count(*) = 1 from public.restaurant_members where restaurant_id = :'restaurant_a_id'::uuid),
  'Employee solo puede ver su propia membresía dentro de A'
);
select public.test_assert(
  (select count(*) = 2 from public.restaurant_members where restaurant_id = :'restaurant_c_id'::uuid),
  'Manager puede listar el equipo de su propio restaurante C'
);
select public.test_assert(
  (select count(*) = 0 from public.restaurant_members where restaurant_id = :'restaurant_b_id'::uuid),
  'Manager no puede listar miembros de un restaurante ajeno B'
);
insert into public.categories (restaurant_id, name)
values (:'restaurant_c_id'::uuid, 'Categoría creada por manager');
update public.products
set price = 16
where id = 'cccccccc-0000-4000-8000-000000000001';
select public.test_assert(
  (select count(*) = 1 from public.categories
   where restaurant_id = :'restaurant_c_id'::uuid
     and name = 'Categoría creada por manager'),
  'Manager activo puede crear categorías en su restaurante'
);
select public.test_assert(
  (select price = 16 from public.products
   where id = 'cccccccc-0000-4000-8000-000000000001'),
  'Manager activo puede actualizar productos en su restaurante'
);
select public.test_expect_sqlstate(
  format('insert into public.categories (restaurant_id, name) values (%L::uuid, %L)', :'restaurant_a_id', 'Manager en tenant ajeno'),
  '42501'
);
select public.test_expect_sqlstate(
  format('insert into public.categories (restaurant_id, name) values (%L::uuid, %L)', :'restaurant_a_id', 'Categoría no permitida'),
  '42501'
);
reset role;

-- Una membresía desactivada debe perder acceso al catálogo inmediatamente.
reset role;
update public.restaurants
set is_published = false
where id = :'restaurant_a_id'::uuid;
update public.restaurant_members
set is_active = false
where restaurant_id = :'restaurant_a_id'::uuid
  and user_id = '33333333-3333-4333-8333-333333333333';
select public.test_assert(
  (select is_published = false from public.restaurants where id = :'restaurant_a_id'::uuid),
  'El restaurante A debe estar despublicado durante la prueba de revocación'
);
select public.test_assert(
  (select is_active = false from public.restaurant_members
   where restaurant_id = :'restaurant_a_id'::uuid
     and user_id = '33333333-3333-4333-8333-333333333333'),
  'La membresía de employee A debe estar desactivada en la base'
);
set role authenticated;
select set_config('request.jwt.claim.sub', '33333333-3333-4333-8333-333333333333', false);
select public.test_assert(
  public.is_restaurant_member(:'restaurant_a_id'::uuid) = false,
  'La función de membresía debe revocar acceso para employee inactivo'
);
select public.test_assert(
  (select count(*) = 0 from public.categories
   where id = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa'),
  'La membresía inactiva pierde lectura del catálogo de A'
);
select public.test_assert(
  (select count(*) = 2 from public.categories
   where restaurant_id = :'restaurant_c_id'::uuid),
  'El usuario conserva acceso al restaurante C donde sigue siendo manager'
);
select public.test_expect_sqlstate(
  format('insert into public.categories (restaurant_id, name) values (%L::uuid, %L)', :'restaurant_a_id', 'Membresía inactiva'),
  '42501'
);
reset role;
update public.restaurants
set is_published = true
where id = :'restaurant_a_id'::uuid;

-- Un usuario cliente no puede cambiar el tenant; el trigger también se comprueba
-- bajo el rol administrador de la base de datos para verificar la defensa adicional.
set role authenticated;
select set_config('request.jwt.claim.sub', '11111111-1111-4111-8111-111111111111', false);
select public.test_expect_sqlstate(
  format('update public.categories set restaurant_id = %L::uuid where id = %L::uuid', :'restaurant_b_id', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa'),
  '42501'
);
reset role;
select public.test_expect_sqlstate(
  format('update public.categories set restaurant_id = %L::uuid where id = %L::uuid', :'restaurant_b_id', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa'),
  '23514'
);
set role authenticated;
select set_config('request.jwt.claim.sub', '11111111-1111-4111-8111-111111111111', false);
select public.test_expect_sqlstate(
  format('select public.create_restaurant_with_owner(%L, %L)', 'Nombre inválido', 'Slug inválido!'),
  '22023'
);
select public.test_expect_sqlstate(
  format('select public.create_restaurant_with_owner(%L, %L, %L)', 'Nombre válido', 'nombre-valido', 'Zona/NoExiste'),
  '22023'
);
reset role;

-- Un visitante anónimo solo ve catálogo activo de restaurantes publicados.
set role anon;
select public.test_assert(
  (select count(*) = 1 from public.products where restaurant_id = :'restaurant_a_id'::uuid),
  'Visitante debe ver solo el producto activo del restaurante publicado'
);
select public.test_assert(
  (select count(*) = 0 from public.products where restaurant_id = :'restaurant_c_id'::uuid),
  'Visitante no debe ver catálogo de restaurante no publicado'
);
select public.test_expect_sqlstate(
  'select * from public.restaurant_members',
  '42501'
);
reset role;

-- La RPC no puede ejecutarse sin identidad autenticada.
set role authenticated;
select set_config('request.jwt.claim.sub', '', false);
select public.test_expect_sqlstate(
  format('select public.create_restaurant_with_owner(%L, %L)', 'Sin usuario', 'sin-usuario'),
  '28000'
);
reset role;

-- La FK compuesta impide asignar a B una categoría perteneciente a A.
select public.test_expect_sqlstate(
  format(
    'insert into public.products (restaurant_id, category_id, name, price) values (%L::uuid, %L::uuid, %L, 9)',
    :'restaurant_b_id',
    'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa',
    'Producto con categoría cruzada'
  ),
  '23503'
);

select 'PostgreSQL SQL/RLS integration checks passed' as result;
