-- QuickOrder: auditoría de configuración SQL/RLS
-- Consultas de solo lectura. Ejecutar en el SQL Editor de Supabase
-- DESPUÉS de aplicar las migraciones en un entorno de PRUEBAS.
-- No crea usuarios ni datos y no reemplaza pruebas con sesiones reales.

-- 1) Estado RLS de las cuatro tablas.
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

-- 2) Policies instaladas.
select
  schemaname, tablename, policyname, permissive, roles, cmd, qual, with_check
from pg_policies
where schemaname = 'public'
  and tablename in ('restaurants', 'restaurant_members', 'categories', 'products')
order by tablename, policyname;

-- 3) Privilegios SQL efectivos de los roles cliente.
select
  grantee, table_name, privilege_type
from information_schema.role_table_grants
where table_schema = 'public'
  and table_name in ('restaurants', 'restaurant_members', 'categories', 'products')
  and grantee in ('anon', 'authenticated')
order by grantee, table_name, privilege_type;

-- 4) Propietario, SECURITY DEFINER, search_path y ACL de funciones.
select
  p.proname as function_name,
  pg_get_userbyid(p.proowner) as function_owner,
  owner_role.rolsuper as owner_is_superuser,
  owner_role.rolbypassrls as owner_bypasses_rls,
  p.prosecdef as security_definer,
  p.proconfig as function_settings,
  p.proacl as function_acl
from pg_proc p
join pg_namespace n on n.oid = p.pronamespace
join pg_roles owner_role on owner_role.oid = p.proowner
where n.nspname = 'public'
  and p.proname in (
    'is_restaurant_member',
    'has_restaurant_role',
    'prevent_restaurant_id_change',
    'set_updated_at',
    'create_restaurant_with_owner',
    'write_audit_log'
  )
order by p.proname;

-- 5) Privilegios EXECUTE efectivos para anon y authenticated.
select
  roles.rolname as checked_role,
  p.oid::regprocedure as function_signature,
  has_function_privilege(roles.oid, p.oid, 'EXECUTE') as can_execute
from pg_roles roles
cross join pg_proc p
join pg_namespace n on n.oid = p.pronamespace
where n.nspname = 'public'
  and roles.rolname in ('anon', 'authenticated')
  and p.proname in (
    'is_restaurant_member',
    'has_restaurant_role',
    'create_restaurant_with_owner',
    'write_audit_log'
  )
order by roles.rolname, function_signature;

-- 6) Triggers de updated_at e inmutabilidad del tenant.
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

-- 7) FK compuestas y demás restricciones de products.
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
-- - Las cuatro tablas deben mostrar rls_enabled = true.
-- - anon no debe tener privilegios sobre restaurant_members.
-- - authenticated no debe tener INSERT/UPDATE/DELETE en restaurants ni restaurant_members.
-- - anon no debe ejecutar helpers ni la RPC; authenticated sí debe ejecutar los helpers y la RPC.
-- - Las funciones SECURITY DEFINER deben pertenecer a un rol de confianza,
--   usar search_path vacío y no conceder EXECUTE a PUBLIC/anon.
-- - Deben existir los triggers de inmutabilidad y la FK compuesta de products.
-- Si algún resultado no coincide, detener la integración y revisar.

-- 8) Bucket público, límites y tipos permitidos.
select
  id,
  name,
  public,
  file_size_limit,
  allowed_mime_types
from storage.buckets
where id = 'restaurant-public';

-- 9) Policies de Storage y estado RLS.
select
  schemaname,
  tablename,
  policyname,
  roles,
  cmd,
  qual,
  with_check
from pg_policies
where schemaname = 'storage'
  and tablename = 'objects'
  and policyname like 'quickorder_restaurant_images_%'
order by policyname;

select
  c.relrowsecurity as storage_objects_rls_enabled,
  c.relforcerowsecurity as storage_objects_rls_forced
from pg_class c
join pg_namespace n on n.oid = c.relnamespace
where n.nspname = 'storage'
  and c.relname = 'objects';

-- 10) Auditoría append-only y permisos.
select
  c.relrowsecurity as audit_logs_rls_enabled,
  c.relforcerowsecurity as audit_logs_rls_forced,
  has_table_privilege('anon', 'public.audit_logs', 'SELECT') as anon_can_read,
  has_table_privilege('authenticated', 'public.audit_logs', 'SELECT') as authenticated_can_read,
  has_table_privilege('authenticated', 'public.audit_logs', 'INSERT') as authenticated_can_insert,
  has_table_privilege('authenticated', 'public.audit_logs', 'UPDATE') as authenticated_can_update,
  has_table_privilege('authenticated', 'public.audit_logs', 'DELETE') as authenticated_can_delete
from pg_class c
where c.oid = 'public.audit_logs'::regclass;

select
  event_object_table as table_name,
  trigger_name,
  event_manipulation,
  action_timing
from information_schema.triggers
where trigger_schema = 'public'
  and trigger_name in (
    'restaurants_audit_log',
    'restaurant_members_audit_log',
    'categories_audit_log',
    'products_audit_log'
  )
order by event_object_table, trigger_name;

-- Interpretación adicional:
-- - Storage debe mostrar el bucket público con 5 MiB y MIME JPEG/PNG/WebP.
-- - Las cuatro policies quickorder_restaurant_images_* deben existir.
-- - No debe existir listado anónimo SQL de storage.objects; la descarga pública
--   se realiza mediante las URLs del bucket público.
-- - audit_logs debe tener RLS y SELECT solo para authenticated, filtrado por owner/admin.
-- - authenticated no debe tener INSERT/UPDATE/DELETE directo sobre audit_logs.
-- - write_audit_log() no debe ser ejecutable directamente por anon/authenticated.

-- 11) Grants por columna: columnas internas no deben estar disponibles a clientes.
select
  table_name,
  column_name,
  grantee,
  privilege_type
from information_schema.column_privileges
where table_schema = 'public'
  and table_name in ('restaurants', 'categories', 'products')
  and grantee in ('anon', 'authenticated')
order by table_name, grantee, column_name, privilege_type;

-- Columnas que no deben tener SELECT para anon/authenticated.
select
  has_column_privilege('anon', 'public.restaurants', 'created_by', 'SELECT') as anon_reads_restaurant_creator,
  has_column_privilege('authenticated', 'public.restaurants', 'created_by', 'SELECT') as authenticated_reads_restaurant_creator,
  has_column_privilege('anon', 'public.products', 'sku', 'SELECT') as anon_reads_product_sku,
  has_column_privilege('authenticated', 'public.products', 'sku', 'SELECT') as authenticated_reads_product_sku,
  has_column_privilege('authenticated', 'public.products', 'created_at', 'SELECT') as authenticated_reads_product_created_at;
