# Feature 002 — Administración del ciclo de prestadores

Fecha: 2026-12-07. Estado: código inicial presente; aceptación y conformidad arquitectónica pendientes.
Registro retrospectivo del incremento autorizado por el usuario. No reemplaza módulos ni tareas pendientes de 001-admin-dashboard. Pagos estaban fuera de v1 de 001; este incremento los incorpora de forma explícita respaldado por API 013.

## Actores y alcance

Rol ADMIN activo autenticado por Bearer; autorización real en servidor. Consola Flutter web orientada a desktop, adaptable sin ocultar funciones en compactos. No acceso directo a DB ni aprovisionamiento de ADMIN.

- US1: listar prestadores PENDING, revisar identidad, perfil, selfie temporal, matrícula privada e historial; aprobar o pedir correcciones.
- US2: configurar duración del trial, versión/build y flags con motivo auditado; extensión global opcional cuando aumenta duración e individual antes de etapa paga.
- US3: consultar checkouts y pagos externos con importe/estado y alerta de seguimiento manual, paginados y sin ejecutar reembolsos.

## Requisitos y estado

| ID | Requisito | Implementación observada |
|---|---|---|
| A-FR001 | Cola real, paginada y detalle ADMIN | Presente en provider_reviews |
| A-FR002 | Decisión con UUID, PENDING y fecha esperada; correcciones con motivo obligatorio | Presente; conflicto/reintento funcional pendiente |
| A-FR003 | Selfie y licencia con acceso temporal privado; lectura licencia auditada servidor | URL temporal/red y acción licencia presentes; navegador real pendiente |
| A-FR004 | Settings desde API; motivo; extensión global explícita sin acortar | Formulario presente |
| A-FR005 | Extensión individual con perfil, nueva fecha y motivo | UUID/ISO manuales actuales; usabilidad/validación pendientes |
| A-FR006 | Pagos paginados con moneda, importe en centavos convertido y alerta | Lectura presente; aceptación pendiente |
| A-FR007 | UI/datos/estado/modelos separados; errores/403/409 comprensibles y confirmaciones pertinentes | Parcial; incumplimiento de capas en settings/pagos |
| A-FR008 | Adaptación, teclado y tokens comunes | Verificación pendiente |

Aceptar al completar revisión→correcciones→reenvío→aprobación con un solo trial, settings/extensiones auditadas e importes reales; doble envío/conflicto no se presenta como éxito.

## Fuera de alcance

Reembolsos, resolución automática de disputas, cambios de acceso por pago, inbox, jobs, edición de DNI, alta de ADMIN y creación de endpoints/modelos inferidos de una pantalla.

## Evidencia

Backend principal fue aceptado por HTTP por el dueño; no equivale a prueba del dashboard. No hay aceptación web completa ni revisión visual/teclado registrada para esta feature.

## Incremento Speckit — Avatar único (2026-12-10)

La selfie de onboarding es la foto de perfil única de clientes y prestadores. Administración ve esa misma imagen durante la revisión mediante un enlace temporal autorizado por la API. El dashboard no guarda URLs ni lee objetos directamente de R2; al recargar el detalle solicita una presentación vigente.
