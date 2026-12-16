# Contexto de retoma — 2026-12-15

- Feature activa: [008-admin-experience-consistency](../../specs/008-admin-experience-consistency/spec.md), creada con el comando oficial `create-new-feature.ps1`; `setup-plan.ps1`, `setup-tasks.ps1` y `check-prerequisites.ps1` ejecutaron correctamente.
- Alcance acordado: navegación por `Sección > Pantalla`, patrón de listas basado en Cuentas, área de resultados a altura disponible con filas estables, refresco autoritativo tras ediciones, Pagos independiente y configuración del trial en Membresías.
- Estado: parte de navegación, ruta Pagos, settings en Membresías y composición base ya iniciada. Aceptación visual y varios flujos de edición siguen pendientes. No se ejecutaron pruebas.
- Criterio visual agregado por el responsable: las listas usan un buscador global con máximo de 360 px al lado de filtros en desktop; en ancho compacto, buscador de ancho completo encima de filtros. Cuentas muestra Disponibilidad solo al seleccionar Prestadores. Cuentas y Categorías consultan al API con paginación; el API de cuentas busca nombre, correo y teléfono, pero no DNI.
- Implementación de esta refinación: AdminListWorkspace coloca búsqueda y filtros en la barra responsive; Cuentas, Categorías y Reportes proveen los controles compartidos; las pantallas tabulares usan la acción de actualización del encabezado. Pendientes: aceptación visual del responsable, formato/análisis del SDK local y brechas previas de diálogos/avatar.
- Refinación de Categorías: se retiró la tarjeta de unificación superior; cada categoría pendiente ofrece Unificar en su menú de tres puntos si hay destinos aprobados. Nueva categoría comparte la barra de búsqueda/filtros y Actualizar queda junto al título. Se conserva selector, confirmación, operación de API y refresco; falta la aceptación visual en T011.
- Dependencia confirmada en API: `/admin/accounts` no entrega avatar firmado; Cuentas mantiene respaldo neutral hasta que exista contrato autorizado. Revisión sí entrega una URL temporal en detalle.
- Preservar los cambios locales preexistentes listados por `git status`; evitar sobrescribirlos. No usar acceso directo a la base.

## Contexto de retoma — 2026-12-14 (histórico)

- Punto de entrada: [cierre transversal](../../../api-tooapp/docs/session-2026-12-14.md), [bitácora de retiros](../../../api-tooapp/docs/endpoint-audit-removals.md) y [handoff 007](../../specs/007-unify-admin-screens/handoff.md).
- El puntero actual sigue en 007. Cuentas es la entrada unificada; los listados separados de Usuarios y Prestadores se retiraron. El lifecycle administrativo de la feature 002 sigue vigente para aprobación y medios privados.
- T013 sigue abierto para aceptación en el dashboard contra la API y R2 del entorno elegido. Las pruebas del emulador mobile no validan CORS ni el flujo web de revisión.

## Contexto anterior — histórico

Próxima tarea acordada: auditoría estática de cada ruta de API y contraste con dashboard y mobile. No iniciada. Leer la guía central en `api-tooapp/docs/endpoint-audit-next-session.md` desde la raíz común TOO APP.

El cierre visual de administración está en `dashboard-tooapp/specs/007-unify-admin-screens/session-2026-12-10.md`; reglas vigentes en `dashboard-tooapp/docs/design/visual-system.md` y su constitución 1.2.0. Queda aceptación visual de todas las pantallas pendiente. No confundir inspección estática con ejecución real. Preservar cambios locales y feature activa de cada repositorio. Usar UTF-8 explícito.

No ejecutar operaciones de base de datos: seguir las restricciones constitucionales locales. El inventario futuro debe distinguir ausencia de consumidor identificado de endpoint definitivamente inutilizado, y revisar webhooks/integraciones además de Flutter.
