-- QuickOrder: esquema inicial multi-restaurante
-- Migración 0001. Diseñada para Supabase PostgreSQL.
-- Aplicar únicamente después de revisar el esquema y configurar el proyecto.

create extension if not exists pgcrypto;

create or replace function public.set_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $function$
begin
  new.updated_at = now();
  return new;
end;
$function$;

revoke all on function public.set_updated_at() from public;

create table public.restaurants (
  id uuid primary key default gen_random_uuid(),
  name text not null check (length(trim(name)) between 2 and 120),
  slug text not null unique check (slug ~ '^[a-z0-9]+(?:-[a-z0-9]+)*$'),
  description text,
  logo_path text,
  timezone text not null default 'UTC',
  is_published boolean not null default false,
  created_by uuid not null references auth.users(id) on delete restrict,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.restaurant_members (
  id uuid primary key default gen_random_uuid(),
  restaurant_id uuid not null references public.restaurants(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  role text not null check (role in ('owner', 'admin', 'manager', 'employee')),
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (restaurant_id, user_id)
);

create table public.categories (
  id uuid primary key default gen_random_uuid(),
  restaurant_id uuid not null references public.restaurants(id) on delete cascade,
  name text not null check (length(trim(name)) between 1 and 80),
  description text,
  sort_order integer not null default 0,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (restaurant_id, name),
  unique (restaurant_id, id)
);

create table public.products (
  id uuid primary key default gen_random_uuid(),
  restaurant_id uuid not null references public.restaurants(id) on delete cascade,
  category_id uuid,
  name text not null check (length(trim(name)) between 1 and 140),
  description text,
  price numeric(12,2) not null check (price > 0),
  sku text,
  image_path text,
  is_available boolean not null default true,
  is_active boolean not null default true,
  sort_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint products_category_same_restaurant_fk
    foreign key (restaurant_id, category_id)
    references public.categories(restaurant_id, id)
    on delete restrict
);

create index restaurant_members_user_idx on public.restaurant_members(user_id);
create index categories_restaurant_order_idx on public.categories(restaurant_id, sort_order);
create index products_restaurant_category_idx on public.products(restaurant_id, category_id);
create index products_restaurant_active_idx on public.products(restaurant_id, is_active, is_available);

-- Tenant ownership is immutable after a row is created.
-- This prevents even a user who belongs to two restaurants from moving
-- an existing catalog record across tenant boundaries by changing restaurant_id.
create or replace function public.prevent_restaurant_id_change()
returns trigger
language plpgsql
set search_path = ''
as $function$
begin
  if new.restaurant_id is distinct from old.restaurant_id then
    raise exception 'restaurant_id cannot be changed after record creation'
      using errcode = '23514';
  end if;
  return new;
end;
$function$;

revoke all on function public.prevent_restaurant_id_change() from public;

create trigger categories_restaurant_id_immutable
before update of restaurant_id on public.categories
for each row execute function public.prevent_restaurant_id_change();

create trigger products_restaurant_id_immutable
before update of restaurant_id on public.products
for each row execute function public.prevent_restaurant_id_change();

create trigger restaurants_updated_at before update on public.restaurants
for each row execute function public.set_updated_at();
create trigger restaurant_members_updated_at before update on public.restaurant_members
for each row execute function public.set_updated_at();
create trigger categories_updated_at before update on public.categories
for each row execute function public.set_updated_at();
create trigger products_updated_at before update on public.products
for each row execute function public.set_updated_at();

-- Helper: membership is always checked against the authenticated user.
create or replace function public.is_restaurant_member(target_restaurant_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.restaurant_members rm
    where rm.restaurant_id = target_restaurant_id
      and rm.user_id = (select auth.uid())
      and rm.is_active = true
  );
$$;

create or replace function public.has_restaurant_role(
  target_restaurant_id uuid,
  allowed_roles text[]
)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.restaurant_members rm
    where rm.restaurant_id = target_restaurant_id
      and rm.user_id = (select auth.uid())
      and rm.is_active = true
      and rm.role = any(allowed_roles)
  );
$$;

revoke all on function public.is_restaurant_member(uuid) from public;
revoke all on function public.has_restaurant_role(uuid, text[]) from public;
grant execute on function public.is_restaurant_member(uuid) to authenticated;
grant execute on function public.has_restaurant_role(uuid, text[]) to authenticated;

-- Explicit table privileges: RLS policies do not grant SQL privileges by themselves.
-- Start from no client table privileges, then grant only what the policies are designed to allow.
revoke all on table public.restaurants, public.restaurant_members,
  public.categories, public.products from anon, authenticated;

grant select on table public.restaurants, public.categories, public.products
  to anon, authenticated;
grant select on table public.restaurant_members to authenticated;

grant insert, update, delete on table public.categories, public.products
  to authenticated;

alter table public.restaurants enable row level security;
alter table public.restaurant_members enable row level security;
alter table public.categories enable row level security;
alter table public.products enable row level security;

-- Published restaurant profiles can be read for public storefront pages.
create policy restaurants_public_read on public.restaurants
for select to anon, authenticated
using (is_published = true);

create policy restaurants_member_read on public.restaurants
for select to authenticated
using (public.is_restaurant_member(id));

-- Restaurant creation is performed by the trusted NestJS API.
-- Membership changes are also performed by NestJS after checking authorization.

create policy restaurant_members_self_read on public.restaurant_members
for select to authenticated
using (user_id = (select auth.uid()));

create policy categories_public_read on public.categories
for select to anon, authenticated
using (
  is_active = true
  and exists (
    select 1 from public.restaurants r
    where r.id = categories.restaurant_id
      and r.is_published = true
  )
);

create policy categories_member_read on public.categories
for select to authenticated
using (public.is_restaurant_member(restaurant_id));

create policy categories_manager_insert on public.categories
for insert to authenticated
with check (public.has_restaurant_role(restaurant_id, array['owner','admin','manager']));

create policy categories_manager_update on public.categories
for update to authenticated
using (public.has_restaurant_role(restaurant_id, array['owner','admin','manager']))
with check (public.has_restaurant_role(restaurant_id, array['owner','admin','manager']));

create policy categories_manager_delete on public.categories
for delete to authenticated
using (public.has_restaurant_role(restaurant_id, array['owner','admin','manager']));

create policy products_public_read on public.products
for select to anon, authenticated
using (
  is_active = true
  and exists (
    select 1 from public.restaurants r
    where r.id = products.restaurant_id
      and r.is_published = true
  )
);

create policy products_member_read on public.products
for select to authenticated
using (public.is_restaurant_member(restaurant_id));

create policy products_manager_insert on public.products
for insert to authenticated
with check (public.has_restaurant_role(restaurant_id, array['owner','admin','manager']));

create policy products_manager_update on public.products
for update to authenticated
using (public.has_restaurant_role(restaurant_id, array['owner','admin','manager']))
with check (public.has_restaurant_role(restaurant_id, array['owner','admin','manager']));

create policy products_manager_delete on public.products
for delete to authenticated
using (public.has_restaurant_role(restaurant_id, array['owner','admin','manager']));

-- Intentionally no direct client policies for restaurant/member creation.
-- NestJS must validate the caller and create the restaurant + owner membership
-- in one trusted transaction. Never expose the Supabase service-role key in React.
