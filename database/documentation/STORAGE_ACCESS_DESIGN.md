# Diseño de acceso a Supabase Storage — QuickOrder

**Estado:** diseño propuesto; todavía no hay buckets ni políticas ejecutadas en Supabase.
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
- Límite inicial propuesto: 5 MiB por archivo.
- MIME permitidos: `image/jpeg`, `image/png`, `image/webp`.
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

Las políticas de Storage deben validar `bucket_id`, la forma exacta de la ruta y `public.has_restaurant_role(...)`. Las operaciones de UPDATE deben comprobar tanto la fila anterior como la nueva ruta para impedir mover un objeto entre restaurantes.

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

- Crear una migración específica para configurar el bucket y las políticas de `storage.objects`, después de confirmar compatibilidad con el esquema Storage de Supabase.
- Añadir un entorno de prueba PostgreSQL que simule solo las tablas/funciones Storage necesarias para probar las expresiones de política; esto no sustituye Supabase.
- Aplicar la migración y probar con usuarios reales en un proyecto Supabase de pruebas antes de conectar el frontend.
- Mantener las credenciales privilegiadas fuera de React y del repositorio.

**No conectar Supabase todavía.** Este documento define el diseño y los casos de prueba; no crea un bucket ni demuestra que las políticas estén activas.
