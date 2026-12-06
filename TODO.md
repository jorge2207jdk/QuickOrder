# QuickOrder — tareas pendientes y realizadas

Leyenda: [ ] pendiente · [x] completado y verificado · [~] en curso

## 1. Dirección del proyecto
- [x] Definir el objetivo, la arquitectura y las funciones principales.
- [x] Elegir React + TypeScript + Vite para el frontend.
- [x] Elegir NestJS + TypeScript para el backend.
- [x] Elegir Supabase para PostgreSQL, Auth y Storage.
- [x] Mantener el trabajo directamente en GitHub desde el teléfono.
- [ ] Definir convenciones de ramas y versiones.

## 2. Frontend
- [x] Crear la estructura inicial de React/Vite/TypeScript.
- [x] Crear el layout administrativo, navegación y dashboard conceptual.
- [x] Crear la tienda pública de demostración.
- [x] Crear componentes UI reutilizables.
- [x] Crear el catálogo temporal con búsqueda, filtros y operaciones de productos/categorías.
- [ ] Revisar accesibilidad, responsive y temas claro/oscuro.
- [ ] Ejecutar instalación, lint y build del frontend en CI.
- [ ] Conectar el frontend con la API y la persistencia real.
- [ ] Completar las pantallas y los flujos de cliente y administrador.

## 3. Backend
- [x] Crear la estructura inicial de NestJS.
- [x] Actualizar el backend a NestJS 12 con módulos ESM.
- [x] Configurar Node.js 24 y TypeScript 6 con resolución NodeNext.
- [x] Configurar ESLint 10 y Vitest 5.
- [x] Crear AuthGuard que valida JWT con Supabase Auth.
- [x] Añadir cinco pruebas unitarias del AuthGuard; 5/5 aprobadas.
- [x] Crear cliente Supabase por petición que reenvía el JWT del usuario.
- [x] Ejecutar lint, comprobación TypeScript, pruebas y build en GitHub Actions.
- [ ] Completar los módulos de negocio.
- [ ] Implementar autorización por restaurante, rol y permiso en cada endpoint.
- [ ] Probar Auth y peticiones concurrentes con un proyecto Supabase real.
- [ ] Añadir pruebas de integración de los endpoints.

## 4. Base de datos y seguridad
- [x] Crear esquema inicial multi-restaurante: restaurants, restaurant_members, categories y products.
- [x] Crear migración 0001 con RLS, grants explícitos, integridad y tenant inmutable.
- [x] Crear migración 0002 con alta atómica de restaurante y owner, más validaciones.
- [x] Crear migración 0003 para lectura del equipo por owner/admin/manager dentro de su restaurante.
- [x] Crear migración 0004 con políticas para imágenes públicas de restaurantes.
- [x] Hacer que la migración 0004 compruebe un bucket creado previamente por Supabase Storage Dashboard/API; no modifica las tablas internas de Storage.
- [x] Crear migración 0005 con historial de auditoría append-only.
- [x] Limitar la lectura de auditoría a owner/admin y negar escrituras directas a los roles cliente.
- [x] Crear migración 0006 para limitar columnas visibles y modificables por anon/authenticated.
- [x] Impedir que el cliente lea columnas internas como restaurants.created_by, products.sku y timestamps.
- [x] Documentar retención, cierre y eliminación de datos.
- [x] Crear consultas SQL de auditoría de solo lectura, incluidas policies Storage, auditoría y grants por columna.
- [x] Crear entorno PostgreSQL 16 CI con simulación mínima de Supabase Auth y Storage.
- [x] Aplicar migraciones 0001–0006 en PostgreSQL CI.
- [x] Aprobar pruebas de aislamiento RLS, roles, membresías inactivas, RPC, Storage, auditoría y permisos por columna.
- [x] Comprobar en CI propietario de confianza, SECURITY DEFINER, search_path vacío y permisos EXECUTE.
- [ ] Crear el proyecto Supabase de pruebas y aplicar las migraciones en orden.
- [ ] Crear el bucket restaurant-public desde Dashboard/API con visibilidad pública, límite de 5 MiB y MIME JPEG/PNG/WebP.
- [ ] Ejecutar pruebas con usuarios reales de Supabase Auth y dos restaurantes.
- [ ] Probar Storage real, descarga pública, subida, reemplazo y borrado con tokens reales.
- [ ] Definir y probar bucket privado cuando se incorpore documentación sensible.
- [ ] Confirmar formalmente plazos legales de retención antes de activar una purga automática.
- [ ] Definir cierre y eliminación definitiva de restaurantes con respaldo y retención.
- [ ] Crear datos semilla de desarrollo y documentar restauración.

