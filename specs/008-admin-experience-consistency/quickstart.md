# Quickstart: Aceptación de consistencia administrativa

## Prerequisites

- Flutter SDK compatible with `pubspec.yaml`.
- Dashboard repository at the feature implementation revision.
- A test API base URL confirmed as HTTP(S), an authorized ADMIN test account, and R2/CORS configured for the browser origin when reviewing private images.
- Do not use a PostgreSQL URL as `TOO_API_BASE_URL`. Do not use direct database edits or real payment actions as substitutes for UI acceptance.

## Run in Brave

From `dashboard-tooapp` in PowerShell:

```powershell
flutter run -d web-server --web-hostname 127.0.0.1 --web-port 8081 --dart-define=TOO_API_BASE_URL=https://DOMINIO-REAL-DE-LA-API
```

Allow `http://localhost:8081` as the API CORS origin, then open `http://localhost:8081` in Brave and sign in with the ADMIN test account. For a local API, replace the define with `http://localhost:3000` and start that API separately.

## Acceptance walkthrough

1. **Navigation**: verify Inicio under Principal, Reportes under Personas, Memberships with trial configuration, and standalone Pagos under Principal. Confirm every app bar displays `Sección > Pantalla`; Operaciones is absent. Repeat with compact viewport and keyboard navigation.
2. **Shared lists**: compare Accounts/Cuentas de usuario, Categories, Localities, Memberships, Reports, Payments, and Provider Reviews. Verify common title/refresh placement and table styling. Where search and filters exist, confirm the 360 px search cap and side-by-side toolbar on desktop, then full-width search above filters on compact widths. Submit a search and confirm the screen requests the filtered page from the API instead of filtering a locally downloaded full dataset. With few results, verify the result surface fills the available viewport height and row heights stay fixed. In Cuentas, confirm Disponibilidad appears only for Prestadores and clears when switching away. Confirm filters wrap without horizontal scroll.
3. **Category actions**: verify “Nueva categoría” sits in the search/filter toolbar, “Actualizar” stays with the title, and the separate unification card is gone. Open a pending category's overflow menu, choose an approved destination, confirm, and verify the list reloads. Do not unify real categories during visual review.
4. **Account identity**: find a provider in Cuentas de usuario; open the provider-review queue and confirm the review detail shows the same user account ID. The list and review queue refer to one provider account; the queue is not a second account catalog. Do not approve/reject a real account during visual review.
5. **Avatars**: where API returns an authorized signed avatar, verify image, fallback, expired-link refresh, and R2 CORS. Record route, origin and outcome without retaining PII or signed URLs.
6. **Mutations**: for each permitted test edit, record the initial value; save one change; verify UI waits for write acknowledgement and a new API read; confirm updated value without leaving the screen. Separately observe write failure and a simulated/observed post-save read failure; the latter must report “saved, refresh failed” and allow retry. Avoid destructive actions unless using designated test data.
7. **Payments and trial**: confirm membership settings still use existing lifecycle controls and effects; Pagos shows server-returned transactions/amounts/statuses. Only claim aggregate revenue if the API supplies an authoritative aggregate.
8. **Responsive and accessibility**: inspect desktop and compact widths, text scaling, focus visibility, keyboard operation, table alternatives, and absence of horizontal scrolling.

## Evidence to record

Record dashboard revision, API base domain (no credentials), browser origin, viewport, routes covered, relevant response statuses, and acceptance results. Redact account PII, tokens, signed URLs and payment identifiers. Keep implementation checks distinct from owner-run environment acceptance.
