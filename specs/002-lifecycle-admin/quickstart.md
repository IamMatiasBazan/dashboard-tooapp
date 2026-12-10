# Validación pendiente — Admin lifecycle

Fecha: 2026-12-07. No hay ejecución acreditada de estos pasos en esta feature.

1. Cargar sesión ADMIN; comprobar 401/403 y rutas /provider-reviews, /lifecycle-admin.
2. Leer cola vacía/con datos y paginación; abrir detalle, selfie temporal y licencia bajo acceso auditado; revisar historial.
3. Pedir correcciones con motivo, reenviar desde mobile, actualizar y aprobar; conflicto si submittedAt cambia; aprobación repetida no inicia otro trial.
4. Configurar duración/versión con motivo; aumento con/sin extensión global, reducción sin acortar existentes.
5. Extender perfil individual y comprobar rechazo para fecha menor, etapa paga o checkout pendiente según reglas backend.
6. Leer pagos/intentos con estados, centavos/moneda y alerta manual; error nunca muestra cero inventado.
7. Paginar pagos mientras settings tiene cambios locales; no perderlos ni mezclar flags.
8. Revisar expiración de enlaces, bloqueos de popup, cierre de modal durante petición y errores de red.
9. Verificar análisis/formato y pruebas pertinentes; desktop/compacto, foco/teclado, texto ampliado y confirmaciones.

No operar la DB desde el agente ni ejecutar pagos para documentar. La aceptación HTTP principal del backend no cubre estos recorridos web.

## Próxima aceptación manual: aprobación de prestador desde Brave

Confirmar primero la URL pública HTTP(S) de la API. No usar el host de PostgreSQL como TOO_API_BASE_URL. Desde PowerShell, ubicado en dashboard-tooapp, iniciar el servidor Flutter Web en un puerto local pasando el dominio de API:

~~~powershell
flutter run -d web-server --web-hostname 127.0.0.1 --web-port 8081 --dart-define=TOO_API_BASE_URL=https://DOMINIO-REAL-DE-LA-API
~~~

Abrir http://localhost:8081 en Brave. El servidor API debe permitir en CORS el origen exacto http://localhost:8081; si se aloja el dashboard, permitir el origen HTTPS publicado del dashboard. TOO_API_BASE_URL se compila como valor de entorno Flutter y el default local es http://localhost:3000.

1. Iniciar sesión con el usuario ADMIN de prueba existente.
2. Navegar a Personas → Revisión de prestadores (/provider-reviews) y actualizar la cola PENDING.
3. Abrir una solicitud de prueba; revisar identidad, selfie, perfil, requisitos y el historial disponible.
4. Aprobar mediante “Aprobar y activar trial” (o pedir correcciones con motivo si ese es el escenario).
5. Comprobar respuesta confirmada por API/UI: VERIFIED, trial iniciado en el momento de aprobación, la cola se actualiza. No editar el campo directamente en la DB: eso no ejecuta la transacción que arranca el trial.
6. Verificar que el permiso WORK solo esté disponible si cuenta, identidad, selfie y cobertura de trial/suscripción también son elegibles. La aprobación no enciende isAvailable; disponibilidad es un estado distinto.
7. Volver al móvil y comprobar que el estado de cuenta se actualiza. Registrar destino sin credenciales, resultado, captura sin PII y fallos CORS/red.

La ejecución no está acreditada todavía. flutter run local en Brave usa un origen local aunque consuma una API real. No usar esta receta como confirmación de producción hasta sustituir el placeholder por el dominio real y validar CORS.
