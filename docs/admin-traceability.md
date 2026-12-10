# TÖÖ Admin Dashboard: trazabilidad API

Actualización lifecycle 2026-12-07: [contexto 002](../specs/002-lifecycle-admin/handoff.md), [contratos](../specs/002-lifecycle-admin/contracts/api.md) y [tareas pendientes](../specs/002-lifecycle-admin/tasks.md). Rutas incorporadas no equivalen a aceptación completa; settings/pagos aún tienen deuda de arquitectura y validación.

Contrato revisado el 2026-11-23 contra `/Users/matybazan/Documents/api-tooapp`. La API monta rutas en raíz. El cliente envía JWT Bearer; llamadas web no usan cookies ni CSRF. Las rutas admin requieren rol `ADMIN` en servidor.

## Formatos de respuesta

- Detalle y mutaciones envueltos como `{ data: DTO }`.
- Listados paginados como `{ data: { items, total, page, limit } }` o, en endpoints anteriores, `{ data: DTO[], total, page, limit }`.
- Listas simples como `{ data: DTO[] }`.
- Errores esperados se transforman a `ApiFailure`; `401` expira la sesión, `403` indica falta de acceso y `409` requiere actualización.

## Módulos expuestos

| Ruta Flutter | Lectura API | Escrituras API | Restricciones |
|---|---|---|---|
| `/` | `GET /admin/dashboard/summary?periodDays=7|30` | Ninguna | Requiere ADMIN en servidor; muestra pendientes primero, métricas válidas debajo y enlaces a listados. Excluye `publishedServices`; revisar `specs/001-admin-dashboard/contracts/admin-api-matrix.md`. |
| `/reports` | `GET /admin/reports` | `PATCH /admin/reports/:id/resolve` | Sin asignación, notas, reapertura ni borrado. |
| `/categories` | `GET /admin/categories` | `POST`, `PATCH`, `PATCH /:id/active`, `POST /unify` | Mantener transiciones aprobadas; no mostrar aprobación/rechazo si la API no lo permite. |
| `/accounts` | `GET /admin/accounts` con filtro `accountType=PROVIDER` | Ninguna desde la lista conjunta | Solo lectura; no incluye estado de verificación. Sin alta, cambio de rol, DNI, hashes ni tokens. |
| `/contacts` | `GET /admin/contact-intents`, detalle | `PATCH /admin/contact-intents/:contactIntentId/status` | Filtros `status`, `providerProfileId`, `categoryId`, `clientId`; transitions aprobadas; no descripción libre en listado. |
| `/reviews` | `GET /admin/reviews`, detalle y auditoría | `PATCH /admin/reviews/:reviewId/visibility` | Motivo obligatorio de 1–500 caracteres; ocultar/restaurar sin editar/borrar. |
| `/provider-reviews` | `GET /admin/provider-reviews?status=PENDING`; detalle con identidad, selfie temporal, perfil e historial | `POST /admin/provider-reviews/:providerProfileId/decision` | Decisión idempotente con UUID, estado/fecha esperados; las correcciones exigen motivo; aprobar inicia trial atómicamente. |
| `/lifecycle-admin` | `GET /admin/settings`, `GET /admin/payments` | `PATCH /admin/settings`, `POST /admin/providers/:providerProfileId/trial-extension` | Cambios de configuración y extensiones con UUID y motivo auditado; pagos solo lectura, sin resolver disputas ni ejecutar reembolsos. |
| `/availability` | `GET /admin/providers/:providerProfileId/availability` | Ninguna | Localidad/resumen solamente; sin geometrías ni edición. |
| `/memberships` | `GET /admin/membership-tiers`, detalle; lista admin de prestadores | `POST /admin/membership-tiers`, `PATCH /admin/membership-tiers/:tierId`, `PATCH /:tierId/archive`, `PATCH /admin/providers/:providerProfileId/membership` | Filtro `isArchived=false`; omitir filtro para incluir ambos; asignación usa `{tierId}`. |

Paginated admin-read responses use server `page/limit` and `data/total`; simple reads return `{data: list}`. Client-side pagination is used only where the endpoint does not return paginated metadata. No dashboard control depends on a local mock.

La lista de rutas y restricciones sigue el alcance aprobado en `specs/001-admin-dashboard/spec.md`. El estado de migración/API se registra en el [API traceability document](../../api-tooapp/docs/admin-traceability.md).
