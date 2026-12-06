-- QuickOrder: auditoría de configuración SQL/RLS
-- Consultas de solo lectura. Ejecutar en el SQL Editor del proyecto Supabase
-- DESPUÉS de aplicar la migración en un entorno de PRUEBAS.
-- Este archivo no crea usuarios ni datos y no reemplaza las pruebas con sesiones reales.

-- 1) Confirmar que RLS está habilitada en las cuatro tablas.
select
  n.nspname as schema_name,
  c.relname as table_name,
  c.relrowsecurity as rls_enabled,
  c.relforcerowsecurity as rls_forced
from pg_class c
join pg_namespace n on n.oid = c.relnamespace
where n.nspname = 'public'
  and c.relname in ('restaurants', 'restaurant_members', 'categories', 'products')
order by c.relname;

-- 2) Ver policies instaladas, roles destinatarios y expresiones.
select
  schemaname,
  tablename,
  policyname,
  permissive,
  roles,
  cmd,
  qual,
  with_check
from pg_policies
where schemaname = 'public'
  and tablename in ('restaurants', 'restaurant_members', 'categories', 'products')
order by tablename, policyname;

-- 3) Comprobar privilegios SQL efectivos concedidos a roles de cliente.
select
  grantee,
  table_name,
  privilege_type
from information_schema.role_table_grants
where table_schema = 'public'
  and table_name in ('restaurants', 'restaurant_members', 'categories', 'products')
  and grantee in ('anon', 'authenticated')
order by grantee, table_name, privilege_type;

-- 4) Revisar funciones helper: SECURITY DEFINER, propietario y search_path.
select
  p.proname as function_name,
  pg_get_userbyid(p.proowner) as function_owner,
  p.prosecdef as security_definer,
  p.proconfig as function_settings,
  p.proacl as function_acl
from pg_proc p
join pg_namespace n on n.oid = p.pronamespace
where n.nspname = 'public'
  and p.proname in (
    'is_restaurant_member',
    'has_restaurant_role',
    'prevent_restaurant_id_change',
    'set_updated_at',
    'create_restaurant_with_owner'
  )
order by p.proname;

-- 5) Confirmar privilegios EXECUTE efectivos de funciones sensibles.\nselect\n  roles.rolname as checked_role,\n  p.oid::regprocedure as function_signature,\n  has_function_privilege(roles.oid, p.oid, 'EXECUTE') as can_execute\nfrom pg_roles roles\ncross join pg_proc p\njoin pg_namespace n on n.oid = p.pronamespace\nwhere n.nspname = 'public'\n  and roles.rolname in ('anon', 'authenticated')\n  and p.proname in (\n    'is_restaurant_member',\n    'has_restaurant_role',\n    'create_restaurant_with_owner'\n  )\norder by roles.rolname, function_signature;\n\n-- 6) Confirmar triggers de updated_at y de inmutabilidad del tenant.
select
  event_object_table as table_name,
  trigger_name,
  event_manipulation,
  action_timing,
  action_statement
from information_schema.triggers
where trigger_schema = 'public'
  and event_object_table in ('restaurants', 'restaurant_members', 'categories', 'products')
order by event_object_table, trigger_name;

-- 7) Confirmar la FK compuesta que ata producto y categoría al mismo restaurante.
select
  con.conname as constraint_name,
  con.contype as constraint_type,
  pg_get_constraintdef(con.oid) as definition
from pg_constraint con
join pg_class rel on rel.oid = con.conrelid
join pg_namespace n on n.oid = rel.relnamespace
where n.nspname = 'public'
  and rel.relname = 'products'
order by con.conname;

-- Interpretación:
-- - Todas las cuatro tablas deben mostrar rls_enabled = true.
-- - Las policies deben coincidir con SECURITY_AND_RLS_REVIEW.md.
-- - anon no debe tener privilegios sobre restaurant_members.
-- - authenticated no debe tener INSERT/UPDATE/DELETE sobre restaurants ni restaurant_members.
-- - authenticated debe tener SELECT/INSERT/UPDATE/DELETE sobre categories/products;
--   RLS restringe las filas y los roles que pueden mutarlas.
-- - anon no debe ejecutar las funciones helper ni la RPC de alta; authenticated\n--   debe ejecutar las funciones helper y la RPC de alta.\n-- - La RPC de alta debe tener propietario de confianza y search_path vacío.
-- - Deben existir categories_restaurant_id_immutable y products_restaurant_id_immutable.
-- - La FK products_category_same_restaurant_fk debe mostrar ambas columnas.
-- Si algún resultado no coincide, detener la integración y revisar antes de continuar.
