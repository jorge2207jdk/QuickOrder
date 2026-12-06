# Autenticación y acceso seguro a Supabase desde NestJS

**Estado:** diseño documentado y migración propuesta; no implementado ni probado.  
**Decisión para operaciones normales:** JWT del usuario + clave pública/anon de Supabase, con RLS.  
**No usar service_role en operaciones normales.**

## 1. Flujo de una petición privada

1. React obtiene una sesión mediante Supabase Auth.
2. React envía el access token en el encabezado `Authorization: Bearer <access_token>` a NestJS.
3. Un guard de NestJS extrae el token y lo valida contra Supabase Auth mediante `auth.getUser(token)`. No basta con decodificar el JWT.
4. Si el token es válido, NestJS adjunta el identificador verificado del usuario a la petición.
5. El servicio NestJS crea/usa un cliente Supabase asociado a esa petición con la clave pública/anon y reenvía el JWT del usuario en el encabezado Authorization.
6. PostgreSQL recibe el contexto autenticado y aplica RLS usando `auth.uid()`.
7. NestJS valida además que el restaurante solicitado y la operación coincidan con el módulo/permiso esperado. RLS es una segunda barrera, no excusa para omitir autorización en la API.

## 2. Variables de entorno

En el servidor NestJS:

- `SUPABASE_URL`
- `SUPABASE_ANON_KEY`

La clave anon/public no es una credencial privilegiada; las políticas RLS deben proteger todos los datos. No guardar access tokens en logs.

No configurar `SUPABASE_SERVICE_ROLE_KEY` para el flujo normal. Si en el futuro se justifica una tarea administrativa excepcional, se diseñará un servicio separado, limitado, auditado y solo del lado servidor. Nunca enviar esa clave al navegador ni subirla a GitHub.

## 3. Cliente Supabase por usuario

Al implementar NestJS, crear un cliente Supabase vinculado al token de la petición. Conceptualmente:

```ts
createClient(SUPABASE_URL, SUPABASE_ANON_KEY, {
  global: {
    headers: {
      Authorization: `Bearer ${userAccessToken}`,
    },
  },
  auth: {
    persistSession: false,
    autoRefreshToken: false,
    detectSessionInUrl: false,
  },
});
```

El cliente debe ser por petición/usuario o recibir el token de forma segura por llamada. **No guardar el token de un usuario en un cliente singleton compartido**, porque podría mezclar identidades entre peticiones concurrentes.

La implementación final debe comprobar el comportamiento con la versión concreta de `@supabase/supabase-js` instalada. No hay código backend implementado todavía.

## 4. Alta atómica de restaurante

Migración propuesta: `database/migrations/0002_create_restaurant_with_owner.sql`.

NestJS llamará a la función RPC `create_restaurant_with_owner` usando el cliente vinculado al JWT del usuario.

La función:

- Obtiene la identidad mediante `auth.uid()`; no acepta `user_id` como parámetro.
- Rechaza llamadas sin usuario autenticado.
- Inserta el restaurante con `created_by = auth.uid()`.
- Crea la membresía del mismo usuario con rol `owner`.
- Devuelve el ID del restaurante.
- Se ejecuta como una única transacción PostgreSQL; si falla cualquiera de los inserts, se revierte la llamada completa.

La función es `SECURITY DEFINER`, por lo que su propietario debe ser un rol de base de datos de confianza. Tiene `search_path = ''`, usa nombres totalmente cualificados, revoca EXECUTE a PUBLIC/anon y concede EXECUTE solo a authenticated. Tras aplicarla, inspeccionar su propietario y ACL con la auditoría SQL. No conceder privilegios amplios a roles de cliente.

## 5. Validaciones obligatorias en NestJS

- Verificar token con Supabase Auth.
- Validar DTO, longitudes, formato de slug y zona horaria.
- No aceptar `created_by`, `user_id` o `role` del cliente en el alta.
- Aplicar rate limit al endpoint de creación.
- Manejar conflicto de slug con respuesta controlada.
- No confiar en el `restaurant_id` recibido sin comprobar membresía activa.
- Comprobar el permiso requerido para cada operación.
- No registrar tokens ni datos sensibles.
- No devolver errores SQL internos al navegador.

## 6. Pruebas antes de producción

1. Usuario A autenticado crea un restaurante: se crean restaurante y membership owner.
2. Llamada sin JWT: falla.
3. Usuario A intenta enviar un user_id distinto: no existe ese parámetro y no puede elegir otro propietario.
4. Forzar conflicto de slug: no queda un restaurante parcial ni una membresía parcial.
5. Simular fallo al insertar membership en entorno de pruebas: se revierte también el restaurante.
6. Usuario A consulta sus datos: RLS permite solo los datos autorizados.
7. Usuario A intenta consultar restaurante B: no obtiene filas privadas.
8. Dos peticiones concurrentes de usuarios distintos: cada una opera con su propio JWT y no se cruzan identidades.
9. Verificar que la clave service_role no aparece en frontend, logs ni repositorio.

## 7. Estado

Esta decisión y la migración 0002 son propuestas versionadas. No se ha creado proyecto Supabase, no se ha ejecutado ninguna migración y no se ha implementado el guard/cliente de NestJS. La prueba real se realizará en un proyecto de pruebas antes de declarar esta etapa aprobada.
