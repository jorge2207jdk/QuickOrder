-- QuickOrder: policies de acceso al bucket público de imágenes.
-- Migración 0004. El bucket se crea/configura desde Supabase Storage Dashboard/API.
-- No modificar storage.buckets ni storage.objects directamente mediante SQL.

do $precondition$
begin
  if not exists (
    select 1
    from storage.buckets
    where id = 'restaurant-public'
      and public = true
      and file_size_limit = 5242880
      and allowed_mime_types = array['image/jpeg', 'image/png', 'image/webp']::text[]
  ) then
    raise exception
      'Create bucket restaurant-public in Supabase Storage first (public, 5 MiB, JPEG/PNG/WebP)';
  end if;
end;
$precondition$;

-- Un bucket público permite descargar objetos por su URL pública.
-- La lectura/listado autenticado se reserva a responsables del tenant.
drop policy if exists quickorder_restaurant_images_manager_read on storage.objects;
create policy quickorder_restaurant_images_manager_read
on storage.objects
for select
to authenticated
using (
  bucket_id = 'restaurant-public'
  and name ~ '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}/(logos|products|categories)/[A-Za-z0-9][A-Za-z0-9._-]{0,119}$'
  and name !~ '\.\.'
  and public.has_restaurant_role(
    case
      when split_part(name, '/', 1) ~ '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
      then split_part(name, '/', 1)::uuid
      else null
    end,
    array['owner', 'admin', 'manager']
  )
);

drop policy if exists quickorder_restaurant_images_manager_insert on storage.objects;
create policy quickorder_restaurant_images_manager_insert
on storage.objects
for insert
to authenticated
with check (
  bucket_id = 'restaurant-public'
  and name ~ '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}/(logos|products|categories)/[A-Za-z0-9][A-Za-z0-9._-]{0,119}$'
  and name !~ '\.\.'
  and public.has_restaurant_role(
    case
      when split_part(name, '/', 1) ~ '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
      then split_part(name, '/', 1)::uuid
      else null
    end,
    array['owner', 'admin', 'manager']
  )
);

drop policy if exists quickorder_restaurant_images_manager_update on storage.objects;
create policy quickorder_restaurant_images_manager_update
on storage.objects
for update
to authenticated
using (
  bucket_id = 'restaurant-public'
  and name ~ '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}/(logos|products|categories)/[A-Za-z0-9][A-Za-z0-9._-]{0,119}$'
  and name !~ '\.\.'
  and public.has_restaurant_role(
    case
      when split_part(name, '/', 1) ~ '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
      then split_part(name, '/', 1)::uuid
      else null
    end,
    array['owner', 'admin', 'manager']
  )
)
with check (
  bucket_id = 'restaurant-public'
  and name ~ '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}/(logos|products|categories)/[A-Za-z0-9][A-Za-z0-9._-]{0,119}$'
  and name !~ '\.\.'
  and public.has_restaurant_role(
    case
      when split_part(name, '/', 1) ~ '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
      then split_part(name, '/', 1)::uuid
      else null
    end,
    array['owner', 'admin', 'manager']
  )
);

drop policy if exists quickorder_restaurant_images_manager_delete on storage.objects;
create policy quickorder_restaurant_images_manager_delete
on storage.objects
for delete
to authenticated
using (
  bucket_id = 'restaurant-public'
  and name ~ '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}/(logos|products|categories)/[A-Za-z0-9][A-Za-z0-9._-]{0,119}$'
  and name !~ '\.\.'
  and public.has_restaurant_role(
    case
      when split_part(name, '/', 1) ~ '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
      then split_part(name, '/', 1)::uuid
      else null
    end,
    array['owner', 'admin', 'manager']
  )
);

comment on policy quickorder_restaurant_images_manager_read on storage.objects
  is 'Permite a responsables autenticados listar imágenes del bucket público solo de sus restaurantes.';
comment on policy quickorder_restaurant_images_manager_insert on storage.objects
  is 'Solo owner/admin/manager activos pueden subir imágenes a la carpeta de su restaurante.';
comment on policy quickorder_restaurant_images_manager_update on storage.objects
  is 'Solo owner/admin/manager activos pueden reemplazar objetos sin moverlos a otro tenant.';
comment on policy quickorder_restaurant_images_manager_delete on storage.objects
  is 'Solo owner/admin/manager activos pueden borrar imágenes de su restaurante.';

-- La lectura anónima del contenido se realiza mediante la URL pública del bucket.
-- No se concede acceso SQL SELECT anónimo ni listado anónimo de objetos.
