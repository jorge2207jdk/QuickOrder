# QuickOrder — TODO

Leyenda: [ ] pendiente · [x] realizado y registrado · [~] en curso

## A. Dirección y documentación
- [x] Definir objetivo, arquitectura y decisiones funcionales principales.
- [x] Crear documentación de arquitectura, roadmap y estado.
- [x] Mantener el trabajo y los cambios directamente en GitHub desde el teléfono.
- [x] Revisar y actualizar documentación tras la etapa de CI PostgreSQL.
- [ ] Definir convenciones de commits y ramas.

## B. Frontend
- [x] Crear estructura inicial React + TypeScript + Vite en GitHub.
- [x] Crear layout administrativo y dashboard conceptual.
- [x] Crear navegación y vista conceptual de tienda pública.
- [x] Crear componentes UI reutilizables.
- [x] Crear catálogo temporal con búsqueda, filtros y operaciones de productos/categorías.
- [ ] Revisar accesibilidad, responsive y temas claro/oscuro.
- [ ] Ejecutar instalación, lint y build del frontend en un entorno disponible.
- [ ] Conectar catálogo con API y persistencia real.

## C. Backend
- [x] Registrar estructura mínima inicial de NestJS en GitHub.
- [ ] Completar módulos y configuración de NestJS.
- [x] Crear guard inicial de autenticación que valida JWT con Supabase Auth (pendiente de instalación, build y pruebas).
- [ ] Implementar autorización por restaurante, rol y permiso.
- [x] Diseñar RPC para alta transaccional de restaurante + owner (migración 0002 propuesta; pendiente de ejecutar y probar).
- [ ] Crear pruebas unitarias y de integración.

## D. Base de datos y seguridad
- [x] Proponer esquema multi-tenant inicial: restaurantes, miembros, categorías y productos.
- [x] Crear migración SQL inicial versionada (no ejecutada).
- [x] Documentar el modelo de datos.
- [x] Añadir privilegios explícitos mínimos para anon/authenticated en la migración (pendiente de validación real).
- [x] Impedir que categorías y productos cambien de restaurante después de crearse mediante triggers (pendiente de prueba).
- [x] Documentar threat model, matriz de permisos y hallazgos RLS.
- [x] Diseñar plan de pruebas de aislamiento entre dos restaurantes.
- [x] Crear consultas SQL de solo lectura para auditar grants, policies, RLS, funciones, privilegios EXECUTE y triggers.\n- [x] Preparar entorno PostgreSQL 16 de CI con simulación mínima de Supabase Auth y pruebas SQL/RLS (ejecución aprobada).
- [x] Revisar estáticamente las migraciones 0001/0002 y reforzar validaciones de entrada de la RPC de alta.\n- [ ] Ejecutar migraciones y validar privilegios efectivos en Supabase de pruebas.
- [x] Corregir delimitadores SQL de funciones en la migración 0001.
- [x] Crear migración 0002 con RPC de alta atómica de restaurante + owner y validaciones de nombre, slug, zona horaria y descripción (no ejecutada).
- [x] Documentar flujo JWT de usuario y acceso a Supabase desde NestJS.
- [ ] Revisar la primera ejecución de pruebas SQL/RLS en PostgreSQL CI; corregir errores y repetir.\n- [ ] Ejecutar pruebas RLS positivas y negativas con usuarios/roles reales en Supabase de pruebas.
- [x] Decidir el diseño de acceso normal: JWT del usuario reenviado por NestJS y RLS.
- [x] Registrar cliente Supabase por petición que reenvía el JWT del usuario (pendiente de build y pruebas).
- [x] Añadir pruebas unitarias del AuthGuard (5 escenarios; aprobadas por GitHub Actions).
- [x] Configurar GitHub Actions para instalar dependencias, ejecutar pruebas y compilar backend.\n- [x] Verificar GitHub Actions: instalación correcta, 5/5 pruebas aprobadas y `nest build` correcto. Lint queda pendiente de configurar con ESLint flat config.
- [ ] Investigar las 21 vulnerabilidades moderadas notificadas por npm durante la instalación; distinguir dependencias de producción y desarrollo y corregir las vulnerables sin romper build/tests.\n- [ ] Probar guard JWT y cliente Supabase por petición en entorno configurado; verificar aislamiento entre peticiones concurrentes.
- [ ] Diseñar y probar políticas de Supabase Storage.
- [ ] Definir auditoría, retención y ciclo de vida de eliminación.
- [ ] Crear proyecto Supabase y aplicar migraciones solo después de aprobar seguridad.
- [ ] Crear datos semilla de desarrollo y documentar restauración.

## E. Funcionalidad del producto
- [ ] Registro, inicio de sesión y recuperación de acceso.
- [ ] Alta de restaurante y onboarding guiado omitible.
- [ ] Gestión de usuarios, roles y permisos.
- [ ] Personalización de tienda, horarios y catálogo.
- [ ] Carrito y checkout para entrega y recogida.
- [ ] Pedidos, estados, seguimiento y notificaciones.
- [ ] Monedas y métodos de pago configurables (normalizar términos pendientes).
- [ ] Clientes, direcciones e historial opcional.
- [ ] Inventario, recetas, proveedores, compras y movimientos.
- [ ] Cupones manuales y promociones automáticas.
- [ ] Niveles de fidelización.
- [ ] Repartidores propios y asignación de entregas.
- [ ] Analítica y ganancias con permisos.
- [ ] Búsqueda global respetando permisos.
- [ ] Módulos opcionales de reservas/mesas y caja.
- [ ] Definir recibos y requisitos de facturación fiscal.

## F. Calidad y publicación
- [ ] Pruebas completas de flujos de cliente y restaurante.
- [ ] Pruebas de seguridad multi-tenant y autorización.
- [ ] Pruebas responsive, accesibilidad y rendimiento.
- [x] Crear workflow de GitHub Actions para instalar dependencias, ejecutar pruebas unitarias y compilar el backend (primera ejecución pendiente).
- [ ] Preparar secretos y variables de entorno sin subirlos al repositorio.
- [ ] Desplegar frontend/backend en Render.
- [ ] Configurar Supabase y dominios de producción.
- [ ] Documentar mantenimiento y recuperación.

## Siguiente acción inmediata

**Siguiente paso:** completar el modelo de acceso de lectura del equipo (membresías), definir políticas de Storage y auditoría/ciclo de vida. Después validar Auth, grants y RLS en un proyecto Supabase de pruebas. La CI PostgreSQL está aprobada, pero no sustituye las pruebas reales. Supabase todavía no está conectado. Avisar expresamente al usuario cuando esté listo: **«Ya es momento de conectar Supabase»**.

No pedir conexión con laptop ni comandos locales mientras el usuario mantenga su preferencia de trabajar desde el teléfono y GitHub. No guardar claves ni secretos en GitHub. No declarar pruebas, instalación o compilación como completadas sin evidencia.
