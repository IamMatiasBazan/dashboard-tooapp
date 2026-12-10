# Research: Reorganización de la administración

## Decisions

### Conteo de contactos en Inicio

- **Decision**: Reubicar `pending.contactRequests` desde la cola enlazada a `/contacts` a Métricas generales, sin abrir una nueva consulta.
- **Rationale**: `GET /admin/dashboard/summary` ya devuelve ese conteo; la feature no necesita la pantalla ni una operación nueva.
- **Alternatives considered**: conservar una tarjeta de pendientes con enlace a `/contacts` (contradice la decisión del producto); volver a consultar todos los contactos para contar en Flutter (ineficiente y no autoritativo).

### Reseñas y disponibilidad contextuales

- **Decision**: Abrir detalle contextual desde la cuenta de `/accounts`. Para prestadores, cargar disponibilidad y reseñas al abrir el detalle. Remover las rutas globales `/availability` y `/reviews`, conservando las operaciones actuales de visibilidad/auditoría de reseñas recibidas por prestadores dentro del detalle.
- **Rationale**: El API ya ofrece `GET /admin/providers/:providerProfileId/availability`, `GET /admin/reviews?providerProfileId=...`, `GET /admin/reviews/:reviewId`, `GET /admin/reviews/:reviewId/audit` y `PATCH /admin/reviews/:reviewId/visibility`. El flujo publicado es `CLIENT_TO_PROVIDER`; las reseñas `PROVIDER_TO_CLIENT` están diferidas en Speckit mobile.
- **Alternatives considered**: solicitar nuevas rutas o diseñar una calificación inversa ahora (fuera del alcance aceptado); cargar reseñas/disponibilidad de cada proveedor en la tabla (haría una consulta por fila).

### Localidades

- **Decision**: Crear un destino Localidades de solo lectura con `GET /localities`; mostrar solo las localidades habilitadas y no presentar controles de alta/edición/desactivación.
- **Rationale**: La ruta actual devuelve `id`, `name`, `slug` y no hay rutas administrativas de escritura en API.
- **Alternatives considered**: agregar CRUD en dashboard sin contrato servidor (no permitido); cambiar API/base (no solicitado).

### Membresías

- **Decision**: Mantener el catálogo; permitir editar solo descripción y precio de un nivel existente. Ocultar alta, archivo, asignación y edición de nombre. Mantener monedas Gold/Silver por código estable.
- **Rationale**: El alcance administrativo queda limitado por la decisión del responsable. El endpoint PATCH admite envío parcial de campos existentes.
- **Alternatives considered**: borrar el catálogo o dejar todas las operaciones actuales visibles.

### Marca para web

- **Decision**: Copiar `too_app_mobile/assets/logo/too-wordmark.png` a `assets/branding/too-wordmark.png`; usar el app icon cuadrado aprobado de mobile para favicon/PWA y conservar moneda Gold/Silver local en Membresías.
- **Rationale**: El wordmark horizontal es adecuado para login/shell/Inicio y el app icon conserva reconocimiento en la pestaña/navegador. Las monedas ya están en `dashboard-tooapp/assets/` y coinciden en nombres con mobile.
- **Alternatives considered**: reconstruir el logotipo como texto (inconsistente con el activo aprobado); usar URL de API/R2 (no aporta valor para marca fija).

## Evidence inspected

- `api-tooapp/src/modules/admin-read/admin-read.routes.ts` and schemas/repositories: account, provider availability, provider-received reviews, review detail/audit/visibility, memberships and locality read routes.
- `api-tooapp/src/modules/localities/localities.routes.ts`: only `GET /localities`; no admin write actions.
- `api-tooapp/specs/001-too-api-functional-spec/tasks.md` and `spec.md`: a review is created only for completed contacts; cancelled/not-performed contacts do not produce a review.
- `too_app_mobile/specs/001-flujos-usuario-prestador/{spec.md,plan.md,contracts/provider-panel-ui.md}`: provider reviews are client→provider; provider→user is deferred.
- Dashboard home already parses `pending.contactRequests`; its current presentation links to `/contacts`.
- Dashboard membership screen currently exposes create, archive and assignment actions; `AdminMembershipTier` already parses `code` and the coin widget/assets already exist.
