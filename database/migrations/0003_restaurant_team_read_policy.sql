-- QuickOrder: lectura segura del equipo por responsables del restaurante.
-- Solo owner/admin/manager pueden listar las membresías de su propio restaurante.
-- La policy restaurant_members_self_read de 0001 permanece activa para todos.

create policy restaurant_members_manager_read
on public.restaurant_members
for select
to authenticated
using (
  public.has_restaurant_role(
    restaurant_id,
    array['owner', 'admin', 'manager']
  )
);
