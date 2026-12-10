# Quickstart: Reorganización de la administración

## Prerequisites

- Run the Flutter web dashboard with `TOO_API_BASE_URL` pointing to the intended API and use an authenticated ADMIN account.
- Use existing test/acceptance data only; do not edit database rows directly.

## Acceptance scenarios

1. Open Inicio: `Contactos pendientes` appears in Métricas generales with the value from the dashboard summary and has no route to a contacts screen.
2. Inspect the navigation: Contactos, Reseñas and Disponibilidad are absent; Localidades is present. Onboarding `Revisión de prestadores` remains present and unchanged.
3. Open a client account detail: no work-availability panel or unsupported received-review flow is shown.
4. Open a provider account detail: availability appears with loading/error states; received `CLIENT_TO_PROVIDER` reviews appear with pagination, review detail/audit and the current visibility action.
5. Open Localidades: only enabled API results are listed; there are no create/edit/disable controls.
6. Open Membresías: each tier can be inspected; Gold/Silver show their coins. Existing tier edit exposes description and price only. Confirm there are no create, archive, assign, or name-edit controls.
7. Inspect login, desktop navigation, compact navigation, Home and browser tab/app metadata: the approved TÖÖ wordmark/app icon is used proportionally. Gold/Silver images remain local and legible.
8. Check network failures and empty results in Home, account detail, Localidades and Membresías; no missing result should become a fabricated zero or success message.
9. In a provider account detail, review current trial and paid coverage dates. For an eligible unpaid trial, extend to a later date, enter a reason and confirm; verify that API response is successful and the displayed date updates. Paid profiles and profiles without a started trial cannot use the action.
10. Open Trials y pagos: verify the default trial duration for new trials and payments remain available, while version/build, version-enforcement and global active-trial extension controls are absent. Individual extension must not appear there.

## Scope note

The contact follow-up prompt for a future/scheduled work date and the provider→client rating flow are not part of this dashboard increment. Existing product specs mark provider→client reviews as deferred; any change to those flows requires revisiting mobile/API contracts separately.
