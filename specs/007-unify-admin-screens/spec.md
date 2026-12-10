# Feature: Unify existing administration screens
Created: 2026-12-10
Status: Implemented; visual acceptance pending

## User stories
- US1: As an administrator I encounter the same list workspace in categories, localities, memberships, reports, review requests, users and providers as in accounts.
- US2: As an administrator I use consistent filters, actions and typography across operational screens.
- US3: As an administrator I use the same calm white/grey/blue design at home, login and lifecycle settings, including short viewports.

## Acceptance scenarios
1. Opening any list displays one full-width white workspace, with heading/actions, filters and results following the approved system.
2. Changing a filter preserves its existing server-backed request and reset behavior.
3. Opening detail/edit/status operations retains the existing flow and permissions.
4. Compact layouts wrap content without horizontal scrolling and preserve access to controls.
5. Home keeps its actual metrics and operational content while replacing the decorative gradient hero with an aligned white surface.
6. Login fields remain reachable on short viewports through vertical scrolling.

## Requirements
- FR001: Centralize workspace composition and responsive gutters in AdminListPage/AdminListWorkspace.
- FR002: Use the approved AdminTheme typography, palette, radii and spacing; avoid feature-specific duplicates.
- FR003: Reuse AdminFilterSelect for list dropdown filters.
- FR004: Preserve existing detail, editing, pagination, filter and permission behavior.
- FR005: Keep tables consistent through AdminDataTable and avoid sideways scrolling.
- FR006: Review all current screen files including legacy users/providers pages, not only visible navigation destinations.
- FR007: Do not repeat route headings under the app bar or render separate bordered filter cards inside the list workspace.

## Success criteria
All seven remaining list page implementations use AdminListPage. Accounts retains the approved AdminListWorkspace. Home, login and lifecycle screens follow shared tokens with appropriate compositions. Dart analysis reports no errors or warnings introduced by migration.

## Scope
Frontend appearance and component reuse only. No new API capability, data fields, schema or database operation.

## Encoding correction
All source and documentation edits must preserve UTF-8 explicitly. Spanish accents and punctuation must render correctly, including category, membership and provider review labels.
