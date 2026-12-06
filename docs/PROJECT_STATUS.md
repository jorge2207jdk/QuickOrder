# Estado del proyecto QuickOrder

**Última actualización:** 2026-12-06  
**Fase:** frontend inicial, CI de backend y pruebas SQL/RLS en PostgreSQL CI aprobadas  
**Estado de verificación:** GitHub Actions aprobó instalación de dependencias, 5/5 pruebas unitarias y compilación NestJS. La revisión de las migraciones 0001/0002 se completó parcialmente y la RPC de alta recibió validaciones adicionales. GitHub Actions aprobó un segundo job con PostgreSQL 16 que aplicó las migraciones y probó aislamiento, roles, publicación, restricciones y RPC usando una simulación mínima de Supabase Auth. Se reforzaron las pruebas para verificar propietario de confianza, `search_path` vacío y privilegios EXECUTE de funciones SECURITY DEFINER. La migración 0003 añade lectura de membresías por owner/admin/manager dentro del mismo restaurante; su CI de integración está pendiente de la nueva ejecución. No se ha ejecutado SQL en Supabase; las pruebas RLS reales siguen pendientes.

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

Existe una estructura inicial de NestJS. Se añadieron `SupabaseService`, `AuthGuard`, `AuthController` (`GET /api/auth/me`), módulos y dependencia `@supabase/supabase-js`, además de `backend/.env.example`. El guard valida el token con Supabase Auth y el servicio puede crear un cliente Supabase por petición con el JWT del usuario. Se añadieron cinco pruebas unitarias para `AuthGuard`. Se creó `.github/workflows/backend-ci.yml` para instalar dependencias, ejecutar esas pruebas y compilar el backend mediante GitHub Actions, sin necesitar una laptop. También se añadieron `backend/nest-cli.json` y `backend/tsconfig.build.json`, que faltaban en la configuración del proyecto. GitHub Actions confirmó que la instalación, las cinco pruebas unitarias y `nest build` finalizaron correctamente el 6 de diciembre de 2026. El job PostgreSQL 16 también aprobó la aplicación de migraciones y las pruebas SQL/RLS. `npm install` notificó 21 vulnerabilidades moderadas; se añadió una auditoría de dependencias al workflow para identificar cuáles afectan a producción y cuáles a herramientas de desarrollo. Esa comprobación adicional está en curso. No hay proyecto Supabase conectado.

## 4. Modelo de datos inicial

Migraciones: `database/migrations/0001_initial_multi_tenant.sql`, `0002_create_restaurant_with_owner.sql` y `0003_restaurant_team_read_policy.sql`  
Modelo: `database/documentation/INITIAL_DATA_MODEL.md`

Tablas iniciales:

- `restaurants`
- `restaurant_members`
- `categories`
- `products`

La FK compuesta de productos y categorías impide referenciar una categoría que no pertenezca al mismo restaurante.

La migración contiene funciones helper de membresía/rol, policies RLS, privilegios explícitos mínimos para `anon` y `authenticated`, y triggers que impiden cambiar el `restaurant_id` de categorías/productos después de crearlos. Los privilegios SQL y RLS son controles distintos; los grants permiten las operaciones previstas y RLS limita las filas/acciones.

**Las migraciones 0001 y 0002 se ejecutaron correctamente en PostgreSQL 16 dentro de GitHub Actions y las pruebas de integración SQL/RLS aprobaron en ese entorno. La migración 0003 añade acceso de lectura del equipo para owner/admin/manager dentro del tenant y está pendiente de verificación en CI. Esto no equivale a ejecutarlas en Supabase: no existe todavía un proyecto Supabase conectado y las pruebas con Auth real siguen pendientes. La migración 0002 valida nombre, slug, zona horaria y descripción antes de crear restaurante y owner.

## 5. Revisión de seguridad añadida

- `database/documentation/SECURITY_AND_RLS_REVIEW.md`: amenazas, límites de confianza, grants, matriz de autorización y decisiones pendientes.
- `database/tests/RLS_ISOLATION_TEST_PLAN.md`: casos de lectura/escritura e integridad para dos restaurantes y usuarios de distintos roles.
- `database/tests/rls_security_audit.sql`: consultas de solo lectura para inspeccionar grants, policies, RLS, funciones helper, RPC, privilegios EXECUTE, triggers y claves foráneas después de aplicar las migraciones en un entorno de pruebas.\n- `database/tests/postgres_test_bootstrap.sql` y `database/tests/postgres_rls_integration.sql`: entorno y pruebas automatizadas para PostgreSQL CI con una simulación mínima de Supabase Auth; no sustituyen las pruebas en Supabase real.
- `database/migrations/0002_create_restaurant_with_owner.sql`: RPC que crea restaurante y membresía owner de forma atómica usando `auth.uid()`.\n- `database/migrations/0003_restaurant_team_read_policy.sql`: policy para que owner/admin/manager consulten solo las membresías de su restaurante.
- `docs/AUTHENTICATION_AND_SUPABASE_ACCESS.md`: flujo JWT del usuario entre React, NestJS y Supabase; cliente por petición y reglas para secretos.
- `backend/src/auth/` y `backend/src/supabase/`: guard, controlador `/api/auth/me`, módulos y cliente Supabase vinculado al JWT.
- `backend/.env.example`: nombres de variables necesarias, con valores de ejemplo no secretos.
- `backend/src/auth/auth.guard.spec.ts`: cinco pruebas unitarias del guard para ausencia de token, token vacío, token inválido, usuario verificado y email ausente.

Decisión de acceso definida: NestJS valida el JWT con Supabase Auth y reenvía el JWT del usuario en un cliente Supabase asociado a esa petición. Así RLS evalúa `auth.uid()` para el usuario real. No se usa `service_role` para operaciones normales. La implementación inicial está registrada en GitHub, pero no se ha instalado, compilado ni probado.

Puntos importantes pendientes:

1. Validar grants y policies en un proyecto Supabase de pruebas.
2. Ejecutar pruebas con usuarios creados mediante Supabase Auth.
3. Probar que un usuario no puede leer ni modificar filas de otro restaurante.
4. Probar que employee no modifica catálogo y manager sí.
5. Probar que ni siquiera un usuario manager de dos restaurantes puede transferir una fila cambiando su `restaurant_id`.
6. GitHub Actions aprobó instalación, cinco pruebas unitarias y build de NestJS. El workflow no ejecuta lint porque aún no existe configuración ESLint en el backend.
7. Configurar Supabase en entorno de pruebas y comprobar `GET /api/auth/me` con tokens válidos e inválidos.
8. Ejecutar y probar la RPC de alta atómica de restaurante + owner.
9. Diseñar policies de Storage antes de habilitar imágenes.
10. Definir auditoría y ciclo de vida de eliminación.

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

Completar la revisión de Storage, auditoría/ciclo de vida y pruebas de autenticación real antes de conectar Supabase. No marcar pruebas como completadas antes de ejecutarlas. Todavía no avisar que es momento de conectar Supabase hasta que la revisión y las pruebas de seguridad estén aprobadas.

## 9. Regla de continuidad

Al terminar cada etapa:
1. Actualizar este documento y `TODO.md`.
2. Registrar los archivos y commits creados.
3. Separar claramente lo diseñado de lo ejecutado y verificado.
4. Indicar el siguiente paso concreto.
5. Mantener el flujo de trabajo desde el teléfono y GitHub.
