# Contexto Spec Kit — Administración

## Retoma 2026-12-15

La feature activa es [008-admin-experience-consistency](008-admin-experience-consistency/spec.md); su [plan](008-admin-experience-consistency/plan.md), [investigación](008-admin-experience-consistency/research.md), [guía de aceptación](008-admin-experience-consistency/quickstart.md) y [tareas](008-admin-experience-consistency/tasks.md) gobiernan la unificación de administración. El puntero `.specify/feature.json` apunta a 008. La guía visual global también registra la barra compartida: buscador máximo de 360 px junto a filtros en desktop, y buscador de ancho completo sobre filtros en ancho compacto.

Se inició la reorganización de navegación, el patrón común de listas, la separación de Pagos y la inclusión de settings del trial en Membresías. Las tareas abiertas siguen pendientes de implementación y aceptación. Se preservan cambios locales anteriores en el dashboard.

## Retoma 2026-12-14

El puntero actual es [007-unify-admin-screens](007-unify-admin-screens/handoff.md). [002-lifecycle-admin](002-lifecycle-admin/handoff.md) sigue como contexto funcional del ciclo. Consultar el [cierre de los tres repositorios](../../api-tooapp/docs/session-2026-12-14.md); los punteros distintos mencionados abajo son históricos.

- Trabajo actual: [002-lifecycle-admin](002-lifecycle-admin/handoff.md), integración API 013, registrada 2026-12-07. Implementación parcial, aceptación y correcciones pendientes.
- Base e historial: [001-admin-dashboard](001-admin-dashboard/plan.md). Conservar sus tareas abiertas, incluida validación visual.
- Trazabilidad de endpoints: [docs/admin-traceability.md](../docs/admin-traceability.md).
- La feature 002 amplía explícitamente v1 con pagos/settings/revisión respaldados por backend actual. Las exclusiones históricas de pagos en 001 no describen este incremento.
- .specify/feature.json apunta a 002 para retomar este trabajo; no implica rama Git creada, comando de implementación ejecutado ni conformidad completa.
