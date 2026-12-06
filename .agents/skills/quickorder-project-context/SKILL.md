---
name: quickorder-project-context
description: Recupera y aplica el contexto oficial de QuickOrder antes de planificar, implementar, revisar o continuar trabajo en este repositorio.
---

# QuickOrder Project Context

## Obligatorio al iniciar una tarea

1. Leer `README.md`.
2. Leer `docs/PROJECT_STATUS.md`.
3. Leer `TODO.md`.
4. Leer `docs/ROADMAP.md` cuando la tarea afecte al plan de fases.
5. Identificar la fase actual y el siguiente paso no completado.
6. Inspeccionar los archivos reales antes de asumir que el estado documentado sigue vigente.

## Reglas del proyecto

- Producto 100 % gratuito: no añadir suscripciones, planes ni paywalls.
- Interfaz y documentación orientadas al usuario en español.
- Frontend React + TypeScript + Vite; estilos Tailwind CSS.
- Backend NestJS modular con TypeScript.
- Supabase PostgreSQL, Supabase Auth y Supabase Storage.
- npm como gestor de paquetes; no introducir pnpm.
- Cada restaurante es un tenant aislado.
- El cliente puede pedir sin registro obligatorio.
- Modos de pedido: entrega y recogida.
- Mantener modo claro/oscuro y diseño responsive.
- No exponer secretos ni claves de servicio en frontend.

## Método de trabajo

1. Resumir objetivo, contexto relevante y archivos que se tocarán.
2. Proponer un plan breve si hay varias etapas.
3. Hacer cambios mínimos y coherentes con la arquitectura.
4. Ejecutar pruebas, lint o build que correspondan.
5. Distinguir cambios realizados de comprobaciones pendientes.
6. Actualizar `docs/PROJECT_STATUS.md` y `TODO.md`.

## Prohibiciones

- No afirmar que una tarea está completada sin evidencia.
- No borrar archivos o carpetas existentes para resolver un conflicto sin inspección y autorización.
- No cambiar decisiones confirmadas silenciosamente.
- No inventar variables de entorno, endpoints, tablas o integraciones como si ya existieran.
- No ejecutar despliegues, migraciones destructivas o acciones irreversibles sin aprobación explícita.
