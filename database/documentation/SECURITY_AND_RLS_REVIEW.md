# Revisión de seguridad y autorización — QuickOrder

**Estado:** migraciones 0001–0006 y pruebas de integración aprobadas en PostgreSQL 16 CI; listo para validación con Supabase real.  
**Alcance:** restaurantes, miembros, categorías, productos, Storage público de imágenes y auditoría.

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
- La estrategia definida para operaciones normales es que NestJS valide el JWT con Supabase Auth y cree un cliente por petición que reenvía el JWT del usuario. Así RLS evalúa `auth.uid()` con la identidad real. No usar `service_role` para operaciones normales ni exponerla al frontend.
- Las operaciones administrativas excepcionales que requieran privilegios elevados deberán quedar encapsuladas en servicios concretos, con autorización explícita y secretos solo en el servidor.

## 3. Privilegios SQL y RLS

RLS y los privilegios SQL son dos controles distintos: una policy no concede por sí misma permiso SQL para ejecutar SELECT/INSERT/UPDATE/DELETE.

La migración ahora revoca los privilegios de tabla de `anon` y `authenticated` sobre las cuatro tablas y concede explícitamente:

| Rol Supabase | Tabla | Privilegios previstos |
|---|---|---|
| anon | restaurants | SELECT; RLS limita a tiendas publicadas |
| anon | categories, products | SELECT; RLS limita a catálogo activo de tiendas publicadas |
| anon | restaurant_members | Ninguno |
| authenticated | restaurants | SELECT; RLS limita a tiendas publicadas o propias |
| authenticated | restaurant_members | SELECT; RLS limita a membresía propia o equipo del restaurante si owner/admin/manager |
| authenticated | categories, products | SELECT e INSERT/UPDATE solo en columnas autorizadas, DELETE; RLS limita filas y operaciones |
| authenticated | creación de restaurants/memberships | Ninguno desde cliente |

Las policies de categorías/productos consultan `restaurants`; por eso anon y authenticated necesitan SELECT sobre `restaurants.id` y `restaurants.is_published` para evaluar el estado publicado. La migración 0006 usa grants por columna: expone solo campos necesarios del catálogo y perfil de tienda, no `restaurants.created_by`, `products.sku` ni timestamps. También limita INSERT/UPDATE de catálogo para que el cliente no pueda asignar IDs, tenant ni timestamps. Los tests CI verifican estos rechazos.

Las funciones helper `is_restaurant_member` y `has_restaurant_role` son SECURITY DEFINER, usan `search_path = ''`, nombres de tabla totalmente cualificados, y solo conceden EXECUTE a `authenticated`. La RPC de alta también está limitada a authenticated. La función trigger `write_audit_log` no concede EXECUTE directo a roles cliente. PostgreSQL CI comprueba propietario de confianza, `search_path` vacío y privilegios efectivos; falta repetir la auditoría en Supabase real.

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

