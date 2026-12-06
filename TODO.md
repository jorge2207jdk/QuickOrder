# QuickOrder — TODO

Leyenda: [ ] pendiente · [x] realizado y registrado · [~] en curso

## A. Dirección y documentación
- [x] Definir objetivo, arquitectura y decisiones funcionales principales.
- [x] Crear documentación de arquitectura, roadmap y estado.
- [x] Mantener el trabajo y los cambios directamente en GitHub desde el teléfono.
- [x] Registrar diseño de acceso inicial a Supabase Storage.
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
- [x] Registrar estructura inicial de NestJS.
- [x] Crear AuthGuard que valida JWT con Supabase Auth (5 pruebas aprobadas en CI).
- [x] Crear cliente Supabase por petición que reenvía el JWT del usuario.
- [ ] Completar módulos y configuración de NestJS.
- [ ] Implementar autorización por restaurante, rol y permiso en endpoints.
- [x] Diseñar RPC de alta transaccional de restaurante + owner (migración 0002; probada en PostgreSQL CI).
- [ ] Probar guard JWT y cliente Supabase por petición con Auth real y peticiones concurrentes.

## D. Base de datos y seguridad
- [x] Crear esquema multi-tenant inicial: restaurantes, miembros, categorías y productos.
- [x] Crear migración 0001 con grants, RLS, integridad y tenant inmutable.
- [x] Crear migración 0002 con RPC de alta atómica y validaciones.
- [x] Crear migración 0003 para lectura de miembros por owner/admin/manager solo dentro de su tenant.
- [x] Crear consultas de auditoría SQL de solo lectura.
- [x] Crear PostgreSQL 16 CI con simulación mínima de Supabase Auth.
- [x] Aplicar migraciones 0001/0002/0003 y aprobar pruebas SQL/RLS en CI.
- [x] Comprobar en CI propietario de confianza, SECURITY DEFINER, search_path vacío y EXECUTE de funciones sensibles.
- [x] Comprobar aislamiento multi-tenant, permisos de employee/manager, visibilidad de equipo y restricciones de integridad.
- [x] Diseñar política de acceso para imágenes públicas de restaurantes en Storage (documentación; no implementada).
- [ ] Crear migración Supabase Storage y políticas de escritura por restaurante.
- [ ] Añadir pruebas de Storage al PostgreSQL CI y ejecutarlas.
- [ ] Diseñar bucket privado separado para documentos sensibles cuando exista ese módulo.
- [ ] Definir auditoría, retención, cierre y ciclo de vida de eliminación.
- [ ] Validar grants, RLS, Storage y RPC con Supabase Auth real en un proyecto de pruebas.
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
- [x] Configurar GitHub Actions para instalar dependencias, ejecutar pruebas unitarias, compilar backend y probar migraciones/RLS.
- [x] Verificar 5/5 pruebas de AuthGuard, build NestJS y job PostgreSQL/RLS.
- [x] Comprobar que la auditoría de dependencias de producción reporta 0 vulnerabilidades; permanecen avisos moderados en dependencias de desarrollo.
- [ ] Configurar ESLint/lint para backend.
- [ ] Pruebas completas de flujos de cliente y restaurante.
- [ ] Pruebas de seguridad multi-tenant y autorización en Supabase real.
- [ ] Pruebas responsive, accesibilidad y rendimiento.
- [ ] Preparar secretos y variables de entorno sin subirlos al repositorio.
- [ ] Desplegar frontend/backend en Render.
- [ ] Configurar Supabase y dominios de producción.
- [ ] Documentar mantenimiento y recuperación.

## Siguiente acción inmediata

Implementar la migración de Supabase Storage para el bucket público de imágenes, con rutas tenant-scoped y permisos de escritura para owner/admin/manager; añadir pruebas negativas y positivas en CI. Después definir auditoría y ciclo de vida. Supabase todavía no está conectado y no debe conectarse hasta completar la revisión y las pruebas reales. Cuando esté listo se avisará expresamente: **«Ya es momento de conectar Supabase»**.

Mantener el trabajo desde el teléfono y GitHub. No pedir comandos locales ni conexión con laptop. No guardar claves ni secretos en GitHub. No declarar pruebas, instalación o compilación como completadas sin evidencia.
