# Modelo de datos inicial — QuickOrder

## Objetivo

Definir la primera versión del modelo PostgreSQL para soportar múltiples restaurantes con aislamiento de datos. Este diseño cubre únicamente restaurantes, miembros, categorías y productos. Pedidos, clientes, pagos, inventario y demás módulos se modelarán en migraciones posteriores.

## Principios

1. Cada fila de negocio lleva `restaurant_id`.
2. Las relaciones entre tablas de negocio validan que ambos registros pertenezcan al mismo restaurante.
3. La identidad de usuario proviene de Supabase Auth (`auth.uid()`), nunca de un ID enviado sin verificar por el navegador.
4. La API NestJS es responsable de crear restaurantes y asignar al propietario inicial en una transacción confiable.
5. RLS limita la lectura pública a tiendas publicadas y restringe las modificaciones a miembros autorizados.
6. No se coloca ninguna clave `service_role` en React ni en GitHub.

## Tablas de la primera migración

### `restaurants`

| Campo | Uso |
|---|---|
| id | UUID principal |
| name | Nombre comercial |
| slug | Identificador único para la tienda pública |
| description | Descripción opcional |
| logo_path | Ruta del logo en Supabase Storage |
| timezone | Zona horaria del negocio |
| is_published | Controla si la tienda es visible públicamente |
| created_by | Usuario que creó el restaurante |
| created_at / updated_at | Auditoría temporal |

### `restaurant_members`

Relaciona usuarios de Supabase Auth con restaurantes. Un usuario puede pertenecer a varios restaurantes. Roles iniciales: `owner`, `admin`, `manager`, `employee`. Los permisos finos y roles personalizados se ampliarán después.

### `categories`

Cada categoría pertenece a un restaurante. El nombre no puede repetirse dentro del mismo restaurante. Incluye orden y estado activo.

### `products`

Cada producto pertenece a un restaurante y opcionalmente a una categoría del mismo restaurante. Incluye precio decimal, SKU opcional, ruta de imagen, disponibilidad y estado activo. La moneda se configurará por restaurante y/o catálogo en una fase posterior; no se debe asumir que todos usan la misma moneda.

## Relaciones

- `restaurants 1 — N restaurant_members`
- `restaurants 1 — N categories`
- `restaurants 1 — N products`
- `categories 1 — N products` (categoría opcional)
- La FK compuesta `(restaurant_id, category_id)` impide asignar a un producto una categoría de otro restaurante.

## Seguridad RLS inicial

- Tiendas publicadas: lectura pública de su perfil.
- Categorías y productos activos de tiendas publicadas: lectura pública para catálogo.
- Miembros: pueden leer su membresía.
- Miembros activos: pueden consultar el espacio de su restaurante.
- Owner/admin/manager: pueden crear, editar y eliminar productos/categorías.
- Creación de restaurantes y membresías: solo backend NestJS confiable, no cliente anónimo ni frontend directo.
- Las políticas son defensa adicional; NestJS también debe verificar identidad, restaurante y permiso en cada operación.

## Decisiones que faltan antes de producción

- Política final de roles y permisos configurables.
- Invitaciones de empleados y transferencia segura de propiedad.
- Borrado lógico/retención y auditoría de cambios.
- Reglas de imágenes y políticas de Storage por restaurante.
- Pruebas RLS automatizadas con dos restaurantes y varios usuarios.
- Revisión de privilegios SQL por defecto y grants de tablas para los roles de Supabase.
- Estrategia de transacciones en NestJS para alta de restaurante + owner membership.

## Momento de conectar Supabase

**Aún no crear ni conectar el proyecto.** Primero hay que revisar el modelo, completar las decisiones de autorización y preparar las pruebas de aislamiento. Cuando esos puntos estén listos, se avisará al usuario para crear el proyecto desde el teléfono y configurar secretos de forma segura.

## Migración

La propuesta SQL está en `database/migrations/0001_initial_multi_tenant.sql`. No ejecutarla en producción sin revisión y pruebas previas.
