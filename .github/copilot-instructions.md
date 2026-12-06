# QuickOrder — Instrucciones para asistentes de código

Antes de trabajar, leer `README.md`, `docs/PROJECT_STATUS.md` y `TODO.md`. Consultar las skills en `.agents/skills/` según la tarea.

## Stack y convenciones

- React + TypeScript + Vite para frontend.
- Tailwind CSS para estilos.
- NestJS + TypeScript para backend modular.
- Supabase PostgreSQL, Auth y Storage.
- npm; no usar pnpm.
- Español en interfaz y documentación.
- Código tipado, modular, legible y con nombres descriptivos.

## Reglas funcionales

- QuickOrder es gratuito; no implementar planes ni suscripciones.
- Aislar todos los datos por restaurante.
- El backend es responsable de validar identidad, tenant, roles y permisos.
- El cliente puede comprar sin registrarse.
- Soportar entrega y recogida.
- Mantener diseño responsive y temas claro/oscuro.
- No mezclar monedas ni asumir conversiones.
- Los módulos opcionales deben poder activarse/configurarse sin afectar el núcleo.

## Seguridad

- Nunca incluir secretos reales en el repositorio.
- No exponer claves de servicio Supabase al frontend.
- Validar entradas y reglas de negocio en backend.
- Aplicar RLS como defensa adicional.
- No confiar en datos sensibles calculados por el cliente.
- Probar aislamiento entre tenants y controles de acceso.

## Calidad y flujo

- Inspeccionar antes de editar.
- No borrar archivos existentes para resolver conflictos sin aprobación.
- Preferir cambios pequeños.
- Ejecutar lint, pruebas y build cuando estén configurados.
- Informar resultados reales; nunca afirmar que algo se probó si no se ejecutó.
- Actualizar `docs/PROJECT_STATUS.md` y `TODO.md` al cerrar trabajo.
- No desplegar ni ejecutar migraciones destructivas sin autorización explícita.
