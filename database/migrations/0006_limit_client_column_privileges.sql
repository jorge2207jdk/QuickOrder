-- QuickOrder: reducir exposición de columnas en el acceso directo de clientes.
-- Las policies RLS filtran filas; esta migración también limita columnas.
-- Las columnas internas no deben quedar expuestas por SELECT *.

revoke all privileges on table
  public.restaurants,
  public.restaurant_members,
  public.categories,
  public.products
from anon, authenticated;

-- Catálogo y perfil público: solo campos necesarios para la tienda.
grant select (
  id,
  name,
  slug,
  description,
  logo_path,
  timezone,
  is_published
) on public.restaurants to anon, authenticated;

grant select (
  id,
  restaurant_id,
  name,
  description,
  sort_order,
  is_active
) on public.categories to anon, authenticated;

grant select (
  id,
  restaurant_id,
  category_id,
  name,
  description,
  price,
  image_path,
  is_available,
  is_active,
  sort_order
) on public.products to anon, authenticated;

-- El equipo puede leer sus propias membresías y el listado de su tenant,
-- limitado por las policies RLS de 0001 y 0003.
grant select on public.restaurant_members to authenticated;

-- Categorías: no se permite cambiar id, restaurant_id ni timestamps.
grant insert (
  restaurant_id,
  name,
  description,
  sort_order,
  is_active
) on public.categories to authenticated;

grant update (
  name,
  description,
  sort_order,
  is_active
) on public.categories to authenticated;

grant delete on public.categories to authenticated;

-- Productos: restaurant_id e id son inmutables; timestamps los gestiona el trigger.
grant insert (
  restaurant_id,
  category_id,
  name,
  description,
  price,
  sku,
  image_path,
  is_available,
  is_active,
  sort_order
) on public.products to authenticated;

grant update (
  category_id,
  name,
  description,
  price,
  sku,
  image_path,
  is_available,
  is_active,
  sort_order
) on public.products to authenticated;

grant delete on public.products to authenticated;

comment on table public.products is
  'Los roles cliente solo pueden leer columnas públicas; SKU y timestamps quedan fuera de los grants SELECT.';
