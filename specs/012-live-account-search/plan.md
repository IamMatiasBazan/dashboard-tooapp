# Plan de búsqueda de Cuentas

## Technical Context

Flutter y Dart. `AccountsPage` usa `AdminAccountFilters`, `FutureBuilder` y `GET /admin/accounts` con `q` de hasta 100 caracteres. El servidor busca nombre, correo y teléfono. El cambio usa ese mismo contrato.

## Constitution Check

Conservar la autorización, la consulta remota y la paginación. Mantener los filtros y estados visuales vigentes.

## Implementation

- En `lib/src/features/accounts/presentation/accounts_page.dart`, mantener la consulta aplicada separada de la edición en el campo. Esperar 300 ms tras la última tecla con tres o más caracteres. Enter puede aplicar la consulta válida inmediatamente.
- Al bajar del umbral, cancelar la espera y quitar inmediatamente un filtro de texto ya aplicado. No volver a consultar por texto mientras el filtro aplicado siga vacío.
- Al aplicar una consulta, volver a página uno y entregar al `FutureBuilder` el nuevo futuro. Su suscripción a la última consulta aplicada descarta resultados de futuros anteriores. Los filtros explícitos cancelan el temporizador y pueden aplicar de inmediato el texto vigente si alcanza el umbral. Cancelar el temporizador al cerrar.
- La paginación y la actualización usan la consulta aplicada. El límite de 100 caracteres se aplica al campo de entrada.

## Verification

Extender pruebas de widget de Cuentas con un reloj controlado y respuestas simuladas que lleguen fuera de orden.
