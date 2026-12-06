-- Pruebas de auditoría: escritura por triggers y lectura limitada a owner/admin.
\set ON_ERROR_STOP on

create or replace function public.audit_test_assert(condition boolean, failure_message text)
returns void
language plpgsql
as $function$
begin
  if condition is distinct from true then
    raise exception 'Audit assertion failed: %', failure_message;
  end if;
end;
$function$;

create or replace function public.audit_test_expect_sqlstate(statement text, expected_state text)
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

select public.audit_test_assert(
  (select relrowsecurity from pg_class where oid = 'public.audit_logs'::regclass),
  'RLS debe estar habilitado en audit_logs'
);
select public.audit_test_assert(
  not has_table_privilege('anon', 'public.audit_logs', 'SELECT'),
  'anon no debe leer audit_logs'
);
select public.audit_test_assert(
  has_table_privilege('authenticated', 'public.audit_logs', 'SELECT')
    and not has_table_privilege('authenticated', 'public.audit_logs', 'INSERT')
    and not has_table_privilege('authenticated', 'public.audit_logs', 'UPDATE')
    and not has_table_privilege('authenticated', 'public.audit_logs', 'DELETE'),
  'authenticated solo debe tener SELECT directo sobre audit_logs'
);
select public.audit_test_assert(
  not has_function_privilege('authenticated', 'public.write_audit_log()', 'EXECUTE')
    and not has_function_privilege('anon', 'public.write_audit_log()', 'EXECUTE'),
  'La función trigger no debe ser invocable directamente por roles cliente'
);
select public.audit_test_assert(
  (select p.prosecdef
      and coalesce(p.proconfig @> array['search_path=""'], false)
      and (owner_role.rolsuper or owner_role.rolbypassrls)
   from pg_proc p
   join pg_roles owner_role on owner_role.oid = p.proowner
   where p.oid = 'public.write_audit_log()'::regprocedure),
  'La función trigger debe ser SECURITY DEFINER, tener search_path vacío y propietario de confianza'
);
select public.audit_test_assert(
  (select count(*) = 4
   from pg_trigger
   where not tgisinternal
     and tgname in (
       'restaurants_audit_log',
       'restaurant_members_audit_log',
       'categories_audit_log',
       'products_audit_log'
     )),
  'Deben existir triggers de auditoría en las cuatro tablas'
);

-- El owner A puede consultar su historial y no ve el del restaurante C.
set role authenticated;
select set_config('request.jwt.claim.sub', '11111111-1111-4111-8111-111111111111', false);
select public.audit_test_assert(
  (select count(*) > 0 from public.audit_logs
   where restaurant_id = (select id from public.restaurants where slug = 'restaurante-a')),
  'Owner A debe consultar eventos de su restaurante'
);
select public.audit_test_assert(
  (select count(*) = 0 from public.audit_logs
   where restaurant_id = (select id from public.restaurants where slug = 'restaurante-c')),
  'Owner A no debe consultar eventos de C'
);
select public.audit_test_assert(
  (select count(*) > 0
   from public.audit_logs
   where restaurant_id = (select id from public.restaurants where slug = 'restaurante-a')
     and actor_user_id = '11111111-1111-4111-8111-111111111111'
     and entity_type = 'restaurant'
     and action = 'INSERT'),
  'La creación del restaurante debe guardar el actor autenticado'
);
select public.audit_test_expect_sqlstate(
  format(
    'insert into public.audit_logs (restaurant_id, action, entity_type, entity_id) values (%L::uuid, %L, %L, %L::uuid)',
    (select id from public.restaurants where slug = 'restaurante-a'),
    'INSERT',
    'product',
    'aaaaaaaa-0000-4000-8000-000000000099'
  ),
  '42501'
);
reset role;

-- Employee no puede leer auditoría.
set role authenticated;
select set_config('request.jwt.claim.sub', '33333333-3333-4333-8333-333333333333', false);
select public.audit_test_assert(
  (select count(*) = 0 from public.audit_logs
   where restaurant_id = (select id from public.restaurants where slug = 'restaurante-a')),
  'Employee no debe consultar auditoría'
);
select public.audit_test_assert(
  (select count(*) = 0 from public.audit_logs
   where restaurant_id = (select id from public.restaurants where slug = 'restaurante-c')),
  'Employee/manager no debe consultar auditoría sin rol owner/admin'
);
reset role;

select 'PostgreSQL audit log integration checks passed' as result;
