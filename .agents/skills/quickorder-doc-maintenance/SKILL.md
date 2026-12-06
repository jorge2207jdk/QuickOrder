---
name: quickorder-doc-maintenance
description: Mantiene actualizados README, estado, roadmap y TODO de QuickOrder después de cada sesión o cambio relevante.
---

# QuickOrder Documentation Maintenance

## Cuándo usar

Usar al cerrar una sesión, completar una tarea técnica, cambiar una decisión o preparar una transferencia de contexto.

## Fuentes de verdad

- Código y configuración existentes: evidencia del estado implementado.
- `docs/PROJECT_STATUS.md`: último estado verificado y punto de reanudación.
- `TODO.md`: tareas pendientes y completadas.
- `docs/ROADMAP.md`: secuencia prevista de fases.
- `README.md`: resumen estable del proyecto.

Si los documentos y el código discrepan, inspeccionar el código, explicar la discrepancia y corregir la documentación; no ocultarla.

## Procedimiento de actualización

1. Registrar fecha.
2. Resumir qué cambió y por qué.
3. Añadir comandos ejecutados y resultados relevantes.
4. Marcar [x] solo tareas verificadas.
5. Mantener [~] para tareas iniciadas pero no terminadas.
6. Escribir el siguiente paso exacto, incluyendo ruta y comando cuando sea útil.
7. Anotar bloqueos y decisiones pendientes.
8. Comprobar que los enlaces relativos funcionan y que no se documentan secretos.

## Estilo

- Español claro y directo.
- Fechas ISO `YYYY-MM-DD`.
- Evitar repetir información extensa en varios documentos; enlazar al documento fuente.
- Separar decisiones confirmadas, propuestas y cuestiones pendientes.
