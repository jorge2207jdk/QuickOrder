# Revisión de seguridad y autorización — QuickOrder

**Estado:** revisión de diseño; pendiente de validación en un proyecto Supabase de pruebas.  
**Alcance:** migración inicial de restaurantes, miembros, categorías y productos.  
**No ejecutar en producción:** este documento no certifica que la migración haya sido ejecutada ni que RLS esté probada.

## 1. Objetivo de seguridad

QuickOrder es multi-tenant: cada restaurante constituye un espacio independiente. Un usuario puede pertenecer a uno o varios restaurantes, pero solo debe operar en aquellos donde tenga una membresía activa y el permiso correspondiente.

Amenazas principales:

- Un usuario cambia manualmente un `restaurant_id` en una petición.
- Un empleado intenta modificar productos o categorías.
- Un usuario consulta filas de un restaurante al que no pertenece.
- Un cliente anónimo intenta acceder a datos privados.
- Una categoría de un restaurante se asigna a un producto de otro.
- Una clave privilegiada termina en el frontend o en el repositorio.
- Un archivo de Storage se consulta usando una ruta de otro restaurante.

## 2. Identidad y límites de confianza

- Supabase Auth autentica al usuario.
- La identidad fiable en políticas SQL es `auth.uid()`; nunca se confía en un `user_id` enviado por React.
- NestJS valida el JWT y comprueba restaurante, membresía activa y rol/permiso en cada operación privada.
- React nunca recibe la clave `service_role`.
- Si NestJS utiliza la clave `service_role`, esa clave solo vive en secretos del servidor. Como esa credencial puede omitir RLS, el backend debe realizar autorización explícita antes de cada lectura o escritura y no exponer endpoints genéricos.
- Alternativa a evaluar antes de implementar: NestJS puede reenviar el JWT del usuario a Supabase para que RLS opere con el contexto del usuario. No se ha elegido ni implementado todavía esta estrategia.

## 3. Privilegios SQL y RLS

RLS y los privilegios SQL son dos controles distintos: una policy no concede por sí misma permiso SQL para ejecutar SELECT/INSERT/UPDATE/DELETE.

La migración ahora revoca los privilegios de tabla de `anon` y `authenticated` sobre las cuatro tablas y concede explícitamente:

| Rol Supabase | Tabla | Privilegios previstos |
|---|---|---|
| anon | restaurants | SELECT; RLS limita a tiendas publicadas |
| anon | categories, products | SELECT; RLS limita a catálogo activo de tiendas publicadas |
| anon | restaurant_members | Ninguno |
| authenticated | restaurants | SELECT; RLS limita a tiendas publicadas o propias |
| authenticated | restaurant_members | SELECT; RLS limita a la membresía propia |
| authenticated | categories, products | SELECT, INSERT, UPDATE, DELETE; RLS limita las filas y operaciones |
| authenticated | creación de restaurants/memberships | Ninguno desde cliente |

Las policies de categorías/productos consultan `restaurants`; por eso el rol anónimo también necesita SELECT en esa tabla para evaluar el estado publicado. Los grants explícitos cubren esa dependencia.

Las funciones helper `is_restaurant_member` y `has_restaurant_role` son SECURITY DEFINER, usan `search_path = ''`, nombres de tabla totalmente cualificados, y solo conceden EXECUTE a `authenticated`. Debe verificarse en Supabase que el propietario de las funciones sea un rol de confianza y que no se altere esa configuración.

## 4. Matriz de autorización propuesta

| Operación | Anónimo | Employee | Manager | Admin/Owner |
|---|---:|---:|---:|---:|
| Ver tienda publicada y catálogo activo | Sí | Sí | Sí | Sí |
| Ver registros internos del restaurante | No | Sí, si miembro activo | Sí | Sí |
| Crear/editar/eliminar categorías | No | No | Sí | Sí |
| Crear/editar/eliminar productos | No | No | Sí | Sí |
| Crear restaurante desde el navegador | No | No | No | No |
| Gestionar membresías desde acceso SQL directo | No | No | No | No |

