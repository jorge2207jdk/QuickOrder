# QuickOrder — TODO

Leyenda: [ ] pendiente · [x] completada y verificada · [~] en curso

## A. Documentación y control del proyecto

- [x] Crear documentación inicial del proyecto en GitHub.
- [x] Registrar decisiones funcionales y tecnológicas conocidas.
- [x] Registrar el punto exacto donde se detuvo la instalación de Vite.
- [x] Crear skills propias para continuidad, documentación y seguridad.
- [ ] Revisar y mantener este TODO al final de cada sesión.
- [ ] Crear convenciones de commits, ramas y pull requests.

## B. Entorno local y frontend

- [x] Instalar/verificar Node.js, npm y Git en Windows.
- [x] Crear carpeta local `C:\QuickOrder`.
- [x] Crear estructura inicial de carpetas frontend/backend/database/docs.
- [x] Crear estructura base de React + TypeScript + Vite directamente en GitHub (archivos fuente y configuración registrados; no ejecutados todavía).
- [x] Crear punto de entrada, App inicial, estilos y configuración de Vite en GitHub.
- [ ] Revisar/ajustar versiones de dependencias y comprobar instalación/build en un entorno de ejecución.
- [ ] Ejecutar `npm install` en frontend y esperar a que finalice.
- [ ] Ejecutar `npm run dev` y comprobar la página en el navegador.
- [ ] Configurar Tailwind CSS o confirmar si se mantiene CSS propio.
- [x] Crear layout administrativo inicial con navegación.
- [x] Crear dashboard conceptual con indicadores y pedidos ilustrativos.
- [x] Crear rutas iniciales y vista conceptual de tienda pública (`/tienda-demo`).
- [ ] Revisar accesibilidad, contraste y consistencia visual de las pantallas.
- [x] Definir componentes base reutilizables (Button, Card, Badge, PageHeader y EmptyState) y sus estilos iniciales.
- [ ] Implementar diseño responsive y verificar modo claro/oscuro.

## C. Backend

- [x] Crear estructura base de NestJS en GitHub (package.json, tsconfig, main.ts y AppModule; aún sin instalación/build).
- [ ] Completar módulos NestJS y comprobar instalación/build.
- [ ] Configurar validación, manejo de errores, configuración y logs.
- [ ] Integrar Supabase Auth y validación de JWT.
- [ ] Crear módulos NestJS y límites entre dominios.
- [ ] Implementar autorización por restaurante, rol y permiso.
- [ ] Crear pruebas unitarias y de integración.

## D. Base de datos

- [ ] Crear proyecto Supabase para QuickOrder.
- [x] Proponer esquema PostgreSQL multi-tenant inicial para restaurantes, miembros, categorías y productos (pendiente de revisión/pruebas).
- [x] Crear primera migración SQL versionada en GitHub (no ejecutada).
- [x] Documentar relaciones, roles iniciales y políticas RLS propuestas.
- [ ] Revisar grants SQL, permisos, alta transaccional de restaurante y políticas RLS.
- [ ] Probar aislamiento entre dos restaurantes con usuarios de distintos roles.
- [ ] Crear proyecto Supabase y aplicar migraciones después de aprobar el diseño.
- [ ] Crear datos semilla de desarrollo.
- [ ] Diseñar respaldos manuales y procedimiento de restauración.

## E. Funcionalidad de negocio

- [ ] Registro, inicio de sesión y recuperación de acceso.
- [ ] Alta de restaurante y onboarding guiado omitible.
- [ ] Usuarios, roles y permisos.
- [ ] Configuración y personalización de tienda pública.
- [x] Interfaz de catálogo con alta, edición, eliminación, búsqueda y disponibilidad (datos temporales; no persistentes).\n- [x] Administración de categorías: crear, renombrar y eliminar categorías vacías; proteger categorías que aún tienen productos.\n- [ ] Conectar productos y categorías a Supabase con aislamiento por restaurante y políticas RLS.
- [ ] Carrito y checkout para entrega y recogida.
- [ ] Pedidos, estados, seguimiento y notificaciones.
- [ ] Métodos de pago y monedas configurables, tras normalizar términos.
- [ ] Clientes, direcciones e historial opcional.
- [ ] Inventario de productos terminados e ingredientes.
- [ ] Recetas, proveedores, compras y movimientos de inventario.
- [ ] Cupones manuales y promociones automáticas.
- [ ] Niveles de fidelización.
- [ ] Repartidores propios y asignación de entregas.
- [ ] Analítica y apartado de ganancias con permisos.
- [ ] Búsqueda global con filtrado por permisos.
- [ ] Módulo opcional de reservas, mesas y pedidos en local.
- [ ] Módulo opcional de caja.
- [ ] Definir recibos y requisitos de facturación fiscal.

## F. Calidad, publicación y operación

- [ ] Pruebas de flujos completos de cliente y restaurante.
- [ ] Pruebas de seguridad multi-tenant y autorización.
- [ ] Pruebas responsive y de accesibilidad.
- [ ] Verificar rendimiento, errores y estados vacíos.
- [ ] Configurar CI en GitHub Actions.
- [ ] Preparar variables de entorno de producción.
- [ ] Desplegar backend/frontend en Render según arquitectura final.
- [ ] Configurar Supabase de producción y dominios.
- [ ] Documentar instalación, despliegue, mantenimiento y recuperación.

## Siguiente acción inmediata

**Siguiente paso:** revisar el esquema multi-tenant inicial y completar el diseño de autorización, grants y pruebas RLS. Los archivos `database/migrations/0001_initial_multi_tenant.sql` y `database/documentation/INITIAL_DATA_MODEL.md` están guardados en GitHub, pero el SQL NO se ha ejecutado ni probado. Avisar al usuario cuando el diseño y las pruebas estén listos para crear/conectar Supabase desde el teléfono. No guardar claves ni secretos en GitHub. No declarar instalación, compilación ni pruebas como completadas.

No se debe pedir al usuario conectar la laptop ni ejecutar comandos locales mientras siga vigente su preferencia de trabajar únicamente desde el teléfono y GitHub.
