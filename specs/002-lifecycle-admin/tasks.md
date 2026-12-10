# Tareas — Lifecycle admin

Fecha: 2026-12-07. [x] en etapa 1 identifica código existente documentado; no acredita aceptación.

## Etapa 1 — Implementación presente

- [x] A001 Añadir rutas y navegación para revisión de prestadores y ciclo/pagos/trials.
- [x] A002 Añadir lista PENDING paginada, detalle de identidad/perfil/selfie y requisitos.
- [x] A003 Añadir aprobación/correcciones con motivo y control de estado/fecha esperados.
- [x] A004 Añadir consulta explícita de licencia privada e historial de revisión.
- [x] A005 Añadir settings, extensión individual y lectura de pagos con alerta manual/paginación.
- [x] A006 Ampliar trazabilidad y registrar contratos, evidencias, límites y backlog.

## Etapa 2 — Mejoras autorizadas

Ver [implementation-2026-12-07.md](implementation-2026-12-07.md). A007–A011 implementadas en código y analizadas sin errores/warnings; A012/A013 requieren aceptación visual/funcional.

- [x] A007 [Alta] Separar HTTP/mapas de LifecycleAdminPage en data/models/estado; completar modelos de detalle y compartir UUID (Constitución V, A-FR007).
- [x] A008 [Media] Independizar carga de settings/pagos y estado sucio; no mezclar valores locales con flags recargados al paginar (A-FR004).
- [x] A009 [Media] Sustituir UUID/ISO manual por selección de perfil y fecha con zona; validar entradas y motivo antes de enviar (A-FR005).
- [x] A010 [Alta] Revisar confirmaciones, errores y conflictos/reintentos idempotentes; conservar commandId lógico; controlar modal/callback después de dispose (A-FR002, A-FR007).
- [x] A011 [Media] Garantizar acción de acceso a licencia aun con bloqueo de popups y expiración; normalizar errores de licenseUrl (A-FR003).
- [ ] A012 [Media] Aplicar layout/tokens comunes y revisar tablas/modales compactos, foco, teclado, escalado (A-FR008).
- [ ] A013 [Alta] Registrar análisis/formato y aceptación coordinada backend/mobile/admin con los escenarios de quickstart (A-FR001–008).

El usuario autorizó implementar después de documentar. No cerrar T110 u otras tareas abiertas de 001 por este incremento.

## Etapa 3 — Aceptación web coordinada — 2026-12-08

- [ ] A014 Ejecutar en Brave el dashboard Flutter Web apuntando a la URL pública confirmada de la API con TOO_API_BASE_URL; verificar CORS para el origen local/deployment, iniciar sesión ADMIN, revisar perfil PENDING, solicitar correcciones con motivo y/o aprobar el perfil de prueba mediante “Aprobar y activar trial”. Confirmar recarga de la cola, VERIFIED, trial iniciado una sola vez y revisión de estado desde mobile; documentar resultados y límites. No usar mutaciones directas de base de datos para sustituir la revisión. Ver specs/002-lifecycle-admin/quickstart.md, handoff y API session-2026-12-08.md.

## Speckit amendment — unified avatar review

- [ ] A015 Confirm provider-review detail uses the common API presentation of the single confirmed User avatar, handle a refreshed temporary URL and preserve explicit missing/failed-image states in `lib/src/features/provider_reviews/`.
- [ ] A016 Record owner acceptance that CLIENT/PROVIDER onboarding selfie is the same image reviewed by ADMIN and no permanent signed URL is stored by the dashboard.
