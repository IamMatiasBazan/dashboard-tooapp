# Implementation Plan: Basic account summaries with full detail on entry

**Branch**: `005-account-summary` | **Date**: 2026-12-10 | **Spec**: [spec.md](spec.md)

## Summary
Render the unified users/providers area as a conventional account list with a small set of identifying fields. On compact layouts, use concise summary rows/cards rather than turning every table column into stacked detail fields. Selecting the account or choosing “Ver ficha” opens the existing full-detail dialog; “Editar” opens the current type-specific editor.

## Technical Context

**Language/Version**: Dart / Flutter Web, repo Dart constraint `^3.13.5`  
**Primary Dependencies**: Existing Flutter Material 3 and shared admin layout  
**Storage**: N/A  
**Testing**: No automated tests requested  
**Target Platform**: Admin dashboard web  
**Project Type**: Flutter web frontend  
**Constraints**: Preserve API contracts, permissions, current detail/edit/status behavior; no horizontal scrolling  
**Scope**: `accounts_page.dart`, responsive `AdminDataTable`, feature 005 documentation

## Constitution Check
- Follows dashboard visual-system feature 004: shared design tokens and responsive width behavior.
- Preserves account management permissions and server-backed operations.
- Compact list uses summary cards; full details load only after account selection.

## Implementation Design
1. Reduce desktop table columns to name, email, type, and account status, with actions.
2. Add an optional compact-row builder to `AdminDataTable` so this feature can present concise account summary cards while other feature tables preserve their existing labelled-card representation.
3. Build compact account summaries with name/status, email, type and visible actions: “Ver ficha”, “Editar”; retain status toggle under overflow actions.
4. Reuse `_details`, `_edit`, and `_toggleStatus`; do not duplicate API or modal logic.
5. Keep selecting a summary row/card opening the existing full-detail destination.

## Manual Review
Check the account list at compact and desktop sizes, enter a client and provider record, and verify full details, editing, and status actions remain available without horizontal scrolling.

## Complexity Tracking
None.
