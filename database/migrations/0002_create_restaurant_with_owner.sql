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
  normalized_name text;
  normalized_slug text;
  normalized_timezone text;
  normalized_description text;
begin
  caller_id := (select auth.uid());

  if caller_id is null then
    raise exception 'Authentication is required'
      using errcode = '28000';
  end if;

  normalized_name := trim(coalesce(p_name, ''));
  normalized_slug := lower(trim(coalesce(p_slug, '')));
  normalized_timezone := coalesce(nullif(trim(p_timezone), ''), 'UTC');
  normalized_description := nullif(trim(coalesce(p_description, '')), '');

  if length(normalized_name) not between 2 and 120 then
    raise exception 'Restaurant name must contain between 2 and 120 characters'
      using errcode = '22023';
  end if;

  if normalized_slug !~ '^[a-z0-9]+(-[a-z0-9]+)*$' then
    raise exception 'Restaurant slug has an invalid format'
      using errcode = '22023';
  end if;

  if not exists (
    select 1
    from pg_catalog.pg_timezone_names tz
    where tz.name = normalized_timezone
  ) then
    raise exception 'Unknown time zone'
      using errcode = '22023';
  end if;

  if normalized_description is not null
     and length(normalized_description) > 2000 then
    raise exception 'Restaurant description cannot exceed 2000 characters'
      using errcode = '22023';
  end if;

  insert into public.restaurants (
    name,
    slug,
    timezone,
    description,
    created_by
  )
  values (
    normalized_name,
    normalized_slug,
    normalized_timezone,
    normalized_description,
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
