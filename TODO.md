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
- [x] Registrar la estructura inicial de NestJS.
- [x] Crear AuthGuard que valida JWT con Supabase Auth.
- [x] Añadir cinco pruebas unitarias del AuthGuard; 5/5 aprobadas.
- [x] Crear cliente Supabase por petición que reenvía el JWT del usuario.
- [x] Compilar el backend en GitHub Actions.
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
- [x] Documentar retención, cierre y eliminación de datos.
- [x] Crear consultas SQL de auditoría de solo lectura.
- [x] Crear entorno PostgreSQL 16 CI con simulación mínima de Supabase Auth y Storage.
- [x] Aplicar migraciones 0001–0005 en PostgreSQL CI.
- [x] Aprobar pruebas de aislamiento RLS, roles, RPC, Storage y auditoría en CI.
- [x] Comprobar en CI propietario de confianza, SECURITY DEFINER, search_path vacío y permisos EXECUTE.
- [ ] Validar migraciones, RLS, Storage y funciones con Supabase real.
- [ ] Crear el bucket restaurant-public desde Dashboard/API con visibilidad pública, límite de 5 MiB y MIME JPEG/PNG/WebP.
- [ ] Ejecutar pruebas con usuarios reales de Supabase Auth y dos restaurantes.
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
- [x] Configurar GitHub Actions para instalar, probar y compilar backend.
- [x] Configurar job PostgreSQL para aplicar migraciones y probar RLS, Storage y auditoría.
- [x] Comprobar 5/5 pruebas unitarias y compilación NestJS.
- [x] Comprobar 0 vulnerabilidades moderadas/altas en dependencias de producción; quedan avisos en dependencias de desarrollo por revisar.
- [ ] Terminar la actualización de GitHub Actions a Node 24 y comprobar la ejecución.
- [ ] Añadir ESLint y lint al CI.
- [ ] Revisar lockfile y reproducibilidad de dependencias.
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

Revisar la ejecución de CI con Node 24, comprobar estáticamente las migraciones y la configuración de seguridad y preparar el procedimiento de conexión. Supabase aún no está conectado. No pedir claves ni crear el proyecto hasta avisar expresamente: **«Ya es momento de conectar Supabase»**.

Seguir trabajando desde el teléfono y GitHub. No pedir comandos locales ni conexión con laptop. No guardar secretos en el repositorio. No marcar como completado nada que no se haya verificado.