1. **Privilegios explícitos:** los REVOKE/GRANT y las policies RLS de las seis migraciones se aplicaron y probaron en PostgreSQL 16 CI. Falta comprobar los privilegios efectivos en Supabase real.
2. **Alta transaccional:** la RPC `create_restaurant_with_owner` crea restaurante y membresía owner en una sola transacción usando `auth.uid()`. Se reforzó la validación de nombre (2–120 caracteres), slug, zona horaria existente y descripción (máximo 2000 caracteres). La unicidad del slug la impone la tabla. Se aplicó y probó en PostgreSQL CI; falta probar sesiones Auth reales y el rollback en Supabase de pruebas.
3. **Membresías:** la migración 0003 añade una policy de lectura para owner/admin/manager activos, limitada a su propio restaurante. La policy de lectura de la propia fila permanece para todos los usuarios autenticados. CI PostgreSQL comprobó owner y manager dentro de su tenant y denegó el acceso cruzado; Supabase Auth real sigue pendiente.
4. **Roles:** los roles iniciales están codificados en un CHECK y en las policies. Los permisos configurables se diseñarán después, sin aceptar roles enviados por el cliente como prueba de autorización.
5. **Storage:** la migración `0004_restaurant_public_storage.sql` configura el bucket público `restaurant-public` y policies para que solo owner/admin/manager activos puedan listar por SQL, subir, reemplazar o borrar objetos en rutas de su tenant. La descarga pública se realiza por URL; quien conozca una URL puede ver la imagen. No hay SELECT SQL anónimo ni listado anónimo. La simulación Storage de CI no reproduce el servicio real; la compatibilidad y los límites MIME/tamaño deben verificarse en Supabase de pruebas. Diseño detallado: `database/documentation/STORAGE_ACCESS_DESIGN.md`.
6. **Tenant inmutable:** los triggers `categories_restaurant_id_immutable` y `products_restaurant_id_immutable` impiden cambiar `restaurant_id` después de crear una fila, incluso cuando una persona tenga membresía en ambos restaurantes. La prueba negativa pasó en PostgreSQL CI.
7. **Borrado:** las FK actuales permiten eliminar un restaurante y sus miembros/categorías/productos en cascada. El borrado de restaurantes no está concedido al cliente; falta definir retención, cierre y eliminación administrativa.
8. **Auditoría:** la migración `0005_audit_log.sql` crea un historial append-only para cambios de restaurantes, membresías, categorías y productos. Solo owner/admin pueden leerlo; usuarios autenticados no tienen INSERT/UPDATE/DELETE directo. Los triggers guardan una lista permitida de campos y no copian tokens, direcciones ni datos de pago. La retención automática no está habilitada; el criterio propuesto está documentado en `database/documentation/DATA_RETENTION_AND_AUDIT.md`.
9. **Datos sensibles:** clientes, direcciones, pedidos, pagos y ganancias no forman parte de esta migración. Deben tener políticas propias; nunca heredar automáticamente reglas de catálogo público.
10. **Validación de entrada:** NestJS debe validar UUID, longitud, precio, slug, zona horaria y pertenencia de cada recurso. La validación de frontend no es una medida de seguridad.

## 6. Condiciones para aprobar esta etapa

- Revisar el SQL completo y confirmar privilegios efectivos de anon/authenticated. El archivo `database/tests/rls_security_audit.sql` contiene consultas de solo lectura para revisar grants, policies, RLS, propietario/ACL de funciones, privilegios EXECUTE efectivos, triggers y FK. CI comprueba además que las funciones SECURITY DEFINER esperadas tengan propietario de confianza, `search_path` vacío y EXECUTE limitado a authenticated.
- Ejecutar pruebas negativas y positivas con dos restaurantes y varios usuarios, incluyendo el intento de cambiar `restaurant_id`.
- Confirmar que un usuario inactivo pierde acceso inmediatamente.
- Confirmar que employee no puede mutar catálogo y manager sí.
- Confirmar que un usuario anónimo solo ve catálogos activos de tiendas publicadas.
- Probar la creación atómica restaurante + owner.
- Mantener el modelo de acceso de NestJS basado en JWT del usuario y probarlo con Auth real.
- Crear el bucket desde Supabase Storage Dashboard/API con los límites previstos antes de aplicar la migración 0004.
- Probar la subida/lectura/eliminación desde el servicio Storage real con sesiones Auth.

**Estado de CI (6 de diciembre de 2026):** GitHub Actions aprobó instalación, ESLint, TypeScript typecheck, 5/5 pruebas Vitest, build NestJS y `npm audit --audit-level=low` con 0 vulnerabilidades. PostgreSQL 16 CI aplicó migraciones 0001–0006 y aprobó pruebas de aislamiento RLS, membresías inactivas, permisos de equipo, Storage, auditoría y grants por columna. Los logs contienen `PostgreSQL SQL/RLS integration checks passed`, `PostgreSQL Storage policy integration checks passed` y `PostgreSQL audit log integration checks passed`. Ejecución: [47646951722](https://github.com/jorge2207jdk/QuickOrder/actions/runs/47646951722). La simulación mínima de Auth/Storage no sustituye las pruebas con los servicios reales de Supabase.

**El preflight está aprobado y ya se puede conectar un proyecto Supabase de pruebas.** Crear primero el bucket desde Storage Dashboard/API, aplicar las migraciones 0001–0006 en orden y probar las policies y Auth con usuarios reales antes de conectar el frontend. La migración 0004 solo comprueba la configuración del bucket e instala policies; no modifica las tablas internas de Storage. La migración 0005 mantiene auditoría append-only y no activa purga automática.