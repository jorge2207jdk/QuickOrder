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

-- Crear empleado y catálogo de prueba como administrador de la base de datos.
insert into public.restaurant_members (restaurant_id, user_id, role, is_active)
values (
  :'restaurant_a_id'::uuid,
  '33333333-3333-4333-8333-333333333333',
  'employee',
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

-- Un empleado puede leer el catálogo interno, pero no modificarlo.
reset role;
set role authenticated;
select set_config('request.jwt.claim.sub', '33333333-3333-4333-8333-333333333333', false);
select public.test_assert(
  (select count(*) = 1 from public.categories where id = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa'),
  'Empleado activo debe leer el catálogo de su restaurante'
);
select public.test_expect_sqlstate(
  format('insert into public.categories (restaurant_id, name) values (%L::uuid, %L)', :'restaurant_a_id', 'Categoría no permitida'),
  '42501'
);
reset role;

-- Un usuario owner de ambos restaurantes tampoco puede mover una categoría entre tenants.
set role authenticated;
select set_config('request.jwt.claim.sub', '11111111-1111-4111-8111-111111111111', false);
select public.test_expect_sqlstate(
  format('update public.categories set restaurant_id = %L::uuid where id = %L::uuid', :'restaurant_b_id', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa'),
  '23514'
);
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
