# Estado del proyecto QuickOrder

**Actualización:** 6 de diciembre de 2026  
**Fase:** revisión de seguridad de base de datos, Storage y auditoría aprobada en PostgreSQL CI. Preparación para validar en un proyecto Supabase de pruebas.  
**Última ejecución aprobada:** [GitHub Actions 47645933589](https://github.com/jorge2207jdk/QuickOrder/actions/runs/47645933589), commit `6fea32846e43fc49cd9cd49429667902240ea9bf`. Ambos trabajos finalizaron correctamente: instalación, auditoría de dependencias, 5/5 pruebas AuthGuard y build NestJS; además, PostgreSQL 16 aplicó migraciones 0001–0005 y aprobó las pruebas RLS, Storage y auditoría. Los logs contienen los tres mensajes de integración aprobada. La simulación no sustituye las pruebas en Supabase real.

## 1. Objetivo y arquitectura

QuickOrder es una plataforma web gratuita para múltiples restaurantes y cafeterías. Cada negocio tiene su espacio administrativo y su tienda pública. Los clientes pueden realizar pedidos sin registrarse obligatoriamente.

- Frontend: React + TypeScript + Vite.
- Backend: NestJS + TypeScript, arquitectura modular.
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

**Pendiente:** revisar visualmente el frontend, ejecutar instalación/lint/build y completar las pantallas y flujos. No se ha afirmado que el frontend esté probado en navegador.

## 3. Backend

Existe estructura inicial NestJS con:
- `SupabaseService`, que valida el JWT con Supabase Auth y crea un cliente por petición con el JWT del usuario.
- `AuthGuard` y `GET /api/auth/me`.
- Cinco pruebas unitarias de AuthGuard.
- `backend/.env.example`.

GitHub Actions ha confirmado 5/5 pruebas unitarias y `nest build` correcto. La API aún no contiene todos los módulos de negocio ni ha sido probada con un proyecto Supabase real.

## 4. Migraciones y modelo de datos

Migraciones registradas:
1. `database/migrations/0001_initial_multi_tenant.sql`
2. `database/migrations/0002_create_restaurant_with_owner.sql`
3. `database/migrations/0003_restaurant_team_read_policy.sql`
4. `database/migrations/0004_restaurant_public_storage.sql`
5. `database/migrations/0005_audit_log.sql`

Tablas iniciales: `restaurants`, `restaurant_members`, `categories`, `products`.

Las migraciones incluyen aislamiento multi-tenant, RLS, grants explícitos, claves foráneas compuestas, tenant inmutable, alta transaccional de restaurante y owner, lectura del equipo para responsables autorizados y auditoría de cambios.

**Verificado en PostgreSQL 16 CI:** las cinco migraciones se aplicaron correctamente. Las pruebas comprobaron aislamiento entre restaurantes, lectura pública de catálogos publicados, permisos de employee/manager, visibilidad del equipo, validaciones de la RPC, propietario y permisos de funciones SECURITY DEFINER, y restricciones de integridad.

Esto no certifica aún el comportamiento en Supabase real.

## 5. Storage

Archivo de diseño: `database/documentation/STORAGE_ACCESS_DESIGN.md`.

La migración 0004 configura las policies de `storage.objects` para el bucket `restaurant-public`:
- Rutas por restaurante: `<restaurant_uuid>/<resource_type>/<file_name>`.
- Solo owner/admin/manager activos pueden listar por SQL, subir, reemplazar o borrar dentro de su tenant.
- No se concede listado SQL anónimo.
- La descarga por URL pública está abierta a cualquiera que conozca la dirección.
- El bucket debe crearse desde Supabase Storage Dashboard/API, no insertando filas en las tablas internas de Storage mediante SQL.
- Configuración requerida: público, máximo 5 MiB, MIME JPEG/PNG/WebP.
- No almacenar documentos, direcciones, recibos ni comprobantes sensibles en este bucket.

**Verificado en CI:** pruebas positivas y negativas para owner, manager, employee, usuario anónimo, rutas inválidas, otro tenant, reemplazo y borrado. El entorno de CI simula tablas Storage; no ejecuta el servicio Storage real.

## 6. Auditoría y conservación

La migración 0005 crea `public.audit_logs` y triggers para cambios de restaurantes, membresías, categorías y productos.
- Solo owner/admin activos pueden consultar el historial de su restaurante.
- Los roles cliente no pueden insertar, actualizar ni borrar eventos directamente.
- La función de trigger usa SECURITY DEFINER y `search_path` vacío; no se concede EXECUTE directo a anon/authenticated.
- Se guardan solo campos permitidos; no se registran contraseñas, tokens, direcciones ni datos de pago.
- La tabla no elimina el historial en cascada al borrar un restaurante.

Documento: `database/documentation/DATA_RETENTION_AND_AUDIT.md`. No se activó purga automática. El plazo de 12 meses es una propuesta pendiente de revisión legal/operativa, no una política aprobada.

**Verificado en CI:** trigger, escritura de eventos, actor autenticado, permisos de lectura y ausencia de permisos directos de escritura.

## 7. Seguridad y secretos

- No subir claves, contraseñas, tokens ni archivos `.env` reales a GitHub.
- Nunca exponer `service_role` en React.
- El flujo normal previsto es que NestJS valide el JWT y reenvíe el token del usuario a Supabase para que RLS evalúe `auth.uid()`.
- Las operaciones privadas deben comprobar membresía activa y permisos.
- Los datos de pedidos, clientes, direcciones, pagos y ganancias tendrán políticas propias; no heredan las reglas del catálogo.
- Falta probar la configuración con usuarios reales de Supabase Auth.

## 8. Estado de Supabase

**Supabase NO está conectado.**

La base de datos, Storage y auditoría han pasado las pruebas de integración en PostgreSQL CI con simulaciones mínimas de Auth y Storage. Antes de conectar el frontend, corresponde crear un proyecto de pruebas, crear el bucket desde Storage Dashboard/API, aplicar las migraciones en orden y repetir las pruebas con usuarios reales. No se ha usado ni solicitado ninguna credencial.

Se avisará expresamente cuando el preflight esté terminado: **«Ya es momento de conectar Supabase»**.

## 9. Próximos pasos

1. Confirmar CI con las versiones actuales de las acciones y Node 24.
2. Completar la revisión estática de migraciones, grants, RLS, Storage y auditoría.
3. Preparar el procedimiento de prueba en Supabase desde el teléfono.
4. Cuando la revisión esté aprobada, avisar al usuario y conectar Supabase paso a paso.
5. Probar Auth, RLS, Storage y la RPC con usuarios reales antes de conectar el frontend.

## 10. Continuidad y entrega

Al cerrar cada etapa:
- Actualizar este estado y `TODO.md`.
- Registrar qué se creó y qué se verificó.
- No confundir una simulación CI con una prueba en Supabase.
- Mantener el flujo de trabajo desde el teléfono.

**Revisión final solicitada por el propietario:** cuando el proyecto esté terminado, revisar y reescribir documentación, TODO, README, comentarios y textos de interfaz para que tengan una redacción natural y coherente con la presentación personal del propietario. Quitar referencias innecesarias a IA y notas temporales. Este ajuste se realizará al final, no durante las pruebas.
