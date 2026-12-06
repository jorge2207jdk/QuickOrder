---
name: quickorder-security-review
description: Revisa cambios de QuickOrder que afecten autenticación, autorización, datos de restaurantes, PostgreSQL, RLS, archivos o secretos.
---

# QuickOrder Security Review

## Objetivo

Detectar fallos de aislamiento entre restaurantes, exposición de datos, escalada de privilegios y manejo inseguro de secretos.

## Lista de revisión

### Identidad y autorización

- Verificar JWT/sesión en backend y validar firma, emisor, audiencia y expiración según la configuración real.
- Derivar la identidad del usuario del token validado; no confiar en un userId enviado libremente por el cliente.
- Verificar pertenencia del usuario al restaurante solicitado.
- Aplicar permisos en backend en cada operación; ocultar botones en frontend no es control de seguridad.
- Comprobar que empleados y repartidores solo acceden a los recursos autorizados.

### Multi-tenancy y base de datos

- Toda tabla de negocio debe tener una estrategia clara de pertenencia al tenant.
- Consultas, actualizaciones, borrados y relaciones deben limitarse al restaurante autorizado.
- Activar y probar RLS en tablas expuestas mediante Supabase.
- Probar explícitamente que un usuario del restaurante A no puede leer ni modificar datos del restaurante B.
- Evitar que una clave privilegiada de Supabase se utilice desde el navegador.

### Validación e integridad

- Validar entradas y DTOs en backend.
- Calcular precios, descuentos, impuestos, portes y totales en backend.
- Aplicar idempotencia a creación de pedidos, pagos y consumo de inventario.
- Validar transiciones de estado y concurrencia.
- No permitir que el cliente altere stock, roles, pagos o ganancias.

### Secretos y archivos

- No incluir `.env`, tokens, contraseñas ni claves reales en commits.
- Mantener `.env.example` con valores ficticios.
- Validar tipo, tamaño y permisos de archivos subidos.
- Usar políticas de Storage acordes al tenant.

### Auditoría y respuesta

- Registrar acciones administrativas sensibles sin guardar secretos.
- Evitar devolver trazas internas o detalles sensibles al cliente.
- Reportar severidad, evidencia, impacto y recomendación.
- No ejecutar cambios destructivos para “arreglar” un hallazgo sin autorización.

## Resultado esperado

Entregar hallazgos priorizados (crítico/alto/medio/bajo), rutas afectadas, evidencia reproducible y pruebas recomendadas. Si no se ejecutaron pruebas, declararlo expresamente.
