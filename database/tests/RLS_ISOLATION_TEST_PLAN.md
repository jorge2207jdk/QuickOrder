# Plan de pruebas de aislamiento RLS — QuickOrder

**Estado:** pruebas automatizadas PostgreSQL CI aprobadas. Las pruebas con un proyecto Supabase real y usuarios reales siguen pendientes.  
**Objetivo:** demostrar que ningún usuario puede leer o modificar datos de otro restaurante.

## 1. Datos de prueba requeridos

Crear desde Supabase Auth (no insertar usuarios ficticios directamente en `auth.users`):

- Usuario A: owner del Restaurante A.
- Usuario A2: employee activo del Restaurante A.
- Usuario A3: employee inactivo del Restaurante A.
- Usuario B: manager del Restaurante B.
- Usuario C: sin membresía en ningún restaurante.
- Cliente anónimo: sin sesión.

Crear en cada restaurante una categoría y dos productos: uno activo y otro inactivo. Publicar Restaurante A y mantener Restaurante B sin publicar; repetir luego invirtiendo el estado de publicación para cubrir ambos escenarios.

## 2. Casos de lectura

| ID | Sesión | Acción | Resultado esperado |
|---|---|---|---|
| R01 | anon | Leer Restaurante A publicado | Permitido |
| R02 | anon | Leer Restaurante B no publicado | No devuelve filas |
| R03 | anon | Leer categorías/productos activos de A | Permitido |
| R04 | anon | Leer productos inactivos de A | No devuelve filas |
| R05 | anon | Leer miembros | Denegado por privilegios |
| R06 | Usuario A | Leer filas de A | Permitido |
| R07 | Usuario A | Intentar leer filas privadas de B | No devuelve filas |
| R08 | Usuario A3 inactivo | Leer datos privados de A | No devuelve filas |
| R09 | Usuario C | Leer datos privados de A y B | No devuelve filas |
| R10 | Usuario A2 employee | Leer catálogo interno de A | Permitido |\n| R11 | Owner/Admin/Manager | Listar miembros de su restaurante | Permitido solo dentro de su tenant |\n| R12 | Employee | Listar miembros de su restaurante | Solo puede leer su propia membresía |\n| R13 | Manager de A | Listar miembros de B | No devuelve filas |

## 3. Casos de escritura

| ID | Sesión | Acción | Resultado esperado |
|---|---|---|---|
| W01 | anon | Insertar producto/categoría | Denegado |
| W02 | Usuario A2 employee | Insertar/editar/eliminar producto | Denegado por RLS |
| W03 | Usuario A2 employee | Insertar/editar/eliminar categoría | Denegado por RLS |
| W04 | Usuario A owner | Crear/editar/eliminar producto de A | Permitido |
| W05 | Usuario B manager | Crear/editar/eliminar categoría de B | Permitido |
| W06 | Usuario A | Insertar producto con restaurant_id de B | Denegado |
| W07 | Usuario A | Actualizar una fila de A para asignarle restaurant_id de B | Denegado por trigger, incluso si A también tiene membresía en B |
| W08 | Usuario A | Cambiar is_active de un producto de B | No debe modificar filas |
| W09 | Usuario A3 inactivo | Escribir en A | Denegado |
| W10 | Usuario con rol manager en A y B | Cambiar restaurant_id de una fila de A a B | Denegado por trigger; el tenant de una fila es inmutable |

## 4. Integridad entre restaurantes

- Actualizar `restaurant_id` de una categoría o producto existente debe fallar por los triggers `categories_restaurant_id_immutable` y `products_restaurant_id_immutable`, incluso si el usuario pertenece a ambos restaurantes.
- Crear una categoría en A y un producto en B que intente referenciarla: la FK compuesta debe rechazarlo.
- Eliminar una categoría que todavía tiene productos: debe rechazarse por ON DELETE RESTRICT.
- Intentar duplicar el nombre de una categoría en el mismo restaurante: debe rechazarse.
- Repetir el mismo nombre en restaurantes distintos: debe permitirse.

