# Preparación del entorno de pruebas en Supabase

El preflight de GitHub Actions y la revisión estática de seguridad están aprobados. Ya se puede crear un proyecto Supabase de pruebas siguiendo esta guía. No usar datos reales ni crear todavía el entorno de producción.

## 1. Crear un proyecto de pruebas

1. Desde el navegador del teléfono, abrir el panel de Supabase: https://supabase.com/dashboard.
2. Iniciar sesión y crear un proyecto nuevo dentro de la organización personal.
3. Nombre sugerido: `QuickOrder-Test`.
4. Elegir una región cercana a la mayoría de los usuarios previstos.
5. Generar una contraseña de base de datos larga y única. Guardarla en un gestor de contraseñas; no enviarla por el chat ni subirla a GitHub.
6. Esperar a que Supabase termine de crear el proyecto.

Este primer proyecto será solo de pruebas. No usar datos reales de clientes.

## 2. Crear el bucket desde Storage

Antes de ejecutar la migración 0004:

1. Entrar en **Storage** y crear un bucket llamado `restaurant-public`.
2. Marcarlo como **Public bucket**.
3. Establecer el límite máximo de archivo en **5 MiB**.
4. Permitir únicamente `image/jpeg`, `image/png` y `image/webp`.
5. No subir documentos personales, facturas privadas, direcciones ni comprobantes de pago.

El bucket se crea desde el panel/API de Storage. No insertar ni modificar registros de `storage.buckets` o `storage.objects` con SQL.

## 3. Aplicar las migraciones en orden

En el **SQL Editor**, abrir cada archivo del repositorio y ejecutar su contenido, uno por uno, en este orden:

1. `database/migrations/0001_initial_multi_tenant.sql`
2. `database/migrations/0002_create_restaurant_with_owner.sql`
3. `database/migrations/0003_restaurant_team_read_policy.sql`
4. Crear y configurar el bucket como se indica en la sección 2.
5. `database/migrations/0004_restaurant_public_storage.sql`
6. `database/migrations/0005_audit_log.sql`
7. `database/migrations/0006_limit_client_column_privileges.sql`

No continuar si una migración muestra un error. Guardar el mensaje exacto y corregir antes de ejecutar la siguiente.

## 4. Ejecutar la auditoría de solo lectura

Después de aplicar todas las migraciones, ejecutar:

- `database/tests/rls_security_audit.sql`

Revisar:
- RLS habilitado en las tablas.
- Grants de `anon` y `authenticated`.
- Propietario, SECURITY DEFINER, `search_path` y ACL de funciones.
- Policies de Storage y configuración del bucket.
- Permisos append-only de auditoría y triggers.

La auditoría debe coincidir con `database/documentation/SECURITY_AND_RLS_REVIEW.md`. Si hay diferencias, detener el trabajo y resolverlas.

## 5. Crear usuarios de prueba

Desde **Authentication → Users**, crear cuentas de prueba separadas para:
- Propietario del restaurante A.
- Propietario del restaurante B.
- Empleado del restaurante A.
- Encargado del restaurante B.

Usar correos de prueba que controles y contraseñas únicas. No usar cuentas ni datos personales reales.

Después se probará con sesiones Auth reales que:
- A no puede consultar ni modificar los datos privados de B.
- Employee no puede modificar catálogo ni ver auditoría.
- Manager puede gestionar catálogo solo en su restaurante.
- Owner/Admin pueden consultar el equipo y la auditoría de su propio restaurante.
- Una membresía desactivada pierde acceso.
- Las políticas de Storage impiden mover o borrar archivos de otro tenant.
- La RPC crea restaurante y owner de forma atómica.

## 6. Claves y variables

- Nunca subir claves, tokens ni archivos `.env` reales al repositorio.
- La clave `service_role` es secreta y nunca va en React ni en el navegador.
- La clave pública/anon solo puede usarse cuando RLS y permisos estén validados.
- Las variables del backend se guardarán como secretos del entorno de despliegue.
- No enviar claves por este chat.

## Criterio para dar por validado Supabase

El entorno solo se considera validado cuando las migraciones se aplican sin errores, la auditoría coincide y las pruebas negativas/positivas con usuarios Auth reales pasan. La aprobación de PostgreSQL CI es un requisito previo, no un sustituto de estas pruebas.
