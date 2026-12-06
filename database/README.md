# Base de datos

QuickOrder utilizará Supabase PostgreSQL.

## Organización

- `migrations/`: cambios de esquema versionados y ordenados.
- `seeds/`: datos de prueba no sensibles.
- `documentation/`: modelo de datos, decisiones y políticas.

## Reglas

1. Cada registro de negocio debe pertenecer a un restaurante cuando corresponda.
2. Las políticas RLS deben impedir accesos entre restaurantes.
3. Las migraciones deben ser revisables y no destructivas por defecto.
4. Nunca guardar claves o contraseñas reales en este directorio.
5. No crear tablas definitivas hasta documentar relaciones, índices, restricciones y estrategia de tenant.

El esquema inicial todavía está pendiente de diseño y revisión.