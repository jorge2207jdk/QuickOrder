# Auditoría, conservación y eliminación de datos — QuickOrder

## Objetivo

Mantener un historial útil para investigar cambios administrativos sin convertirlo en una copia de todos los datos de los clientes. La conservación debe ser proporcional al uso y a las obligaciones legales que correspondan a cada negocio.

## Registro de auditoría

La migración `0005_audit_log.sql` crea `public.audit_logs` y triggers para registrar altas, modificaciones y eliminaciones de:
- Restaurantes: nombre, slug, zona horaria y estado de publicación.
- Membresías: usuario, rol y estado activo.
- Categorías: nombre, estado y orden.
- Productos: nombre, precio, disponibilidad, estado y categoría.

Cada evento guarda el restaurante, actor autenticado (si existe), operación, tipo e ID de entidad, valores anteriores/nuevos permitidos y fecha.

No se registran contraseñas, tokens, direcciones, datos de pago, documentos, descripciones libres ni datos de clientes. La tabla no tiene una FK de borrado en cascada hacia restaurantes para no eliminar automáticamente el historial cuando se borra un negocio.

## Acceso y protección

- Solo owner y admin activos pueden consultar el historial de su restaurante.
- Manager y employee no tienen acceso al historial en la primera versión.
- anon no tiene acceso.
- Los usuarios autenticados no reciben permisos directos de INSERT, UPDATE ni DELETE.
- Los eventos se escriben mediante triggers; la función trigger es SECURITY DEFINER, usa `search_path` vacío y no se puede invocar directamente desde roles cliente.
- Los eventos se escriben dentro de la misma transacción del cambio: si la operación principal se revierte, también se revierte su evento de auditoría.
- El backend debe reenviar el JWT del usuario para que `auth.uid()` identifique al actor. Las operaciones administrativas sin contexto de usuario pueden quedar con actor nulo y deben justificarse.

## Conservación y eliminación

- No se configura borrado automático de auditoría en esta fase. Antes de definir un plazo automático se deben revisar obligaciones legales, necesidades de soporte y expectativas del restaurante.
- Propuesta inicial para revisar con el responsable del negocio: conservar eventos de auditoría durante 12 meses y después eliminarlos mediante una tarea administrativa controlada, siempre que no exista retención legal o investigación abierta.
- No borrar en cascada `audit_logs` al eliminar un restaurante.
- Si un restaurante se elimina físicamente, sus eventos quedan en la tabla pero las membresías que daban acceso al tenant se eliminan; por tanto, el antiguo owner no podrá consultarlos mediante RLS. Antes de cualquier eliminación definitiva se debe exportar y conservar el historial, y la recuperación posterior quedará restringida a personal de plataforma autorizado.
- El cierre de un restaurante debe ser una acción reversible de despublicación/archivo antes de cualquier eliminación definitiva.
- La eliminación definitiva debe ser una operación administrativa separada, con confirmación, revisión de pedidos/facturas y obligaciones de conservación, respaldo previo y registro del evento.
- No implementar eliminación definitiva de restaurantes desde el cliente ni conceder permisos SQL directos para ello.
- Las solicitudes de eliminación de datos personales deben tratarse según la legislación aplicable, preservando solo los registros que deban conservarse legalmente.

## Pendiente antes de producción

1. Aplicar la migración en Supabase de pruebas y comprobar propietario, ACL y RLS de la función trigger.
2. Probar los triggers con sesiones Auth reales y comprobar que el actor se registra correctamente.
3. Definir formalmente plazos de conservación con asesoramiento legal/operativo.
4. Implementar exportación y purga administrativa cuando exista una política aprobada.
5. Añadir monitorización para detectar fallos de escritura de auditoría.

La migración y las pruebas PostgreSQL CI no sustituyen la validación con Supabase real. No habilitar operaciones de borrado definitivo antes de completar estos puntos.
