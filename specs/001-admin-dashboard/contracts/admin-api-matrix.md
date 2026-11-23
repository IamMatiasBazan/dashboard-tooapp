# Matriz API–Dashboard: Inicio operativo

Revisada el 2026-11-23 contra el código actual de `api-tooapp` y el router Flutter de `dashboard_tooapp`. La fuente de verdad de permisos y DTOs es el API; esta matriz no autoriza capacidades adicionales.

| Dato/acción de Inicio | API y semántica verificada | Protección | Destino Flutter existente | Estado/límite |
|---|---|---|---|---|
| Prestadores por verificar | `GET /admin/dashboard/summary?periodDays=7|30`, `pending.providersToVerify`; cuenta `ProviderProfile.verificationStatus=PENDING`. El DTO del resumen contiene el total. | `authenticate` + `requireRole('ADMIN')` | `/accounts?accountType=PROVIDER` | La pantalla unificada y el DTO `AdminAccount` no exponen estado de verificación. Solo se enlaza al listado; no aprobar/rechazar ni afirmar que un prestador está verificado. |
| Reseñas reportadas | `pending.reportedReviews`; cuenta reseñas distintas con al menos un reporte asociado no resuelto (`Report.isResolved=false`). | `authenticate` + `requireRole('ADMIN')` | `/reports` | `/admin/reports` lista reportes individuales. El total agregado mide reseñas distintas y no se equipara uno a uno con filas del listado. |
| Contactos pendientes | `pending.contactRequests`; cuenta `ContactIntent.status=PENDING`. | `authenticate` + `requireRole('ADMIN')` | `/contacts` | `/admin/contact-intents` lista contactos con filtro `status=PENDING`; la interfaz dice solicitudes de contacto, no mensajes de chat. |
| Usuarios registrados | `totals.registeredUsers`; cuentas `CLIENT` y `PROVIDER`, excluye `ADMIN`/`SUPPORT`. | `authenticate` + `requireRole('ADMIN')` | No clicable | Mostrar debajo de pendientes. |
| Prestadores activos | `totals.activeProviders`; perfiles cuya cuenta asociada tiene `User.isAccountActive=true`, sin condición de disponibilidad. | `authenticate` + `requireRole('ADMIN')` | No clicable | Mostrar debajo de pendientes. |
| Altas recientes | `growth.newUsers`, `growth.newProviders`, periodo 7/30 días (`periodDays`, default 7). | `authenticate` + `requireRole('ADMIN')` | No clicable | Mostrar debajo de pendientes con selector existente respaldado. |
| Servicios publicados | `totals.publishedServices` suma asociaciones primaria/secundaria con categorías aprobadas y activas. | `authenticate` + `requireRole('ADMIN')` | Ninguno | Excluido de Inicio porque no representa entidades de servicios publicados. |
| Aprobar/rechazar prestador | No hay operación API que cambie `verificationStatus`; `PATCH /admin/providers/:providerProfileId` no ofrece esa mutación. El listado de prestadores tampoco devuelve el estado. | No aplica | Ninguno | No disponible y fuera de esta entrega. Requiere decisión y contrato API futuros. |

## Estado de G4

G4 queda desbloqueado e implementado para el resumen de solo lectura: el endpoint, DTO, conteos pendientes y guard `ADMIN` existen y la portada los consume. Los tests widget mock verifican jerarquía, los tres destinos, exclusión de `publishedServices`, loading/error/401/403/empty, semántica/teclado y reflow en 767, 768, 1199 y 1200 px. La falta de campo y mutación de verificación permanece como limitación, pero no bloquea mostrar el conteo ni enlazar al listado. No se ejecutó una revisión manual en navegador.