## 5. Prueba de autenticación y alta de restaurante

### Comprobación de identidad en NestJS

- Llamar a `GET /api/auth/me` sin Authorization: debe responder 401.
- Enviar un token inválido o expirado: debe responder 401.
- Enviar un token válido del Usuario A: debe devolver solo el ID y email del Usuario A.
- Repetir en paralelo con Usuario B y comprobar que cada petición mantiene su propia identidad.

### Alta de restaurante

A través de la RPC `create_restaurant_with_owner` desde un cliente Supabase vinculado al JWT del usuario (invocada por NestJS cuando esté implementado):

1. Usuario autenticado solicita crear restaurante.
2. NestJS valida el JWT y los datos.
3. NestJS llama a la RPC `create_restaurant_with_owner` usando el JWT del usuario, no service_role.
4. La RPC crea restaurante y owner membership en una única transacción.
5. Forzar un error al crear la membresía y confirmar que tampoco queda creado el restaurante.
6. Usuario no autenticado intenta la RPC: debe ser rechazado.
7. Usuario autenticado intenta asignar el rol owner a otro usuario o crear membresías arbitrarias: debe rechazarse.

No se debe probar esta operación usando llamadas desde React con service role.

## 6. Ejecución automatizada previa a Supabase\n\nGitHub Actions aplica las migraciones 0001/0002/0003 en PostgreSQL 16 usando `postgres_test_bootstrap.sql`, que simula únicamente los roles `anon`/`authenticated`, `auth.users` y `auth.uid()` necesarios. `postgres_rls_integration.sql` aprobó las pruebas de aislamiento entre restaurantes, lectura pública, permisos de employee, inmutabilidad de `restaurant_id`, validaciones de la RPC, FK compuesta y visibilidad tenant-scoped de membresías para owner/manager/employee. También se añadieron comprobaciones de propietario de confianza, `SECURITY DEFINER`, `search_path` vacío y privilegios EXECUTE de las funciones sensibles.\n\nEste entorno detecta errores SQL y parte del comportamiento PostgreSQL/RLS, pero **no es una instancia Supabase real**. No valida configuración específica de Supabase, Auth real, dashboard ni Storage. Las pruebas reales siguen siendo obligatorias antes de conectar el frontend.\n\n## 7. Cómo registrar resultados

Para cada caso registrar:

- ID del caso.
- Usuario/rol usado.
- Consulta o endpoint probado.
- Resultado esperado.
- Resultado observado.
- Captura/log sin tokens ni secretos.
- Estado: aprobado, fallido o bloqueado.

Una prueba que no se haya ejecutado debe permanecer como pendiente. No marcar esta etapa completa solo porque el documento exista.
## Casos añadidos a PostgreSQL CI

- [x] Owner A y manager C pueden modificar catálogo únicamente dentro de su tenant.
- [x] Una membresía employee desactivada pierde acceso a los datos privados del restaurante, pero conserva acceso a otro restaurante donde siga siendo manager.
- [x] El catálogo público deja de estar visible cuando el restaurante se despublica; esto permite verificar que la revocación no se confunde con la lectura pública.
- [x] Los clientes no pueden leer columnas internas como `restaurants.created_by`, `products.sku` ni timestamps.
- [x] Los clientes no pueden cambiar `restaurant_id`; el trigger de inmutabilidad se comprueba también bajo un rol administrador para verificar la defensa adicional.
- [x] Storage: owner/manager pueden operar en sus rutas, employee/anon no pueden escribir, las rutas inválidas y los cambios de tenant se rechazan.
- [x] Auditoría: los eventos se generan por triggers, owner/admin pueden leer su historial, employee/manager no, y no hay permisos directos de escritura.

La ejecución CI más reciente que aprobó los casos de membresía inactiva y roles fue 47646559692. Los cambios posteriores de grants por columna y la auditoría ampliada requieren la ejecución completa posterior antes de considerar cerrada la revisión.
