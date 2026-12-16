# Research: Consistencia de experiencia administrativa

**Date**: 2026-12-15  
**Source of truth**: current dashboard source and API endpoint inventory. This is static inspection; it does not prove browser behavior or production configuration.

## Decisions

### Owner-provided list reference

- Decision: use the attached Accounts screenshot as the visual acceptance reference: a compact search field beside filters on desktop, blue table headings, consistent fixed-height rows, and a results area that fills the available vertical space even for short pages.
- Consequence: preserve the row-height tokens; use the remaining vertical area for the results surface rather than stretching individual rows. The reference is supplied in the conversation and is not copied into the repository.

### Navigation and breadcrumbs

- Decision: derive the selected section and screen label from the same navigation metadata used by the drawer, and render `Sección > Pantalla` in the app bar.
- Evidence: `lib/src/app/router/admin_router.dart` defines routes while `lib/src/app/layout/admin_scaffold.dart` owns drawer labels and the current title. The route tree already contains Home, Reports, Categories, Accounts, Provider Reviews, Lifecycle Admin, Localities, and Memberships.
- Consequence: route grouping/title metadata should be centralized, and route-to-drawer mapping must remain one-to-one. Payments and lifecycle settings can be separated visually without inventing endpoints.
- Regression found during owner walkthrough: the desktop breadcrumb added a `Flexible` inside a row that had no bounded width. The breadcrumb now receives the outer row's remaining width through `Expanded` before its label uses `Flexible`.

### Shared list composition

- Decision: extend the existing `AdminListPage` / `AdminListWorkspace` instead of introducing a parallel list framework. On desktop, place search and filters in one responsive toolbar; cap the search field at the owner-approved 360 px width. On compact widths, give search its own row above filters.
- Evidence: `lib/src/app/layout/admin_list_workspace.dart` centralizes card surface, heading, refresh action, search, filters and content. Accounts calls the paginated `GET /admin/accounts` with its current query and filters; typing alone does not fetch and submitting the field does. The API query searches first name, last name, email, and phone; it does not currently search DNI. Categories likewise sends its query to its paginated API operation on submit.
- Consequence: centralize toolbar width, breakpoint, spacing, refresh placement and primary action placement in `AdminTheme`/`AdminListWorkspace`; screens provide only feature-specific filters, tables and pagination. Refresh stays with the title; a primary create action shares the search/filter toolbar. Do not claim DNI search until the API contract supports it. Show provider availability only when Prestadores is selected, and clear it when leaving that type.
- Category unification is now a row-specific overflow action available only for pending rows when at least one approved target exists. Keep the confirmation and authoritative catalog refresh, and avoid a separate card above the table.

### Mutation and refresh semantics

- Decision: separate write acknowledgement from the subsequent authoritative read. Show refreshed data only after a successful API read; report a read failure as a refresh problem, not as a failed write.
- Evidence: `ApiClient` exposes typed `getData`, `getPage`, `patchData`, and `postData`. `LifecycleAdminController.save` adopts the mutation response as `settings` and reports success without a separate settings read. Accounts and review flows initiate refreshes from widget state, so the exact ordering and message behavior require an operation-by-operation audit.
- Consequence: define a shared interaction contract, then adapt repositories/controllers feature by feature; do not create a generic abstraction until repeated controller patterns are confirmed.

### Accounts, review and avatars

- Decision: Cuentas de usuario is the canonical account catalog; provider review remains a pending-work queue associated with the same provider account.
- Evidence: `AdminAccount` has identity, account type, contact, state, locality, and provider profile summary, but no avatar field. The current API `/admin/accounts` select also omits an avatar presentation. `ProviderReviewDetail` parses `avatar.url`; the review repository reads it from `/admin/provider-reviews/:id`. API inventory identifies signed, temporary media presentation for provider review and audited license retrieval.
- Consequence: do not add avatar fields/routes speculatively. Review can use the API-provided temporary image and refresh by reloading detail after expiry. The account catalog needs an API contract addition for a signed avatar before it can safely display the confirmed selfie; until then it uses a neutral fallback. This API dependency is outside this dashboard-only feature.
- Follow-up inspection confirmed the review list includes `user.id`; the queue now displays that ID in review details as the shared account identity. A failed temporary image can request fresh review detail once, which returns a newly signed presentation where available.

### Membership, trial and payments

- Decision: put the trial configuration alongside membership settings and make payments a separate Principal destination.
- Evidence: current `/lifecycle-admin` screen loads settings and paginated payments together. API inventory documents `GET /admin/payments`; current route is an ADMIN-protected payment list. Membership catalog already has a separate feature and server-backed tier editing.
- Consequence: split presentation without duplicating or changing backend operations. Keep payments transaction-level unless a current API response provides a supported income aggregate. Validate whether settings truly contain only trial configuration before assigning controls.

## Alternatives considered

- Keep separate duplicate provider and user catalogs: rejected because the user requested one all-account catalog and the repository has already unified the API route at `/admin/accounts`.
- Use local optimistic values as proof of save: rejected by the user; a subsequent API read is required before the new value is treated as confirmed.
- Add API routes or fields from the dashboard: rejected by Constitution Principle II; document a dependency if current API does not supply what the interface needs.
- Replace existing feature architecture with one cross-feature controller: rejected until the audit confirms repeated state handling that warrants a shared helper.

## Open implementation checks

- Inventory current list screens and mutations before implementation; capture which writes already refetch and where errors may be conflated.
- Check account avatar DTO/permission and URL-expiry support in the API source, beyond the review-detail DTO.
- Confirm `LifecycleSettings` fields and current payment DTO before splitting the screen or claiming revenue totals.
- Test the target runtime/origin and R2 CORS with the owner-provided environment during acceptance.
