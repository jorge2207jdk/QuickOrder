# Diseño de acceso a Supabase Storage — QuickOrder

**Estado:** migración 0004 y pruebas automatizadas aprobadas en PostgreSQL 16 CI. Listo para validación en un proyecto Supabase de pruebas; todavía no aplicado en Supabase.
**Objetivo:** permitir que cada restaurante gestione imágenes públicas de su tienda sin poder escribir, sustituir ni borrar archivos de otro restaurante.

## 1. Clasificación de archivos

La primera fase solo admite imágenes que el restaurante quiere mostrar públicamente:
- Logo del restaurante.
- Imágenes de productos y categorías.

No guardar en el bucket público documentos de identidad, facturas, recibos privados, datos de clientes, direcciones, comprobantes de pago ni archivos internos.

Los documentos privados requerirán un bucket privado y políticas separadas. No se habilitarán por inferencia a partir de estas reglas.

## 2. Bucket público inicial

Nombre previsto: `restaurant-public`.
- Visibilidad pública de lectura: sí, porque son imágenes de la tienda pública.
- Escritura, sustitución y borrado: solo usuarios autenticados con membresía activa y rol `owner`, `admin` o `manager` en el restaurante indicado en la ruta.
- Empleados: no pueden subir, reemplazar ni borrar imágenes en esta primera fase.
- Límite configurado para el bucket: 5 MiB por archivo.
- MIME permitidos: `image/jpeg`, `image/png`, `image/webp`.
- El bucket debe crearse desde Supabase Storage Dashboard o Storage API. No insertar ni modificar filas de `storage.buckets`/`storage.objects` mediante SQL; Supabase administra esos registros.
- SVG excluido inicialmente para reducir riesgos de contenido activo.

La lectura pública de un bucket público no debe confundirse con acceso privado controlado por RLS: cualquier persona que conozca la URL de una imagen pública podrá verla. Nunca subir datos sensibles aquí.

## 3. Convención de rutas

Cada objeto debe seguir exactamente esta estructura:

```text
<restaurant_uuid>/<resource_type>/<file_name>
```

Ejemplos:
- `<restaurant_uuid>/logos/logo.webp`
- `<restaurant_uuid>/products/<product_uuid>.webp`
- `<restaurant_uuid>/categories/<category_uuid>.webp`

La primera carpeta debe ser el UUID del restaurante. El tipo de recurso debe pertenecer a la lista permitida. La política debe rechazar rutas con carpetas adicionales, UUID inválido o ruta que no corresponda a una membresía activa y autorizada.

El backend debe validar además que el recurso relacionado (producto/categoría) pertenezca al mismo restaurante. No confiar en el nombre de archivo ni en un `restaurant_id` enviado por el navegador.

## 4. Operaciones permitidas

| Operación | Anónimo | Employee | Owner/Admin/Manager |
|---|---:|---:|---:|
| Descargar imágenes del bucket público | Sí | Sí | Sí |
| Subir imagen | No | No | Sí, en su restaurante |
| Reemplazar imagen | No | No | Sí, en su restaurante |
| Borrar imagen | No | No | Sí, en su restaurante |
| Escribir en la carpeta de otro restaurante | No | No | No |

La migración `database/migrations/0004_restaurant_public_storage.sql` comprueba que el bucket esté creado y configurado desde Dashboard/API, y luego instala las policies para SELECT autenticado, INSERT, UPDATE y DELETE. Las policies validan `bucket_id`, el patrón exacto de ruta y `public.has_restaurant_role(...)`. UPDATE valida tanto la fila anterior como la nueva ruta para impedir mover un objeto entre restaurantes. El acceso público de descarga se realiza por la URL del bucket; no se concede SELECT SQL anónimo ni listado anónimo.

## 5. Pruebas requeridas antes de habilitar Storage

1. Owner A puede subir, reemplazar y borrar en la carpeta A.
2. Manager A puede subir, reemplazar y borrar en la carpeta A.
3. Employee A no puede escribir ni borrar en A.
4. Usuario A no puede crear, reemplazar ni borrar objetos en B.
5. Usuario no autenticado no puede escribir.
6. Rutas mal formadas, carpetas adicionales y UUID inválidos se rechazan sin provocar errores de conversión no controlados.
7. Los objetos de otra categoría de bucket no se aceptan.
8. Se comprueba el límite y los MIME en la configuración real del bucket.
9. Se verifica que los objetos públicos no contengan información privada.

## 6. Plan de implementación

- [x] Crear migración `0004_restaurant_public_storage.sql` para las policies de `storage.objects`, con precondición que verifica el bucket previamente creado/configurado.
- [x] Evitar la modificación SQL de `storage.buckets` y `storage.objects`; el bucket se crea desde Dashboard/API.
- [x] Añadir un entorno PostgreSQL CI con una simulación mínima de `storage.buckets` y `storage.objects`; no reproduce el servicio Storage ni sustituye Supabase.
- [x] Añadir casos automatizados de aislamiento de rutas, escritura, reemplazo, borrado, employee, manager y usuario anónimo.
- [x] Confirmar CI aprobada para migraciones y pruebas Storage/auditoría en PostgreSQL 16.
- [ ] Crear el bucket `restaurant-public` desde Dashboard/API de Supabase con configuración exacta y validar las políticas en un proyecto de pruebas.
- Aplicar la migración y probar con usuarios reales en un proyecto Supabase de pruebas antes de conectar el frontend.
- Mantener las credenciales privilegiadas fuera de React y del repositorio.

**El preflight está aprobado para comenzar las pruebas con Supabase real.** La CI PostgreSQL solo verifica las expresiones RLS sobre un esquema simulado; no demuestra que el servicio Supabase Storage real acepte la migración ni aplica un bucket. Crear el bucket desde Dashboard/API y verificar MIME/tamaño y operaciones reales antes de conectar el frontend.
