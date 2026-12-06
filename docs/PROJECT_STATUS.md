# Estado del proyecto QuickOrder

**Última actualización:** 2026-12-06  
**Fase:** frontend inicial; backend CI y migraciones SQL/RLS 0001–0003 aprobadas en PostgreSQL CI. Diseño de Storage documentado; políticas Storage aún no implementadas.  
**Verificación más reciente:** GitHub Actions run [47644464060](https://github.com/jorge2207jdk/QuickOrder/actions/runs/47644464060), commit `397f62b03bc86c0d7cb5977b95721d651ae21886`. Ambos jobs terminaron con conclusión `success`: backend (instalación, 5/5 pruebas AuthGuard y build NestJS) y PostgreSQL 16 (bootstrap mínimo de Auth, aplicación de migraciones 0001/0002/0003 y pruebas SQL/RLS). Los logs muestran el mensaje `PostgreSQL SQL/RLS integration checks passed`. La simulación no equivale a Supabase real.

## 1. Objetivo y decisiones principales

QuickOrder será una plataforma web gratuita para múltiples restaurantes y cafeterías. Cada negocio tendrá su espacio administrativo y tienda pública. El cliente podrá realizar pedidos sin registrarse obligatoriamente.

- Interfaz en español, moderna, responsive, con temas claro y oscuro.
- Frontend: React + TypeScript + Vite; CSS propio.
- Backend: NestJS + TypeScript, monolito modular.
- Datos previstos: Supabase PostgreSQL, Supabase Auth y Supabase Storage.
- Repositorio GitHub como fuente de código y documentación.
- Despliegue previsto: Render.
- Trabajo desde el teléfono directamente en GitHub; no solicitar conexión con laptop ni sincronización local.
- QuickOrder no cobrará suscripciones ni tendrá planes de pago.
- Aislamiento estricto de datos por restaurante.
- Pedido de cliente sin registro obligatorio; entrega y recogida.
- Onboarding guiado omitible y acceso directo.

## 2. Frontend registrado

- Estructura base React/Vite/TypeScript.
- Layout administrativo con barra lateral oscura y navegación.
- Dashboard conceptual y tienda pública en `/tienda-demo`.
- Componentes reutilizables: Button, Card, Badge, PageHeader y EmptyState.
- Catálogo en `/productos`: búsqueda, filtros, alta/edición/eliminación de productos, disponibilidad y gestión de categorías.

El catálogo usa estado local temporal: los datos se pierden al recargar. No existe persistencia conectada a API/base de datos. Los módulos secundarios son preliminares o placeholders.

**No se ha comprobado visualmente en navegador ni se ha ejecutado lint/build del frontend.**

## 3. Backend registrado y verificación

Existe estructura inicial NestJS con `SupabaseService`, `AuthGuard`, `AuthController` (`GET /api/auth/me`), módulos y `backend/.env.example`. El guard valida tokens con Supabase Auth y el servicio crea un cliente Supabase por petición con el JWT del usuario.

GitHub Actions confirmó:
- Instalación de dependencias correcta.
- 5/5 pruebas de AuthGuard aprobadas.
- `nest build` correcto.

La auditoría de dependencias encontró avisos moderados en dependencias de desarrollo. El comando `npm audit --omit=dev --audit-level=moderate` terminó con `found 0 vulnerabilities`; esto no elimina la necesidad de actualizar y revisar dependencias de desarrollo. El workflow muestra además advertencias de deprecación de Node 20 en las acciones checkout/setup-node; conviene actualizar esas acciones a versiones compatibles con Node 24.

El backend aún no tiene endpoints de negocio completos ni pruebas de integración con Supabase Auth real.

## 4. Modelo de datos y migraciones

Migraciones:
- `database/migrations/0001_initial_multi_tenant.sql`
- `database/migrations/0002_create_restaurant_with_owner.sql`
- `database/migrations/0003_restaurant_team_read_policy.sql`

Tablas iniciales: `restaurants`, `restaurant_members`, `categories`, `products`.

Incluye helpers de membresía/rol, RLS, grants explícitos, FK compuesta para categoría/producto y triggers que impiden cambiar `restaurant_id` de categorías/productos. La RPC 0002 crea restaurante y membresía owner en una transacción usando `auth.uid()`, con validación de nombre, slug, zona horaria y descripción.

La migración 0003 permite que owner/admin/manager lean las membresías de su propio restaurante. El empleado mantiene acceso únicamente a su propia fila de membresía.

**Verificado en PostgreSQL 16 CI:** las tres migraciones se aplicaron y las pruebas de aislamiento, lectura pública, permisos de empleado/manager, lectura del equipo, integridad entre tenants, validaciones de RPC, propietario de confianza, `SECURITY DEFINER`, `search_path` vacío y privilegios EXECUTE aprobaron.

**No ejecutado en Supabase:** no hay proyecto conectado ni usuarios reales de Supabase Auth probados. La simulación de CI solo representa las piezas mínimas de Auth necesarias para estas pruebas.

## 5. Storage: diseño documentado, implementación pendiente

Archivo: `database/documentation/STORAGE_ACCESS_DESIGN.md`.

Diseño inicial:
- Bucket público `restaurant-public` para logos e imágenes de productos/categorías no sensibles.
- Ruta tenant-scoped: `<restaurant_uuid>/<resource_type>/<file_name>`.
- Escritura, sustitución y borrado solo para owner/admin/manager activos del restaurante de la ruta.
- Employee y usuarios anónimos no pueden escribir.
- Lectura pública significa que cualquiera con la URL puede ver esos archivos; nunca guardar información sensible.
- MIME propuestos: JPEG, PNG y WebP; SVG excluido inicialmente; límite propuesto 5 MiB.

Este diseño es documentación, no una política activa. Falta crear la migración compatible con el esquema Storage de Supabase y probar las políticas con casos positivos/negativos. Los documentos privados requerirán otro bucket y políticas separadas.

## 6. Seguridad y secretos

- Nunca guardar claves, contraseñas, tokens ni archivos `.env` reales en GitHub.
- Nunca exponer `service_role` en React.
- NestJS valida identidad y debe comprobar membresía activa y permiso en cada operación privada.
- La estrategia definida para operaciones normales es reenviar el JWT del usuario desde NestJS para que RLS evalúe `auth.uid()`.
- No habilitar acceso público a pedidos, clientes, direcciones, pagos, ganancias ni documentos privados.
- Falta definir auditoría, retención, cierre y eliminación de restaurantes.
- Falta probar Auth y permisos en Supabase real.

## 7. Estado de Supabase

**Supabase NO está conectado.** No crear todavía el proyecto ni aplicar migraciones. Primero completar políticas y pruebas de Storage, auditoría/ciclo de vida y pruebas con Auth real en un entorno de prueba. Cuando sea seguro continuar se avisará expresamente: **«Ya es momento de conectar Supabase»**.

## 8. Próximo paso exacto

Implementar migración y políticas para el bucket público de imágenes, simular las tablas/funciones Storage necesarias en CI y añadir pruebas de aislamiento de archivos. Después definir auditoría y ciclo de vida. No marcar como aprobada una política que solo esté documentada.

## 9. Regla de continuidad

Al terminar cada etapa:
1. Actualizar este documento y `TODO.md`.
2. Registrar archivos y commits creados.
3. Separar lo diseñado de lo ejecutado y verificado.
4. Indicar el siguiente paso concreto.
5. Mantener el trabajo desde el teléfono y GitHub.
