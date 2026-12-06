# Estado del proyecto QuickOrder

**Última actualización:** 2026-12-06  
**Fase:** frontend inicial y revisión de seguridad del esquema multi-tenant  
**Estado de verificación:** los archivos están registrados en GitHub. No se ha ejecutado instalación/build del frontend ni se ha ejecutado la migración SQL en Supabase. Las pruebas RLS están diseñadas, no ejecutadas.

## 1. Objetivo y decisiones principales

QuickOrder será una plataforma web gratuita para múltiples restaurantes y cafeterías. Cada negocio tendrá su espacio administrativo y tienda pública. El cliente podrá realizar pedidos sin registrarse obligatoriamente.

- Interfaz en español, moderna, responsive, con temas claro y oscuro.
- Frontend: React + TypeScript + Vite; CSS propio.
- Backend: NestJS + TypeScript, monolito modular.
- Datos: Supabase PostgreSQL; autenticación Supabase Auth; archivos Supabase Storage.
- Repositorio GitHub como fuente de código y documentación.
- Despliegue previsto: Render.
- Trabajo actual desde el teléfono directamente en GitHub; no solicitar conexión con laptop ni sincronización local.
- QuickOrder no cobrará suscripciones ni tendrá planes de pago.
- Aislamiento estricto de datos por restaurante.
- Pedido de cliente sin registro obligatorio; entrega y recogida.
- Onboarding guiado que se puede omitir y acceso directo.

## 2. Frontend registrado

Archivos y pantallas iniciales guardadas en GitHub:

- Estructura base de React/Vite/TypeScript.
- Layout administrativo con barra lateral oscura y navegación.
- Dashboard conceptual con métricas y pedidos ilustrativos.
- Vista conceptual de tienda pública en `/tienda-demo`.
- Componentes reutilizables: Button, Card, Badge, PageHeader y EmptyState.
- Catálogo en `/productos`: búsqueda, filtro por categoría, crear/editar/eliminar productos, cambiar disponibilidad, crear/renombrar/eliminar categorías vacías.

El catálogo usa estado local temporal. Los datos se pierden al recargar; no existe persistencia conectada a una API o base de datos. Los módulos secundarios son vistas preliminares o marcadores de posición.

**No se ha comprobado visualmente en navegador ni se ha ejecutado lint/build.** No afirmar que el frontend está funcionando hasta disponer de esa verificación.

## 3. Backend registrado

Existe una estructura mínima inicial de NestJS en GitHub. Todavía faltan módulos de negocio, autenticación, autorización, conexión a datos, validación, pruebas y build.

## 4. Modelo de datos inicial

Migración: `database/migrations/0001_initial_multi_tenant.sql`  
Modelo: `database/documentation/INITIAL_DATA_MODEL.md`

Tablas iniciales:

- `restaurants`
- `restaurant_members`
- `categories`
- `products`

La FK compuesta de productos y categorías impide referenciar una categoría que no pertenezca al mismo restaurante.

La migración contiene funciones helper de membresía/rol, policies RLS, privilegios explícitos mínimos para `anon` y `authenticated`, y triggers que impiden cambiar el `restaurant_id` de categorías/productos después de crearlos. Los privilegios SQL y RLS son controles distintos; los grants permiten las operaciones previstas y RLS limita las filas/acciones.

**La migración no se ha ejecutado ni probado. No existe todavía un proyecto Supabase conectado.**

## 5. Revisión de seguridad añadida

- `database/documentation/SECURITY_AND_RLS_REVIEW.md`: amenazas, límites de confianza, grants, matriz de autorización y decisiones pendientes.
- `database/tests/RLS_ISOLATION_TEST_PLAN.md`: casos de lectura/escritura e integridad para dos restaurantes y usuarios de distintos roles.
- `database/tests/rls_security_audit.sql`: consultas de solo lectura para inspeccionar grants, policies, RLS, funciones helper, triggers y claves foráneas después de aplicar la migración en un entorno de pruebas.

Puntos importantes pendientes:

1. Validar grants y policies en un proyecto Supabase de pruebas.
2. Ejecutar pruebas con usuarios creados mediante Supabase Auth.
3. Probar que un usuario no puede leer ni modificar filas de otro restaurante.
4. Probar que employee no modifica catálogo y manager sí.
5. Probar que ni siquiera un usuario manager de dos restaurantes puede transferir una fila cambiando su `restaurant_id`.
5. Definir cómo NestJS accede a Supabase: JWT del usuario o service role protegido. Si se usa service role, la clave solo estará en el servidor y NestJS debe autorizar explícitamente cada operación.
6. Implementar alta de restaurante y membresía owner en una transacción atómica.
7. Diseñar policies de Storage antes de habilitar imágenes.
8. Definir auditoría y ciclo de vida de eliminación.

## 6. Seguridad y secretos

- Nunca guardar claves, contraseñas, tokens ni archivos `.env` reales en GitHub.
- Nunca exponer la clave `service_role` en React.
- No confiar en IDs de usuario, restaurante, importes o roles enviados por el navegador sin validación.
- NestJS debe verificar identidad, membresía activa y permiso en cada operación privada.
- RLS debe actuar como defensa adicional, no como sustituto de autorización del backend.
- No habilitar acceso público a datos de pedidos, clientes, direcciones, pagos o ganancias.

## 7. Estado de conexión con Supabase

**Supabase NO está conectado.**

No crear el proyecto ni ejecutar la migración todavía. Primero se debe completar la revisión y ejecutar las pruebas de aislamiento en un entorno de pruebas. Cuando todo esté listo se le indicará al usuario expresamente: **«Ya es momento de conectar Supabase»**. La configuración se hará paso a paso desde el teléfono.

## 8. Próximo paso exacto

Crear el proyecto Supabase de pruebas cuando se autorice esa etapa; aplicar allí la migración y usar `database/tests/rls_security_audit.sql` junto con el plan de pruebas RLS. Antes de crear ese proyecto, completar una última revisión de los permisos de acceso y decidir la estrategia de conexión NestJS. Después ejecutar los casos del plan RLS y registrar resultados observados. No marcar pruebas como completadas antes de ejecutarlas.

## 9. Regla de continuidad

Al terminar cada etapa:
1. Actualizar este documento y `TODO.md`.
2. Registrar los archivos y commits creados.
3. Separar claramente lo diseñado de lo ejecutado y verificado.
4. Indicar el siguiente paso concreto.
5. Mantener el flujo de trabajo desde el teléfono y GitHub.