La tabla describe el alcance actual de esta primera migración. La gestión de miembros, invitaciones y cambios de rol deberá implementarse en NestJS con reglas explícitas; no se debe inferir que Owner/Admin ya tienen endpoints habilitados.

## 5. Hallazgos y decisiones pendientes

1. **Privilegios explícitos añadidos:** la migración incluye REVOKE/GRANT para anon y authenticated. Falta ejecutar y comprobar el comportamiento real en Supabase.
2. **Alta transaccional:** la RPC `create_restaurant_with_owner` crea restaurante y membresía owner en una sola transacción usando `auth.uid()`. Se reforzó la validación de nombre (2–120 caracteres), slug, zona horaria existente y descripción (máximo 2000 caracteres). La unicidad del slug la impone la tabla. Aún no se ejecutó la función en PostgreSQL; hay que comprobar propietario/ACL y rollback en Supabase de pruebas.
3. **Membresías:** la policy actual permite a cada usuario leer solo su propia fila de membresía. La lectura del equipo por Owner/Admin/Manager deberá añadirse con una policy específica cuando se diseñe esa pantalla.
4. **Roles:** los roles iniciales están codificados en un CHECK y en las policies. Los permisos configurables se diseñarán después, sin aceptar roles enviados por el cliente como prueba de autorización.
5. **Storage:** todavía no hay buckets ni policies. Antes de subir logos/fotos se debe definir una ruta con el ID del restaurante, validar el acceso y evitar que un usuario escriba/borre archivos de otro restaurante. Las imágenes públicas de tiendas publicadas requieren una estrategia de lectura pública separada.
6. **Tenant inmutable:** se añadieron triggers `categories_restaurant_id_immutable` y `products_restaurant_id_immutable` para impedir cambiar `restaurant_id` después de crear una fila, incluso cuando una persona tenga membresía en ambos restaurantes. Debe probarse en el entorno de pruebas.
7. **Borrado:** las FK actuales permiten eliminar un restaurante y sus miembros/categorías/productos en cascada. El borrado de restaurantes no está concedido al cliente; falta definir retención, cierre y eliminación administrativa.
8. **Auditoría:** no existe todavía registro de auditoría para cambios de roles, precios, publicación o datos sensibles.
9. **Datos sensibles:** clientes, direcciones, pedidos, pagos y ganancias no forman parte de esta migración. Deben tener políticas propias; nunca heredar automáticamente reglas de catálogo público.
10. **Validación de entrada:** NestJS debe validar UUID, longitud, precio, slug, zona horaria y pertenencia de cada recurso. La validación de frontend no es una medida de seguridad.

## 6. Condiciones para aprobar esta etapa

- Revisar el SQL completo y confirmar privilegios efectivos de anon/authenticated. El archivo `database/tests/rls_security_audit.sql` contiene consultas de solo lectura para revisar grants, policies, RLS, funciones, privilegios EXECUTE efectivos, triggers y FK.
- Ejecutar pruebas negativas y positivas con dos restaurantes y varios usuarios, incluyendo el intento de cambiar `restaurant_id`.
- Confirmar que un usuario inactivo pierde acceso inmediatamente.
- Confirmar que employee no puede mutar catálogo y manager sí.
- Confirmar que un usuario anónimo solo ve catálogos activos de tiendas publicadas.
- Probar la creación atómica restaurante + owner.
- Definir el modelo de acceso de NestJS (JWT de usuario o service role protegido).
- Diseñar y probar policies de Storage antes de habilitar carga de imágenes.

**Estado de CI:** GitHub Actions ejecutó instalación de dependencias, las cinco pruebas de `AuthGuard` y `nest build`; los tres pasos finalizaron correctamente el 6 de diciembre de 2026. Se añadió un job PostgreSQL 16 que aplica migraciones y ejecuta pruebas SQL/RLS con una simulación mínima de Supabase Auth; su primera ejecución está pendiente. Este entorno no sustituye una prueba en Supabase real.\n\n**Supabase todavía no debe conectarse.** Cuando se hayan completado y revisado las condiciones anteriores, se avisará expresamente: **«Ya es momento de conectar Supabase»**.
