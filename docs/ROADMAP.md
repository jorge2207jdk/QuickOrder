# Hoja de ruta de QuickOrder

La hoja de ruta organiza el desarrollo en etapas verificables. El orden puede ajustarse si una dependencia técnica lo exige, pero cualquier cambio debe quedar registrado.

## Fase 0 — Documentación y entorno

- Documentar visión, alcance, decisiones, riesgos y tareas.
- Verificar Node.js, npm, Git, PowerShell y Visual Studio Code.
- Terminar el scaffolding de React/Vite ya iniciado.
- Crear y probar el primer commit desde el equipo local.

**Criterio de salida:** frontend arranca localmente y el repositorio contiene el estado reproducible.

## Fase 1 — Fundaciones frontend

- Tailwind CSS y sistema visual.
- Diseño responsive, accesibilidad y temas claro/oscuro.
- Componentes comunes, navegación, layouts y rutas.
- Estructura de módulos para administración y tienda pública.

**Criterio de salida:** prototipo navegable, sin lógica de negocio simulada como si fuera real.

## Fase 2 — Base de datos y backend

- Crear proyecto Supabase y modelo relacional PostgreSQL.
- Definir multi-tenancy y políticas RLS.
- Crear NestJS modular, configuración y validación.
- Integrar Supabase Auth/JWT.
- Implementar autorización por restaurante, rol y permiso.

**Criterio de salida:** endpoints protegidos y pruebas que demuestren que un restaurante no puede consultar datos de otro.

## Fase 3 — MVP de restaurante y pedidos

- Onboarding y configuración de restaurante.
- Catálogo, categorías y productos.
- Tienda pública.
- Carrito, checkout, entrega y recogida.
- Gestión de pedidos y seguimiento público mediante número.
- Notificaciones internas.

**Criterio de salida:** un cliente puede hacer un pedido y el restaurante puede gestionarlo de principio a fin.

## Fase 4 — Operación y administración

- Usuarios, empleados, roles y permisos.
- Clientes e historial opcional.
- Configuración de monedas y métodos de pago.
- Analítica, ventas y ganancias estimadas.
- Búsqueda global.

**Criterio de salida:** operaciones administrativas protegidas y resultados consistentes por restaurante y moneda.

## Fase 5 — Módulos ampliados

- Inventario de ingredientes y productos terminados.
- Recetas, compras, proveedores y movimientos.
- Cupones y promociones.
- Niveles de fidelización.
- Repartidores propios.
- Módulo opcional de caja.
- Módulo opcional de mesas/reservas/pedidos en local.
- Recibos y definición de facturación fiscal.

**Criterio de salida:** cada módulo tiene reglas de negocio, permisos, pruebas y posibilidad de activación según configuración.

## Fase 6 — Integraciones y robustez

- Integraciones seleccionables: correo, WhatsApp, mapas, impresión, exportación y pasarelas compatibles.
- Idempotencia en pedidos, pagos y consumo de inventario.
- Auditoría de acciones importantes.
- Respaldos manuales y restauración probada.
- Pruebas de carga y seguridad.

**Criterio de salida:** integraciones documentadas, fallos recuperables y procedimientos operativos claros.

## Fase 7 — Publicación

- CI, builds reproducibles y revisión de dependencias.
- Entornos de staging y producción.
- Despliegue de frontend/backend y conexión Supabase.
- Dominio, HTTPS, logs y monitorización.
- Guía de instalación, operación y soporte.

**Criterio de salida:** versión publicada y verificada mediante pruebas de aceptación.

## Reglas transversales

- No introducir planes, suscripciones ni cobros de QuickOrder.
- Los proveedores externos pueden tener sus propios costes; informarlos con transparencia.
- No mezclar importes de monedas distintas ni convertir sin tipo de cambio explícito.
- Los totales, descuentos, stock y permisos se validan en backend.
- Toda consulta o mutación de datos debe respetar el restaurante y los permisos del usuario.
- Mantener español, responsive y modo claro/oscuro en todas las fases.
