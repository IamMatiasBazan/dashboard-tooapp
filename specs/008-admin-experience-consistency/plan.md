# Implementation Plan: Consistencia de experiencia administrativa

**Branch**: `008-admin-experience-consistency` | **Date**: 2026-12-15 | **Spec**: [spec.md](spec.md)

## Summary

Unify navigation, list composition, edit confirmation, and account presentation across the Flutter Web administration dashboard. Centralize repeated visual decisions in the existing theme and shared layout/widgets. After a successful write, use the existing repositories and typed API client to perform an authoritative read before presenting the saved state. Preserve the current API contract and record any missing field or operation as a dependency rather than inventing it.

## Technical Context

**Language/Version**: Dart with Flutter; repository SDK constraint `^3.13.5`  
**Primary Dependencies**: Flutter Material 3, GoRouter, Provider, Dio 5  
**Storage**: Existing remote API only; no dashboard-owned persistence  
**Testing**: Existing Flutter unit/widget test structure; manual acceptance through Flutter Web and the configured API. Do not use database access as a verification path.  
**Target Platform**: Flutter Web desktop and compact browser viewports  
**Project Type**: Feature-organized administration client  
**Performance Goals**: Keep existing pagination and avoid duplicate writes; show refreshed records after the server response and subsequent read complete.  
**Constraints**: API contracts remain authoritative; ADMIN authorization is server-enforced; signed media is temporary; no horizontal scrolling; preserve unrelated local changes.  
**Scale/Scope**: Shared navigation/layout/theme and all currently visible list, edit, account-review, membership, and payments screens.

## Constitution Check

- **I. Coverage**: Scope names all affected visible administrative areas; implementation audit must inventory their current controls and permissions.
- **II. API authority**: Pass. No route or field is added by the dashboard. Payments and avatar gaps must be verified against API source/contracts first.
- **III. Authorization**: Pass. Existing authenticated ADMIN routes remain authoritative; no UI-only permission is treated as security.
- **IV. Navigation**: Pass. Reorganizes only existing destinations and preserves desktop/compact access.
- **V. Architecture**: Pass. Reuse `app/layout`, `core/theme`, and feature repositories/models/controllers; avoid HTTP or JSON handling inside widgets.
- **VI. Adaptability/accessibility**: Pass with required desktop and compact acceptance, keyboard/focus, text scale, and no horizontal scrolling.
- **VII. Visual tokens**: Pass. Extend the current shared theme and list composition; do not introduce screen-specific copies of common visual constants.
- **VIII. Responsible operations**: Pass. Mutations remain explicit; no live financial action or direct database operation is part of this feature.
- **IX. Resilience**: Pass. Represent mutation and post-mutation refresh outcomes separately, with retryable reads.
- **X. Validation and delivery**: Implementation plan includes focused checks and owner-run web acceptance; never claim environment acceptance without evidence.

## Phase 0: Research decisions

1. Inspect current navigation labels/routes and current visual-system rules.
2. Inventory all list screens, search/filter ordering, create actions, and edit/create success-refresh flows.
3. Trace API operations for account list/detail, provider review, memberships/trial settings, and payment attempts. Verify avatar fields and temporary URL behavior in API and DTOs.
4. Record current state behavior, errors, refresh call chains, and permission boundaries. Do not connect to or modify a database.
5. Confirm a no-cache confirmation pattern: after an acknowledged mutation, refresh via the existing API repository; keep the acknowledged mutation result distinct from a failed refresh result.

## Phase 1: Design

1. Extend shared navigation metadata so breadcrumb, section grouping, and app bar title derive from one route definition.
2. Treat Cuentas de usuario as the canonical account catalog and provider review as a pending-work queue that opens the same account identity/details where possible.
3. Define AdminListPage composition around the current Accounts layout: refresh at the right of the title, primary create action beside the toolbar, a search field capped at 360 px beside filters on desktop, a full-width search row above filters on compact widths, results, pagination, and states. Results occupy the available desktop viewport height even with few records, while row heights stay fixed. Add shared primary create-action styles and common field/table spacing to theme/layout only where inspection shows duplication.
4. Define a reusable mutation-refresh state flow in feature controllers/repositories, with explicit save-confirmed/refresh-pending and refresh-failed outcomes. Do not present stale cached or optimistic values as server confirmation.
5. Place trial settings inside Memberships and payments in a dedicated Principal destination. Map displayed revenue only to payment data supported by current API responses.
6. Keep signed avatar rendering temporary and limited to API-authorized surfaces; add an explicit fallback and refetch on expiry if supported by the current flow.
7. Implement changes feature by feature while retaining existing repositories, typed models, and server permissions.

## Project Structure

```text
lib/src/app/
  layout/                  # Shared list workspace, filters, tables, page headers
  router/                  # Route grouping and breadcrumb metadata
lib/src/core/
  theme/                   # Global visual constants and component themes
  network/                 # Existing authenticated typed API client
lib/src/features/
  accounts/                # Canonical all-account catalog and account details
  provider_reviews/        # Pending review queue linked to provider accounts
  memberships/             # Membership catalog and trial configuration
  lifecycle_admin/         # Dedicated payments view only if existing contracts fit
  <other existing features>/data, models, presentation
specs/008-admin-experience-consistency/
  spec.md plan.md research.md data-model.md quickstart.md tasks.md
```

**Structure Decision**: Keep the existing feature-based Flutter project. Shared route metadata belongs in `app/router`, shared presentation in `app/layout`, and repeatable tokens in `core/theme`. Feature-specific data and state remain inside their existing feature folders. No new storage layer or backend project is included.

## Data and API Boundaries

- No new persistent entities or database changes are planned.
- `AdminAccount`, provider-review details, membership settings, and payments remain projections of API responses.
- Each relevant write is mapped to its current API method and permission before changing the UI flow.
- A successful write followed by a failed read remains a successful write with a stale/unknown visible snapshot; the UI explains this accurately and offers retry.
- Payment totals are not derived from unrelated records or inferred from a UI label. If the API provides no authoritative aggregate, show supported transaction-level information and record the aggregate as an API dependency.
- Avatar DTO fields, authorization scope, expiry, and CORS are confirmed from existing API code before implementation.

## Validation Strategy

- Run official Spec Kit prerequisites and task generation commands.
- During implementation, use focused existing checks only when requested/approved; preserve manual acceptance as a separate owner-run step.
- Owner-run Flutter Web review: desktop and compact widths; all route groupings; global list composition; create/edit actions; refresh behavior including server-write success plus subsequent-read failure; account/review identity; avatar load/expiry/fallback; membership trial settings; payment values and filters.
- Use a test account and configured API/R2 environment. Do not use direct database mutations or live payment actions.
- Run `git diff --check` for whitespace; report any checks not run and distinguish static review from browser/API acceptance.

## Complexity Tracking

No constitution violations identified. The shared mutation/read outcome may be factored into a reusable feature-level state helper only if the current controllers exhibit the same failure pattern; avoid a new cross-feature framework for a small set of distinct flows.
