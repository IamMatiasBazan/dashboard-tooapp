# Tasks: Consistencia de experiencia administrativa

**Input**: Design documents from `specs/008-admin-experience-consistency/`

**Prerequisites**: `plan.md`, `spec.md`, `research.md`, `data-model.md`, `quickstart.md`

**Tests**: No automated test task was requested. Keep existing tests intact; use static review and owner-run acceptance for this increment.

## Phase 1: Audit and shared foundations

- [x] T001 Inventory visible list, create/edit, navigation and post-mutation flows across `lib/src/app/` and `lib/src/features/`; map each write to its repository/API operation and current refresh/error message behavior.
- [x] T002 Verify current API account/avatar, provider-review, membership settings and payment DTO/permissions in the API source and `docs/endpoint-audit-inventory.md`; record unsupported fields or aggregates as dependencies without adding routes.
- [x] T003 [P] Define common list search/filter/action slots and responsive spacing in `lib/src/app/layout/admin_list_workspace.dart` and `lib/src/core/theme/admin_theme.dart`, following Accounts composition.
- [x] T004 [P] Define one global style for primary create/add-record actions in `lib/src/core/theme/admin_theme.dart` and shared layout components; inventory and migrate only visible administrative create actions.

## Phase 2: User Story 1 - Navigation and screen grouping (Priority: P1)

- [x] T005 [US1] Centralize route grouping, section labels and screen labels in `lib/src/app/layout/admin_scaffold.dart` or a focused navigation model under `lib/src/app/router/`; remove Operaciones, move Reportes to Personas, and display `Sección > Pantalla` in desktop and compact app bars.
- [x] T006 [US1] Move trial-duration configuration into the Memberships experience and separate payments into its own Principal route using current repositories and API operations; preserve confirmation, audit reason, pagination and payment states.
- [x] T007 [US1] Keep Pagos limited to authoritative server payment facts; do not add revenue totals unless T002 confirms an API-supported aggregate. Update route, navigation, and feature handoff docs.

## Phase 3: User Story 2 - Consistent list screens (Priority: P1)

- [x] T008 [US2] Refactor `AdminListWorkspace` to provide a stable title/action, search, filters, results and pagination hierarchy while allowing optional slots in `lib/src/app/layout/admin_list_workspace.dart`.
- [x] T009 [US2] Migrate `lib/src/features/accounts/presentation/accounts_page.dart`, `categories/presentation/categories_page.dart`, `localities/presentation/localities_page.dart`, `memberships/presentation/memberships_page.dart`, `reports/presentation/reports_page.dart`, and `provider_reviews/presentation/provider_reviews_page.dart` to the shared list composition without changing filters or API behavior.
- [x] T010 [US2] Apply shared add/create action styling and centralized visual constants to all applicable feature screens; remove duplicate visual values where the shared theme owns them.
- [ ] T011 [US2] Verify loading, empty, error, pagination, wrapped filters, keyboard/focus and table behavior at desktop and compact widths; confirm result surface fills remaining viewport height with a few records while row heights stay fixed; document remaining visual exceptions in the feature docs.
- [x] T023 [US2] Add the responsive shared toolbar to `lib/src/app/layout/admin_list_workspace.dart`: desktop search max width from `AdminTheme` beside wrapping filters, compact full-width search above filters; expose a common heading refresh slot in `AdminListPage`.
- [x] T024 [US2] Migrate Categories and Reports filters into shared workspace slots and move refresh controls for Categories, Localities, Memberships, Reports, Payments, and Provider Reviews into the common workspace heading.
- [x] T025 [US2] Show the Accounts Availability filter only for the Prestadores type and clear it when switching to Todos or Usuarios in `lib/src/features/accounts/presentation/accounts_page.dart`.
- [x] T026 [US2] Update `docs/design/visual-system.md` with the global list toolbar and conditional Availability rules for future screens.
- [x] T027 [US2] Remove the standalone pending-category unification panel and expose Unificar from each eligible pending category's overflow menu, preserving target selection, confirmation, API write, and list refresh in `lib/src/features/categories/presentation/categories_page.dart`.
- [x] T028 [US2] Place the Categories create action in the shared search/filter toolbar while keeping refresh at the far right of the title row through `AdminListPage` and `AdminListWorkspace`.
- [x] T029 [US2] Record the title/toolbar action hierarchy and per-row category unification rule in `docs/design/visual-system.md`, feature specification, and `quickstart.md`.

## Phase 4: User Story 3 - Server-confirmed edits (Priority: P1)

- [x] T012 [US3] Implement the typed save-then-refetch result and duplicate-write guard in `lib/src/core/utils/admin_mutation.dart`; use it for membership edits and preserve explicit equivalent handling in other feature-specific flows.
- [x] T013 [US3] Move trial settings into `lib/src/features/memberships/presentation/trial_settings_section.dart` and follow a successful write with a fresh `GET /admin/settings` before the visible setting is treated as confirmed.
- [x] T014 [US3] Apply the same save/refetch/error distinction to account edits/status/trial, category create/edit/status/merge, memberships/trial settings, report resolution, and provider-review decisions; preserve conflict, permission, idempotency and reason requirements.
- [ ] T015 [US3] Keep dialogs/forms open on write failure where practical; current flows distinguish write errors from refresh errors, but some forms close before the write result is known.

## Phase 5: User Story 4 - Canonical accounts, review queue and avatars (Priority: P2)

- [x] T016 [US4] Rename the unified account catalog to `Cuentas de usuario`, preserve all contract-supported account types/filters, and label it consistently in `lib/src/app/layout/admin_scaffold.dart` and `lib/src/features/accounts/presentation/accounts_page.dart`.
- [x] T017 [US4] Keep `Revisión de prestadores` as a pending-work queue linked to the same provider account identity/detail; show the API-provided user ID without creating a second account catalog.
- [ ] T018 [US4] Add authorized temporary avatar rendering and expiry refresh where the API contract supports it in `lib/src/features/accounts/models/admin_account.dart`, `accounts/presentation/accounts_page.dart`, and `provider_reviews/`; review-detail refresh is implemented, while account-list avatar awaits an API field.
- [x] T019 [US4] Record and surface the account-avatar API gap rather than introducing dashboard-only route assumptions.

## Phase 6: Convergence and Spec Kit closeout

- [ ] T020 Apply `dart format` to changed Dart files and inspect `git diff --check`; preserve all pre-existing local work outside this feature.
- [ ] T021 Complete the owner-run walkthrough in `quickstart.md` against the selected API/R2 environment; record actual desktop/compact, mutation/refresh and avatar results without secrets or PII.
- [x] T022 Update feature handoffs, route inventory, `specs/README.md`, `.specify/memory/session-handoff.md`, and mark Spec Kit tasks complete only where evidence supports completion.

## Dependencies and Execution Order

- T001-T002 establish screen and API boundaries before implementation.
- T003-T004 establish shared composition/styles before screen migration.
- T005-T007 can proceed once the route and API inventory is confirmed.
- T008 precedes T009-T011.
- T023-T026 refine the shared list composition after the owner approved the updated Accounts reference; implement them before final visual acceptance T011.
- T027-T029 apply the owner-requested Categories composition on top of the shared list toolbar; owner visual acceptance remains part of T011.
- T012 is designed from T001 findings; T013-T015 apply it to confirmed write flows.
- T016-T019 depend on T002 confirmation of identity, avatar permissions and expiry.
- T020 follows code changes; T021 requires owner-selected API origin and account; T022 follows evidence collection.
