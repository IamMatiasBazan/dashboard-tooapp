# Plan y arquitectura — Lifecycle admin

Fecha: 2026-12-07. Documentación retrospectiva del código y del siguiente paso.

Actualización: [implementation-2026-12-07.md](implementation-2026-12-07.md) registra la aplicación del diseño objetivo, separación HTTP/modelos/controller, formularios independientes y confirmaciones. Los apartados de código original/NO conforme documentan el punto de partida; aceptación visual y coordinada permanecen abiertas.

## Archivos presentes

- lib/src/features/provider_reviews/data/provider_reviews_repository.dart: DTOs de lista/detalle, repository API, UUID.
- lib/src/features/provider_reviews/presentation/provider_reviews_page.dart: cola paginada de 100, detalle modal, selfie, licencia, auditoría y decisiones.
- lib/src/features/lifecycle_admin/presentation/lifecycle_admin_page.dart: settings, extensión individual y pagos de 20 por página; HTTP/maps/UUID hoy dentro del State.
- lib/src/app/router/admin_router.dart y layout/admin_scaffold.dart: rutas /provider-reviews y /lifecycle-admin, opciones de navegación.
- docs/admin-traceability.md: matriz ampliada. ApiClient/session existentes gestionan Bearer/refresh y ApiFailure.

La decisión transporta expectedSubmittedAt exacto y expectedStatus=PENDING. UUID por llamada; desactiva botones mientras está ocupada, pero aún necesita recuperación idempotente de reintentos lógicos. Aprobación se deshabilita si detail.missingFields no está vacío. Licencia se consulta bajo acción explícita, API audita acceso y devuelve URL temporal; window.open tras await puede ser bloqueado por navegador, validar interacción y no exponer internamente tokens de sesión.

## Diseño de segundo paso

- Separar modelos en models/, acceso HTTP en data/ y estado/control de formularios de presentación. Reutilizar ApiClient y no exponer Dio bruto para saltar normalización de errores.
- Independizar settings y pagos: paginar pagos no debe reescribir flags de un formulario en edición. Agregar estado sucio/carga/guardado y refresh coherente.
- Selección de prestador respaldada por API y entrada fecha con zona explícita para extensión; sin UUID/ISO manual como flujo final.
- Compartir UUID en core/utils y conservar commandId por acción pendiente/reintento.
- Reutilizar AdminFormLayout/AdminTheme y patrones de confirmación para acciones importantes. Validar viewport, teclado, foco y cierre del modal durante petición.
- Mantener detalle/auditoría/URLs temporales separados; no copiar reglas de aprobación ni cobertura a Flutter.

## Constitution check

I–III: operaciones respaldadas por API y rol ADMIN en servidor. No inferir autenticación desde menú.
V: NO conforme en LifecycleAdminPage: HTTP/JSON en widget; DTOs de provider_reviews dentro del repository y mapas sin modelo completo. Registrar deuda, no declarar excepción aprobada.
VI–VIII: layouts/accesibilidad/confirmaciones y estados aún requieren validación.
X: análisis/formato y pruebas pertinentes no acreditados como aprobados.
La constitución contiene notas de descubrimiento antiguas sobre ausencia de ADMIN y dependencias: son antecedentes; contratos de API actual y esta feature documentan evidencia nueva, sin reescribir principios de gobierno.

## Referencias

[API 013](../../../api-tooapp/specs/013-lifecycle-mvp/contracts/api.md), [mobile](../../../too_app_mobile/specs/013-lifecycle-mobile/handoff.md). No cambios de schema, SQL, migraciones ni lógica de dominio en este alcance.

## Speckit amendment — avatar review

Continue using the API's authorized temporary avatar presentation for provider review. Confirm the detail DTO is sourced from `User.avatarObjectKey` and represents the same onboarding/profile image used by the app; do not persist or reconstruct signed URLs in Flutter. Reload review detail to refresh an expired URL, and keep the empty/error fallback clear.
