# Arquitectura inicial

## Vista general

```text
Cliente web (React)
       |
       | HTTPS / JSON
       v
API NestJS
       |
       +---- Supabase Auth (validación de identidad)
       |
       +---- PostgreSQL (datos de negocio)
       |
       +---- Supabase Storage (archivos)
```

## Responsabilidades

### Frontend

- Presentar tienda pública y panel privado.
- Gestionar navegación, formularios y estado de interfaz.
- No decidir permisos ni calcular importes definitivos.
- No contener claves privilegiadas.

### Backend NestJS

- Exponer API modular.
- Validar identidad, pertenencia al restaurante y permisos.
- Aplicar reglas de pedidos, precios, promociones e inventario.
- Registrar acciones sensibles y evitar operaciones duplicadas.

### Supabase

- PostgreSQL como almacenamiento persistente.
- Auth para identidad y sesiones.
- Storage para imágenes y documentos.
- RLS como defensa adicional al aislamiento aplicado por la API.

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