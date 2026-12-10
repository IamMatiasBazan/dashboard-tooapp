# Plan: Unify administration screens
Flutter/Dart Web with existing dependencies.

## Constitution check
Conforms to centralized approved visual system, persistent navigation, no horizontal scrolling, feature-based architecture and server-backed permissions. No backend operations.

## Design
Add AdminListPage in app/layout/admin_list_workspace.dart to own responsive list page gutter, surface, section heading/actions and content. Preserve the existing feature filters/results and extract the existing header action into the workspace toolbar. AdminFilterPanel remains a compatibility wrapper without a nested card. Shared AdminFilterSelect owns outlined filter geometry.

Migrate categories, reports, localities, memberships, review requests, legacy users and legacy providers. Keep accounts' custom summary renderer. Simplify home hero to shared white surface. Keep lifecycle's two existing sections with common card/form tokens. Add vertical scroll to login for short viewports.

## Validation
Run official prerequisites, Dart format and analyzer across lib, inspect diffs. Manual browser acceptance at compact and desktop widths remains explicit; do not claim pixel comparison from static checks.
