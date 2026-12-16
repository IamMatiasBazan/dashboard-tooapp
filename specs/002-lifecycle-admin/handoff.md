# Handoff admin — 2026-12-07

> Actualización 2026-12-14: leer [cierre transversal](../../../api-tooapp/docs/session-2026-12-14.md) y [handoff 007](../007-unify-admin-screens/handoff.md). Las lecturas de selfie y matrícula desde Revisión permanecen. Queda aceptación en dashboard con el backend y almacenamiento del entorno elegido.

> Actualización tras implementar: [implementation-2026-12-07.md](implementation-2026-12-07.md). A007–A011 aplicadas en código, formato/análisis sin errores/warnings; A012/A013 pendientes. Las observaciones arquitectónicas inferiores describen el diagnóstico previo; ya existen repository/controller/modelos y selector de prestador/fecha.

Incremento autorizado junto con integración mobile. Feature activa 002-lifecycle-admin; 001-admin-dashboard conserva historial y tareas pendientes. Referencia backend: [sesión API](../../../api-tooapp/specs/013-lifecycle-mvp/session-2026-12-07.md).

## Estado

Código presente de revisión PENDING, detalle, decisiones, licencia, historial, configuración, extensiones y pagos. Ver plan.md para archivos y contracts/api.md para formatos. Ningún endpoint nuevo fue creado por el frontend.

## Decisiones

ADMIN es único rol operativo de este incremento. Aprobación inicia trial desde backend. Correcciones exigen motivo; expectedSubmittedAt protege solicitudes reenviadas. Precios/trial/versión provienen del servidor. No reembolsos ni disputas automáticas. Despliegue final Flutter web desktop; adaptación compacta sigue siendo requisito constitucional.

## Verificación

Solo inspección estática del código y contrato en esta sesión. Se intentó dart format pero CLI falló internamente o quedó sin salida; no acreditar formato/análisis completo ni aceptación web. Compilación informada por el dueño corresponde a app mobile; no extrapolar a dashboard.

## Riesgos y retoma

LifecycleAdminPage no cumple separación UI/datos/modelos; _load mezcla flags de servidor con campos editados; extensión pide UUID/ISO técnicos; errores/reintentos/confirmación y accesibilidad pendientes. Lista de tareas en etapa 2 no ejecutada. No reescribir constitución para justificar código provisional.

Validar revisión/correcciones/aprobación y documentación privada con perfil que complete onboarding; hoy mobile tiene bloqueos conocidos. Para pruebas de API, el dueño informó producción vacía y transferencia manual Linux sin Git. Nunca asumir entorno aislado por URL local.

## Continuidad — 2026-12-08

La revisión de código confirmó que la administración de prestadores está implementada en /provider-reviews (Personas → Revisión de prestadores). La pantalla permite revisar identidad, selfie, perfil e historial y solicitar correcciones o aprobar; “Aprobar y activar trial” usa la decisión administrativa de la API, que actualiza VERIFIED y comienza el trial en la transacción.

No se verificó la ejecución web en Brave, el dominio real de API, CORS ni un perfil aprobado por la UI. Para la próxima sesión: confirmar URL pública de API; ejecutar Flutter Web con --dart-define=TOO_API_BASE_URL=<URL-API> y abrir el servidor local en Brave; validar el origen CORS del puerto local; iniciar sesión con el ADMIN de prueba; aprobar un prestador de prueba desde la cola; comprobar estado y trial, y luego revisar el estado en mobile. No editar verificationStatus directamente en base como sustituto de la acción administrativa. La URL de PostgreSQL no es la URL HTTP de API.

Comandos oficiales de Speckit ejecutados en esta feature: setup-plan.sh --json, setup-tasks.sh --json y check-prerequisites.sh --json --require-tasks --include-tasks. El checker de dashboard no admite --require-spec; su script valida la especificación durante el flujo estándar. No se realizaron pruebas ni aceptación de navegador hoy.
