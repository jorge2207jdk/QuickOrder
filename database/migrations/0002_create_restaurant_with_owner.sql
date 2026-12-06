-- QuickOrder: creación segura de restaurante + propietario inicial.
-- Migración 0002. Aplicar después de 0001 en un entorno de pruebas.
-- La llamada a esta función es una única transacción PostgreSQL:
-- si falla la membresía, también se revierte el restaurante.

create or replace function public.create_restaurant_with_owner(
  p_name text,
  p_slug text,
  p_timezone text default 'UTC',
  p_description text default null
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $function$
declare
  caller_id uuid;
  created_restaurant_id uuid;
begin
  caller_id := (select auth.uid());

  if caller_id is null then
    raise exception 'Authentication is required'
      using errcode = '28000';
  end if;

  insert into public.restaurants (
    name,
    slug,
    timezone,
    description,
    created_by
  )
  values (
    trim(p_name),
    lower(trim(p_slug)),
    coalesce(nullif(trim(p_timezone), ''), 'UTC'),
    nullif(trim(p_description), ''),
    caller_id
  )
  returning id into created_restaurant_id;

  insert into public.restaurant_members (
    restaurant_id,
    user_id,
    role,
    is_active
  )
  values (
    created_restaurant_id,
    caller_id,
    'owner',
    true
  );

  return created_restaurant_id;
end;
$function$;

-- SECURITY DEFINER debe pertenecer a un rol de base de datos de confianza.
-- En Supabase, revisar el propietario real de la función después de aplicarla.
revoke all on function public.create_restaurant_with_owner(text, text, text, text)
  from public, anon, authenticated;

grant execute on function public.create_restaurant_with_owner(text, text, text, text)
  to authenticated;

comment on function public.create_restaurant_with_owner(text, text, text, text)
  is 'Crea un restaurante y asigna como owner al usuario autenticado en una sola transacción.';
