# QuickOrder — TODO

Leyenda: [ ] pendiente · [x] completada y verificada · [~] en curso

## A. Documentación y control del proyecto

- [x] Crear documentación inicial del proyecto en GitHub.
- [x] Registrar decisiones funcionales y tecnológicas conocidas.
- [x] Registrar el punto exacto donde se detuvo la instalación de Vite.
- [x] Crear skills propias para continuidad, documentación y seguridad.
- [ ] Revisar y mantener este TODO al final de cada sesión.
- [ ] Crear convenciones de commits, ramas y pull requests.

## B. Entorno local y frontend

- [x] Instalar/verificar Node.js, npm y Git en Windows.
- [x] Crear carpeta local `C:\QuickOrder`.
- [x] Crear estructura inicial de carpetas frontend/backend/database/docs.
- [~] Generar proyecto React + TypeScript con Vite; el asistente se inició, pero se canceló durante `Installing dependencies with npm`.
- [ ] Inspeccionar `frontend/` y confirmar que el scaffolding está completo.
- [ ] Ejecutar `npm install` en frontend y esperar a que finalice.
- [ ] Ejecutar `npm run dev` y comprobar la página en el navegador.
- [ ] Configurar Tailwind CSS.
- [ ] Definir sistema de diseño, tipografía, colores y componentes base.
- [ ] Implementar diseño responsive y verificar modo claro/oscuro.

## C. Backend

- [ ] Crear proyecto NestJS dentro de `backend/`.
- [ ] Configurar validación, manejo de errores, configuración y logs.
- [ ] Integrar Supabase Auth y validación de JWT.
- [ ] Crear módulos NestJS y límites entre dominios.
- [ ] Implementar autorización por restaurante, rol y permiso.
- [ ] Crear pruebas unitarias y de integración.

## D. Base de datos

- [ ] Crear proyecto Supabase para QuickOrder.
- [ ] Diseñar esquema PostgreSQL multi-tenant.
- [ ] Crear migraciones versionadas.
- [ ] Definir políticas RLS y probar aislamiento entre restaurantes.
- [ ] Crear datos semilla de desarrollo.
- [ ] Diseñar respaldos manuales y procedimiento de restauración.

## E. Funcionalidad de negocio

- [ ] Registro, inicio de sesión y recuperación de acceso.
- [ ] Alta de restaurante y onboarding guiado omitible.
- [ ] Usuarios, roles y permisos.
- [ ] Configuración y personalización de tienda pública.
- [ ] Categorías, productos, imágenes y disponibilidad.
- [ ] Carrito y checkout para entrega y recogida.
- [ ] Pedidos, estados, seguimiento y notificaciones.
- [ ] Métodos de pago y monedas configurables, tras normalizar términos.
- [ ] Clientes, direcciones e historial opcional.
- [ ] Inventario de productos terminados e ingredientes.
- [ ] Recetas, proveedores, compras y movimientos de inventario.
- [ ] Cupones manuales y promociones automáticas.
- [ ] Niveles de fidelización.
- [ ] Repartidores propios y asignación de entregas.
- [ ] Analítica y apartado de ganancias con permisos.
- [ ] Búsqueda global con filtrado por permisos.
- [ ] Módulo opcional de reservas, mesas y pedidos en local.
- [ ] Módulo opcional de caja.
- [ ] Definir recibos y requisitos de facturación fiscal.

## F. Calidad, publicación y operación

- [ ] Pruebas de flujos completos de cliente y restaurante.
- [ ] Pruebas de seguridad multi-tenant y autorización.
- [ ] Pruebas responsive y de accesibilidad.
- [ ] Verificar rendimiento, errores y estados vacíos.
- [ ] Configurar CI en GitHub Actions.
- [ ] Preparar variables de entorno de producción.
- [ ] Desplegar backend/frontend en Render según arquitectura final.
- [ ] Configurar Supabase de producción y dominios.
- [ ] Documentar instalación, despliegue, mantenimiento y recuperación.

## Siguiente acción inmediata

**Inspeccionar la carpeta frontend antes de continuar.** En la terminal integrada de VS Code, desde `C:\QuickOrder`, ejecutar:

```powershell
Get-ChildItem frontend -Force
```

No repetir `npm create vite` ni borrar archivos hasta revisar ese resultado.
