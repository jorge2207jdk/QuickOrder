# Estado del proyecto QuickOrder

**Última actualización:** 2026-12-06  
**Fase:** primera interfaz del frontend y diseño inicial del esquema de base de datos  
**Estado general:** estructura inicial y pantallas conceptuales del panel y tienda creadas en GitHub. No se ha ejecutado instalación, lint ni build; la interfaz aún no está verificada en navegador.

## 1. Resumen ejecutivo

QuickOrder será una plataforma web gratuita para múltiples restaurantes y cafeterías. Cada negocio tendrá su propio espacio de administración y tienda pública. El cliente podrá hacer pedidos sin crear una cuenta obligatoriamente.

El proyecto se construirá desde cero con frontend, backend y base de datos. El repositorio GitHub será el punto central para documentación, tareas, decisiones y código. El usuario ha indicado que el trabajo se realizará desde el teléfono directamente en GitHub; no conectar ni sincronizar la carpeta de la laptop.

## 2. Decisiones confirmadas

| Área | Decisión |
|---|---|
| Idioma | Español en toda la interfaz |
| Modelo comercial | 100 % gratuito; sin suscripciones ni planes |
| Arquitectura | Frontend + backend modular + base de datos |
| Frontend | React + TypeScript + Vite |
| CSS | CSS propio, con componentes y variables compartidas; Tailwind no está configurado |
| Backend | NestJS + TypeScript, monolito modular |
| Base de datos | Supabase PostgreSQL |
| Autenticación | Supabase Auth |
| Archivos | Supabase Storage |
| Paquetes | npm; evitar pnpm |
| Repositorio | GitHub |
| Despliegue previsto | Render + Supabase |
| Multi-tenancy | Aislamiento de datos por restaurante |
| Acceso del cliente | Pedidos sin registro obligatorio; cuenta opcional |
| Modos de pedido | Entrega y recogida |
| Temas | Claro y oscuro, manual o automático |
| Onboarding | Configuración guiada que se puede omitir y acceso directo |
| Personal | Roles predefinidos y permisos personalizables |
| Cupones | Manuales y promociones automáticas |
| Fidelización | Solo niveles; no puntos |
| Caja | Módulo opcional |
| Mesas/reservas | Módulo opcional |
| Reparto | Repartidores propios del restaurante |
| Respaldos | Manuales, con procedimiento de exportación y restauración |
| Integraciones | Seleccionables por restaurante |
| Búsqueda | Global, siempre respetando permisos |
| Precio del producto | QuickOrder no cobra a los restaurantes |

## 3. Trabajo realizado en la laptop

### Carpeta y estructura inicial

Se creó y abrió en Visual Studio Code la carpeta:

`C:\QuickOrder`

Se crearon estas carpetas y archivos iniciales:

- `frontend/`
- `backend/`
- `database/`
- `database/migrations/`
- `database/seeds/`
- `database/documentation/`
- `docs/`
- `README.md`
- `.gitignore`

También se prepararon subcarpetas para frontend y backend. La estructura local se vio en una captura del Explorador de Visual Studio Code.

### Inicio del scaffolding de Vite

Se ejecutó desde PowerShell, en `C:\QuickOrder`:

```powershell
npm create vite@latest frontend -- --template react-ts
```

Durante el asistente interactivo se eligió:

- Directorio no vacío: **Ignore files and continue**.
- Linter: **ESLint**.
- Vite DevTools: **No**.
- Instalar con npm y arrancar ahora: **Yes**.

El proceso llegó al mensaje `Installing dependencies with npm`, pero el usuario lo canceló voluntariamente antes de que terminara.

**No está confirmado** si quedaron todas las dependencias instaladas, si el scaffolding terminó por completo o si el servidor puede arrancar. No declarar esta etapa completada hasta comprobar los archivos y ejecutar la instalación/build.

## 4. Estructura inicial creada directamente en GitHub

Se añadieron archivos base para trabajar desde el repositorio, sin sincronizar la laptop:

### Frontend
- `frontend/package.json`
- `frontend/index.html`
- `frontend/vite.config.ts`
- `frontend/tsconfig.json`
- `frontend/src/main.tsx`
- `frontend/src/App.tsx`
- `frontend/src/styles.css`

Se sustituyó la pantalla de bienvenida por una primera estructura navegable: layout administrativo con barra lateral oscura, resumen con métricas ilustrativas, navegación para módulos previstos y vista conceptual de tienda en `/tienda-demo`. Se añadió `react-router-dom` como dependencia. Los módulos secundarios son marcadores de posición; no tienen lógica real ni datos conectados. Los estilos usan CSS propio; Tailwind todavía no está configurado. Se incluyeron reglas responsive y de preferencia de tema del sistema, pendientes de comprobación visual. Se añadieron componentes reutilizables `Button`, `Card`, `Badge`, `PageHeader` y `EmptyState` en `frontend/src/components/ui/`, junto con sus estilos. La página `/productos` ya usa estos componentes y permite buscar, filtrar, crear, editar y eliminar productos, activar/desactivar disponibilidad, y crear/renombrar/eliminar categorías vacías. Se impide eliminar categorías que todavía tienen productos asociados. Todo funciona con estado local temporal y confirmaciones del navegador; los datos se pierden al recargar y todavía no hay persistencia en Supabase. No se ha ejecutado el build.

