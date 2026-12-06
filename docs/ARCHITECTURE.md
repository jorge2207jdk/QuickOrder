# Arquitectura inicial

## Vista general

```text
Cliente web (React)
       |
       | HTTPS / JSON
       v
API NestJS
       |
       +---- Supabase Auth (validación del JWT del usuario)
       |
       +---- Supabase PostgreSQL (cliente ligado al JWT; RLS)
       |
       +---- Supabase Storage (políticas por usuario/restaurante)
```

## Responsabilidades

### Frontend

- Presentar tienda pública y panel privado.
- Gestionar navegación, formularios y estado de interfaz.
- No decidir permisos ni calcular importes definitivos.
- No contener claves privilegiadas.

### Backend NestJS

- Exponer API modular.
- Validar el JWT con Supabase Auth; reenviar el JWT del usuario al cliente Supabase de esa petición para que PostgreSQL aplique RLS.
- Validar pertenencia al restaurante y permisos antes de cada operación.
- No utilizar service_role en operaciones normales ni compartir clientes con tokens de distintos usuarios.
- Aplicar reglas de pedidos, precios, promociones e inventario.
- Registrar acciones sensibles y evitar operaciones duplicadas.

### Supabase

- PostgreSQL como almacenamiento persistente.
- Auth para identidad y sesiones.
- Storage para imágenes y documentos.
- RLS como defensa adicional y obligatoria. Las operaciones normales usan el JWT del usuario; las funciones privilegiadas se limitan a RPCs específicas y auditadas. La clave service_role no se expone al frontend ni se usa en el flujo normal.

## Multi-tenancy

Cada operación privada debe estar limitada al restaurante autorizado. El identificador de restaurante recibido del cliente nunca es prueba suficiente de autorización. El backend debe verificar la pertenencia y el permiso del usuario.

## Módulos previstos del backend

- auth
- users
- restaurants
- products
- categories
- orders
- customers
- payments
- inventory
- deliveries
- promotions
- loyalty
- analytics
- cash-register (opcional)
- reservations (opcional)
- common

## Estado

Esta es la arquitectura inicial acordada, no una implementación completa. La selección final de librerías, modelo de datos y contratos API se documentará antes de desarrollar cada módulo.