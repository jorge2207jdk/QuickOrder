# QuickOrder

Plataforma web gratuita y multi-restaurante para gestionar catálogos, pedidos, entregas y operaciones de restaurantes y cafeterías.

> **Estado:** documentación inicial y preparación del entorno. El desarrollo funcional todavía no ha comenzado.

## Objetivo

Construir una aplicación completa, en español, adaptable a móviles y escritorio, que permita a cada restaurante administrar su negocio y recibir pedidos de clientes sin obligarlos a crear una cuenta.

QuickOrder no cobrará suscripciones ni tendrá planes de pago. Las cuentas podrán ser suspendidas por razones administrativas o de seguridad, nunca por impago.

## Tecnología acordada

- **Frontend:** React + TypeScript + Vite.
- **Estilos:** Tailwind CSS.
- **Backend:** NestJS + TypeScript, como monolito modular.
- **Base de datos:** Supabase PostgreSQL.
- **Autenticación:** Supabase Auth.
- **Archivos:** Supabase Storage.
- **Control de versiones y documentación:** GitHub.
- **Despliegue previsto:** Render para los servicios compatibles y Supabase para base de datos/autenticación/archivos.
- **Gestor de paquetes:** npm. No usar pnpm en este proyecto.

## Estructura prevista

```text
QuickOrder/
├── frontend/
├── backend/
├── database/
│   ├── migrations/
│   ├── seeds/
│   └── documentation/
├── docs/
├── .agents/
│   └── skills/
├── .github/
├── README.md
├── TODO.md
└── .gitignore
```

## Características principales acordadas

- Multi-restaurante: aislamiento estricto de datos y usuarios por restaurante.
- Tienda pública por restaurante; compra sin registro obligatorio y cuenta opcional.
- Entrega a domicilio y recogida en el local.
- Catálogo, categorías, productos, imágenes y disponibilidad.
- Pedidos, seguimiento mediante número de pedido y notificaciones internas.
- Panel administrativo con barra lateral oscura.
- Personal, roles y permisos configurables.
- Inventario de productos terminados e ingredientes, recetas, proveedores y movimientos.
- Cupones manuales y promociones automáticas.
- Fidelización mediante niveles, sin puntos.
- Repartidores propios del restaurante.
- Módulos opcionales de reservas/mesas/pedidos en local y caja.
- Apartado de ganancias restringido a propietario/administrador/encargado autorizado.
- Búsqueda global con resultados filtrados por permisos.
- Modo claro y oscuro, seleccionable manualmente o según el dispositivo.
- Integraciones externas seleccionables por restaurante.

## Documentación de trabajo

- [Estado actual](docs/PROJECT_STATUS.md)
- [Hoja de ruta](docs/ROADMAP.md)
- [Lista de tareas](TODO.md)
- [Skills y agentes](docs/AGENT_SKILLS.md)
- [Instrucciones para GitHub Copilot](.github/copilot-instructions.md)
- Skills propias: `.agents/skills/`

## Cómo continuar

Antes de ejecutar comandos, consultar `docs/PROJECT_STATUS.md` y `TODO.md`. Al terminar cada sesión, actualizar el estado, marcar tareas realmente verificadas y registrar el siguiente paso.

No afirmar que algo está instalado, probado, desplegado o completado sin evidencia.