## 5. Funciones del producto
- [ ] Registro, inicio de sesión y recuperación de acceso.
- [ ] Alta de restaurante y onboarding guiado omitible.
- [ ] Gestión de equipo, invitaciones, roles y permisos.
- [ ] Personalización de tienda, horarios y catálogo.
- [ ] Carrito y checkout para entrega y recogida.
- [ ] Pedidos, estados, seguimiento y notificaciones.
- [ ] Monedas y métodos de pago configurables; normalizar términos pendientes.
- [ ] Clientes, direcciones e historial opcional.
- [ ] Inventario, recetas, proveedores, compras y movimientos.
- [ ] Cupones manuales y promociones automáticas.
- [ ] Niveles de fidelización.
- [ ] Repartidores propios y asignación de entregas.
- [ ] Analítica y ganancias con permisos.
- [ ] Búsqueda global respetando permisos.
- [ ] Módulos opcionales de reservas/mesas y caja.
- [ ] Definir recibos y requisitos de facturación fiscal.

## 6. Calidad y publicación
- [x] Configurar GitHub Actions con checkout/setup-node actuales y Node 24.
- [x] Configurar job PostgreSQL 16 para aplicar migraciones y probar RLS, Storage y auditoría.
- [x] Ejecutar ESLint, TypeScript typecheck, Vitest y build de NestJS.
- [x] Aprobar 5/5 pruebas unitarias y compilación NestJS.
- [x] Ejecutar `npm audit --audit-level=low`: 0 vulnerabilidades conocidas en el árbol de dependencias de la ejecución aprobada.
- [x] Añadir override de minimatch a 11.0.10 para eliminar avisos recientes de seguridad.
- [ ] Generar y versionar package-lock.json para instalación reproducible.
- [ ] Pruebas completas de flujos, seguridad, responsive, accesibilidad y rendimiento.
- [ ] Preparar secretos y variables de entorno sin subirlos a GitHub.
- [ ] Desplegar frontend/backend en Render.
- [ ] Configurar dominios, monitorización y copias de seguridad.
- [ ] Documentar mantenimiento y recuperación.

## 7. Revisión final de presentación
- [ ] Al terminar el proyecto, revisar todos los documentos, el TODO, README, comentarios y textos de la aplicación.
- [ ] Reescribir los textos para que suenen naturales, claros y coherentes con la forma en que el propietario del proyecto presentaría su propio trabajo.
- [ ] Quitar referencias innecesarias a IA, frases de proceso interno y notas temporales que no pertenezcan a la entrega.
- [ ] Conservar únicamente documentación técnica útil y verdadera; no atribuir pruebas ni decisiones que no se hayan realizado.
- [ ] Eliminar esta sección de recordatorio cuando se complete la revisión final.

## Próximo paso

La revisión estática y CI de backend/base de datos ya está aprobada. El siguiente paso es conectar un proyecto Supabase de pruebas desde el teléfono, crear el bucket desde Storage Dashboard/API, aplicar migraciones 0001–0006 y validar Auth/RLS/Storage con usuarios reales. No usar datos reales de clientes ni subir claves a GitHub. La validación real debe terminar antes de conectar el frontend.

Seguir trabajando desde el teléfono y GitHub. No pedir comandos locales ni conexión con laptop. No guardar secretos en el repositorio.
