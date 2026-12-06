# Estado del proyecto QuickOrder

**Actualización:** 6 de diciembre de 2026  
**Fase:** preflight de seguridad completado. Listo para conectar un proyecto Supabase de pruebas y validar sus servicios reales antes de conectar el frontend.  
**Última ejecución aprobada:** [GitHub Actions 47646951722](https://github.com/jorge2207jdk/QuickOrder/actions/runs/47646741041), commit `bbc5700e6c6748b3c538477e8401d3ffe25ed307`. Ambos jobs finalizaron correctamente: instalación, auditoría de dependencias con 0 vulnerabilidades, ESLint, TypeScript typecheck, 5/5 pruebas Vitest y build NestJS; además, PostgreSQL 16 aplicó migraciones 0001–0006 y aprobó pruebas RLS, Storage, auditoría y grants por columna.

## 1. Objetivo y arquitectura

QuickOrder es una plataforma web gratuita para múltiples restaurantes y cafeterías. Cada negocio tendrá su espacio administrativo y su tienda pública. Los clientes podrán realizar pedidos sin registrarse obligatoriamente.

- Frontend: React + TypeScript + Vite.
- Backend: NestJS 12 + TypeScript, módulos ESM.
- Base de datos prevista: Supabase PostgreSQL.
- Identidad: Supabase Auth.
- Archivos: Supabase Storage.
- Código y documentación: GitHub.
- Despliegue previsto: Render.
- Interfaz en español, responsive y con temas claro y oscuro.
- El trabajo se mantiene directamente en GitHub desde el teléfono.

## 2. Frontend

Ya están registrados en GitHub:
- Estructura inicial React/Vite/TypeScript.
- Layout administrativo con barra lateral oscura.
- Dashboard conceptual y tienda pública de demostración.
- Componentes UI reutilizables.
- Catálogo temporal con búsqueda, filtros, productos y categorías.

El catálogo aún guarda datos en estado local y se pierde al recargar. No está conectado a una API ni a una base de datos. Los módulos secundarios son preliminares.

**Pendiente:** revisar visualmente el frontend, ejecutar instalación/lint/build en CI y completar las pantallas y flujos. No se ha afirmado que el frontend esté probado en navegador.

## 3. Backend y calidad

El backend está actualizado a NestJS 12 con ESM, Node.js 24, TypeScript 6, ESLint 10 y Vitest 5.1.2.

Existe:
- `SupabaseService`: valida JWT con Supabase Auth y crea un cliente por petición con el token del usuario.
- `AuthGuard`.
- `GET /api/auth/me`.
- Cinco pruebas unitarias del guard.

GitHub Actions confirmó:
- Instalación correcta.
- ESLint aprobado.
- TypeScript typecheck aprobado.
- 5/5 pruebas Vitest aprobadas.
- Build de NestJS correcto.
- `npm audit --audit-level=low`: 0 vulnerabilidades en el árbol de dependencias de esa ejecución.

Se fijó `minimatch@11.0.10` mediante override para resolver un aviso reciente. No existe aún un `package-lock.json` versionado; debe añadirse para reproducibilidad.

El backend todavía no contiene todos los módulos de negocio ni ha sido probado con Supabase Auth real.

## 4. Migraciones y modelo de datos

Migraciones registradas:
1. `database/migrations/0001_initial_multi_tenant.sql`
2. `database/migrations/0002_create_restaurant_with_owner.sql`
3. `database/migrations/0003_restaurant_team_read_policy.sql`
4. `database/migrations/0004_restaurant_public_storage.sql`
5. `database/migrations/0005_audit_log.sql`
6. `database/migrations/0006_limit_client_column_privileges.sql`

Tablas iniciales: `restaurants`, `restaurant_members`, `categories`, `products`, y `audit_logs`.

Las migraciones incluyen aislamiento multi-tenant, RLS, grants explícitos, claves foráneas compuestas, tenant inmutable, alta transaccional de restaurante/owner, lectura del equipo para responsables autorizados, Storage público de imágenes, auditoría append-only y permisos por columna.

**Verificado en PostgreSQL 16 CI:** las seis migraciones se aplicaron correctamente. Las pruebas comprobaron aislamiento entre restaurantes, lectura pública de catálogos publicados, permisos de employee/manager, membresías inactivas, lectura del equipo, validaciones de la RPC, propietario y permisos de funciones SECURITY DEFINER, restricciones de integridad y columnas internas no accesibles.

La migración 0006 evita que anon/authenticated lean columnas como `restaurants.created_by`, `products.sku` y timestamps, y limita las columnas que se pueden insertar/actualizar. Las consultas de catálogo deberán solicitar explícitamente las columnas permitidas; no depender de `select *`.

## 5. Storage

Archivo: `database/documentation/STORAGE_ACCESS_DESIGN.md`.

La migración 0004 instala policies para el bucket `restaurant-public`:
- Rutas por restaurante: `<restaurant_uuid>/<resource_type>/<file_name>`.
- Owner/admin/manager activos pueden listar por SQL, subir, reemplazar y borrar solo dentro de su tenant.
- No hay listado SQL anónimo.
- La descarga por URL pública está abierta a cualquiera que conozca la dirección.
- El bucket se crea desde Supabase Storage Dashboard/API, no mediante INSERT/UPDATE SQL sobre tablas internas de Storage.
- Configuración requerida: público, máximo 5 MiB, MIME JPEG/PNG/WebP.
- No almacenar documentos, direcciones, recibos ni comprobantes sensibles.

**Verificado en CI:** pruebas positivas/negativas para owner, manager, employee, usuario anónimo, rutas inválidas, otro tenant, reemplazo y borrado. CI simula las tablas de Storage; no ejecuta el servicio Storage real.

## 6. Auditoría y conservación

La migración 0005 crea `public.audit_logs` y triggers para cambios de restaurantes, membresías, categorías y productos.
- Solo owner/admin activos pueden consultar el historial de su restaurante.
- Los roles cliente no pueden insertar, actualizar ni borrar eventos directamente.
- La función trigger usa SECURITY DEFINER y `search_path` vacío; no se concede EXECUTE directo a anon/authenticated.
- Se guardan solo campos permitidos; no se registran contraseñas, tokens, direcciones ni datos de pago.
- La tabla no elimina el historial en cascada al borrar un restaurante.

Documento: `database/documentation/DATA_RETENTION_AND_AUDIT.md`. No hay purga automática. El plazo de 12 meses es una propuesta pendiente de revisión legal/operativa, no una política aprobada. Antes de eliminar un restaurante definitivamente se debe exportar y conservar su auditoría según la política que se apruebe.

**Verificado en CI:** triggers, actor autenticado, permisos de lectura y ausencia de permisos directos de escritura.

## 7. Seguridad y secretos

- No subir claves, contraseñas, tokens ni archivos `.env` reales a GitHub.
- Nunca exponer `service_role` en React.
- El flujo normal previsto es que NestJS valide el JWT y reenvíe el token del usuario a Supabase para que RLS evalúe `auth.uid()`.
- Las operaciones privadas deben comprobar membresía activa y permisos.
- Los datos de pedidos, clientes, direcciones, pagos y ganancias tendrán políticas propias; no heredan las reglas del catálogo.
- El proyecto Supabase real aún no se ha creado ni conectado.

## 8. Estado de Supabase

**Es el momento de conectar Supabase en un proyecto de pruebas.**

El preflight está aprobado: migraciones, RLS, Storage, auditoría, privilegios por columna, lint, typecheck, pruebas, build y auditoría de dependencias pasaron en GitHub Actions.

El siguiente paso es crear `QuickOrder-Test`, configurar el bucket desde Storage Dashboard/API, aplicar migraciones 0001–0006 en el orden indicado y probar Auth/RLS/Storage con usuarios reales. La guía paso a paso está en `docs/SUPABASE_TEST_SETUP.md`.

Esto no significa que Supabase ya esté conectado ni que la validación real haya terminado. No conectar todavía el frontend; primero probar Auth, RLS, Storage y la RPC en el proyecto de pruebas.

## 9. Próximos pasos

1. Crear el proyecto Supabase de pruebas desde el teléfono.
2. Crear `restaurant-public` desde Storage Dashboard/API con la configuración documentada.
3. Aplicar migraciones 0001–0006 en orden y ejecutar `rls_security_audit.sql`.
4. Crear usuarios de prueba y validar permisos reales de Auth, RLS y Storage.
5. Corregir cualquier diferencia antes de conectar el frontend.
6. Versionar `package-lock.json` y continuar módulos de negocio.

## 10. Revisión final de presentación

Cuando el proyecto esté terminado, revisar y reescribir documentación, TODO, README, comentarios y textos de interfaz para que tengan una redacción natural y coherente con la presentación personal del propietario. Quitar referencias innecesarias a IA y notas temporales. Este ajuste se hará al final, no durante las pruebas.