### Backend
- `backend/package.json`
- `backend/tsconfig.json`
- `backend/src/main.ts`
- `backend/src/app.module.ts`

Es una base mínima de NestJS. Los módulos de negocio, autenticación y conexión con Supabase todavía no están implementados.

### Base de datos y arquitectura
- `database/README.md`
- `docs/ARCHITECTURE.md`

Se creó una propuesta de esquema inicial y una migración SQL versionada para restaurantes, miembros, categorías y productos. Los archivos están en `database/migrations/0001_initial_multi_tenant.sql` y `database/documentation/INITIAL_DATA_MODEL.md`. El SQL todavía no se ha ejecutado ni validado en Supabase.

## 5. Entorno de desarrollo conocido

En una comprobación anterior se mostraron estas versiones:

- Node.js: `v24.14.0`
- npm: `11.9.0`
- Git: `2.53.0.windows.1`

Sistema de trabajo: Windows, PowerShell y Visual Studio Code.

## 6. Próxima sesión: punto exacto de reanudación

No volver a ejecutar a ciegas el generador de Vite: la carpeta `frontend/` ya existe y el asistente pudo haber creado archivos.

1. Continuar desde GitHub: integrar los componentes UI compartidos en Dashboard y páginas de módulos; no solicitar conexión con la laptop mientras siga vigente la preferencia de trabajar desde el teléfono.\n2. Después, desarrollar el primer módulo funcional: productos y categorías.\n3. Cuando exista un entorno de ejecución disponible, instalar dependencias y ejecutar lint/build para verificar el frontend.\n\n### Nota histórica sobre la instalación local\n\nEl siguiente procedimiento corresponde al intento anterior en laptop y no es el paso inmediato mientras se trabaje solo desde el teléfono.\n\n1. Abrir la terminal integrada de Visual Studio Code.
2. Confirmar ubicación con `pwd`; debe ser `C:\QuickOrder`.
3. Inspeccionar el contenido de `frontend`:
   ```powershell
   Get-ChildItem frontend -Force
   ```
4. Comprobar si existen `frontend/package.json`, `frontend/index.html` y `frontend/src`.
5. Si existe `frontend/package.json`, entrar en la carpeta y revisar scripts/dependencias:
   ```powershell
   Get-Content frontend/package.json
   ```
6. Instalar dependencias desde `frontend` con `npm install` y esperar a que finalice; no cancelar salvo que haya un error claro.
7. Ejecutar `npm run dev` y comprobar el frontend en el navegador.
8. Registrar resultado real y actualizar `TODO.md` y este documento.

Si faltan archivos de Vite o el estado quedó inconsistente, diagnosticar antes de regenerar. No borrar la carpeta ni elegir opciones destructivas sin respaldo y confirmación.

## 8. Seguridad y reglas de trabajo

- Nunca guardar secretos, claves privadas, contraseñas ni archivos `.env` en Git.
- Crear un `.env.example` con nombres de variables y valores ficticios/indicativos, nunca secretos reales.
- No exponer claves Supabase de servicio en el frontend.
- Las operaciones privadas de negocio pasan por NestJS.
- El backend valida identidad, pertenencia al restaurante y permisos en cada operación.
- Aplicar Row Level Security (RLS) en PostgreSQL como defensa adicional.
- No confiar en importes, descuentos, permisos ni estados calculados por el navegador.
- No declarar completada una tarea hasta comprobarla.

## 9. Decisiones pendientes

- Confirmar qué documentos fiscales/facturas se necesitan según el país de cada restaurante; recibos básicos y facturación fiscal no son equivalentes.
- Normalizar la lista de monedas y medios de pago. Algunos nombres aportados requieren confirmación: `MXM`, `PDO`, `Guyana (DGY)` y `Posta`. IBAN es un identificador/dato bancario, no una pasarela de pago.
- Definir los límites exactos de los módulos opcionales y su activación por restaurante.
- Precisar reglas fiscales, redondeos, zonas horarias y conversión de monedas sin mezclar saldos de monedas diferentes.

## 10. Regla de continuidad

Al comenzar cada sesión, leer este documento y `TODO.md`. Al terminar:

1. Registrar qué se hizo realmente.
2. Anotar comandos importantes y resultados.
3. Marcar tareas como completadas solo con evidencia.
4. Actualizar el siguiente paso exacto.
5. Actualizar la fecha de última modificación.
