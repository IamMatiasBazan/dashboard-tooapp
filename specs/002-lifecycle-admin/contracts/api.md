# Contratos de administración lifecycle

Fecha: 2026-12-07. ADMIN autenticado/activo y autorización servidor.

| Ruta | Contrato |
|---|---|
| GET /admin/provider-reviews?status=PENDING&page&limit | {data:{items,total,page,limit}}; user, primaryCategory, verificationStatus, submittedAt |
| GET /admin/provider-reviews/:id | {data:{status,missingFields,editableFields,submittedAt,reviewedAt,reason,profile,identity,avatar,history}} |
| POST /admin/provider-reviews/:id/decision | commandId UUID, expectedStatus=PENDING, expectedSubmittedAt ISO exacto, decision APPROVE/REQUEST_CORRECTIONS; reason obligatorio para correcciones |
| GET /admin/providers/:id/license | {data:{url,expiresAt}} o data null; acceso auditado |
| GET /admin/settings | trialDurationDays,appVersion,isUpdateRequired,isVersionCheckActive,updatedAt dentro de data |
| PATCH /admin/settings | commandId,trialDurationDays,extendActiveTrials,reason; versión y flags opcionales |
| POST /admin/providers/:id/trial-extension | commandId,newEndsAt ISO con zona,reason; no etapa paga, nueva fecha posterior; validación servidor |
| GET /admin/payments?page&limit | {data:{items,total,page,limit}}; intentos y transacciones, amountMinor/currency, externalPaymentId, requiresManualReview, cobertura |

No asumir que cada fila de pagos es una transacción verificada: hay intentos sin externalPaymentId. Precios en amountMinor se convierten /100 para mostrar. Lecturas de lifecycle no usan el formato paginado antiguo {data:[],total}. Errores {error:{code,message}}; 401 expira sesión, 403 acceso denegado y 409 exige actualización/conflicto. URLs de medios expiran; no almacenar enlaces como permanentes.

Backend inicia trial dentro de aprobación y valida cada extensión/settings. La UI no decide importes ni concede cobertura. No existe acción administrativa de reembolso en el MVP.
