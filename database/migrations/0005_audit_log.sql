-- QuickOrder: auditoría append-only de cambios administrativos y de catálogo.
-- La tabla no depende por FK del restaurante para conservar el historial si se elimina.
-- No registrar contraseñas, tokens, direcciones, pagos ni documentos privados.

create table public.audit_logs (
  id uuid primary key default gen_random_uuid(),
  restaurant_id uuid not null,
  actor_user_id uuid references auth.users(id) on delete set null,
  action text not null check (action in ('INSERT', 'UPDATE', 'DELETE')),
  entity_type text not null check (
    entity_type in ('restaurant', 'restaurant_member', 'category', 'product')
  ),
  entity_id uuid not null,
  old_values jsonb,
  new_values jsonb,
  created_at timestamptz not null default now()
);

create index audit_logs_restaurant_created_idx
  on public.audit_logs (restaurant_id, created_at desc);
create index audit_logs_entity_idx
  on public.audit_logs (entity_type, entity_id, created_at desc);

alter table public.audit_logs enable row level security;

revoke all on table public.audit_logs from anon, authenticated;
grant select on table public.audit_logs to authenticated;

create policy audit_logs_owner_admin_read
on public.audit_logs
for select
to authenticated
using (
  public.has_restaurant_role(restaurant_id, array['owner', 'admin'])
);

create or replace function public.write_audit_log()
returns trigger
language plpgsql
security definer
set search_path = ''
as $function$
declare
  row_data jsonb;
  old_data jsonb;
  new_data jsonb;
  target_restaurant_id uuid;
  target_entity_id uuid;
  target_entity_type text;
  target_action text := tg_op;
  actor_id uuid := (select auth.uid());
begin
  if tg_op = 'DELETE' then
    row_data := to_jsonb(old);
    old_data := row_data;
  else
    row_data := to_jsonb(new);
    new_data := row_data;
    if tg_op = 'UPDATE' then
      old_data := to_jsonb(old);
    end if;
  end if;

  target_entity_id := (row_data ->> 'id')::uuid;

  if tg_table_name = 'restaurants' then
    target_restaurant_id := target_entity_id;
    target_entity_type := 'restaurant';
    if old_data is not null then
      old_data := jsonb_build_object(
        'name', old_data -> 'name',
        'slug', old_data -> 'slug',
        'timezone', old_data -> 'timezone',
        'is_published', old_data -> 'is_published'
      );
    end if;
    if new_data is not null then
      new_data := jsonb_build_object(
        'name', new_data -> 'name',
        'slug', new_data -> 'slug',
        'timezone', new_data -> 'timezone',
        'is_published', new_data -> 'is_published'
      );
    end if;
  else
    target_restaurant_id := (row_data ->> 'restaurant_id')::uuid;
    if tg_table_name = 'restaurant_members' then
      target_entity_type := 'restaurant_member';
      if old_data is not null then
        old_data := jsonb_build_object(
          'user_id', old_data -> 'user_id',
          'role', old_data -> 'role',
          'is_active', old_data -> 'is_active'
        );
      end if;
      if new_data is not null then
        new_data := jsonb_build_object(
          'user_id', new_data -> 'user_id',
          'role', new_data -> 'role',
          'is_active', new_data -> 'is_active'
        );
      end if;
    elsif tg_table_name = 'categories' then
      target_entity_type := 'category';
      if old_data is not null then
        old_data := jsonb_build_object(
          'name', old_data -> 'name',
          'is_active', old_data -> 'is_active',
          'sort_order', old_data -> 'sort_order'
        );
      end if;
      if new_data is not null then
        new_data := jsonb_build_object(
          'name', new_data -> 'name',
          'is_active', new_data -> 'is_active',
          'sort_order', new_data -> 'sort_order'
        );
      end if;
    elsif tg_table_name = 'products' then
      target_entity_type := 'product';
      if old_data is not null then
        old_data := jsonb_build_object(
          'name', old_data -> 'name',
          'price', old_data -> 'price',
          'is_available', old_data -> 'is_available',
          'is_active', old_data -> 'is_active',
          'category_id', old_data -> 'category_id'
        );
      end if;
      if new_data is not null then
        new_data := jsonb_build_object(
          'name', new_data -> 'name',
          'price', new_data -> 'price',
          'is_available', new_data -> 'is_available',
          'is_active', new_data -> 'is_active',
          'category_id', new_data -> 'category_id'
        );
      end if;
    else
      raise exception 'Unsupported audit table: %', tg_table_name;
    end if;
  end if;

  insert into public.audit_logs (
    restaurant_id,
    actor_user_id,
    action,
    entity_type,
    entity_id,
    old_values,
    new_values
  )
  values (
    target_restaurant_id,
    actor_id,
    target_action,
    target_entity_type,
    target_entity_id,
    old_data,
    new_data
  );

  if tg_op = 'DELETE' then
    return old;
  end if;
  return new;
end;
$function$;

revoke all on function public.write_audit_log() from public, anon, authenticated;

create trigger restaurants_audit_log
after insert or update or delete on public.restaurants
for each row execute function public.write_audit_log();

create trigger restaurant_members_audit_log
after insert or update or delete on public.restaurant_members
for each row execute function public.write_audit_log();

create trigger categories_audit_log
after insert or update or delete on public.categories
for each row execute function public.write_audit_log();

create trigger products_audit_log
after insert or update or delete on public.products
for each row execute function public.write_audit_log();

comment on table public.audit_logs is
  'Historial append-only de cambios administrativos y de catálogo. Sin datos privados ni tokens.';
