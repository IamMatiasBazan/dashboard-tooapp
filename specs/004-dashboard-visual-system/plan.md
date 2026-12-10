# Implementation Plan: Dashboard visual system and responsive layout

**Branch**: `004-dashboard-visual-system` | **Date**: 2026-12-10 | **Spec**: [spec.md](spec.md)

## Summary
Centralize the administration visual tokens around the approved mobile design system, register the same Readex Pro font, standardize shared page gutters, keep desktop navigation permanently visible, and replace horizontal table scrolling with full-width tables or labelled stacked record cards.

## Technical Context

**Language/Version**: Dart / Flutter Web, repository constraint Dart `^3.13.5`  
**Primary Dependencies**: Flutter Material 3, existing packages only  
**Storage**: N/A  
**Testing**: No automated tests requested; use static inspection and `git diff --check` only  
**Target Platform**: Web dashboard, desktop and compact viewports  
**Project Type**: Flutter web frontend  
**Performance Goals**: Preserve current page behavior and avoid extra data requests  
**Constraints**: No horizontal scrolling; preserve API contracts, route behavior, permissions, and existing user changes  
**Scale/Scope**: Shared theme/layout and all screens using the shared data table

## Constitution Check
- Complies with principles VI and VII: persistent desktop navigation, compact drawer, shared mobile-approved tokens, and no horizontal scrolling.
- No API or database changes; no new package dependency.
- Table cards must preserve all row values and actions.

## Project Structure

```text
lib/src/app/layout/
├── admin_scaffold.dart
├── admin_data_table.dart
├── admin_page_header.dart
└── admin_filter_panel.dart
lib/src/core/theme/admin_theme.dart
assets/fonts/ReadexPro.ttf
assets/fonts/OFL-ReadexPro.txt
specs/004-dashboard-visual-system/
```

**Structure Decision**: Update the existing Flutter dashboard shared theme and `app/layout` primitives; migrate page-level outer gutters to a shared content wrapper where this can be done without changing page behavior.

## Implementation Approach
1. Align `AdminTheme` color, type, spacing, card, field, and button tokens to the mobile visual-system reference.
2. Copy and register the existing licensed Readex Pro font from the mobile repository.
3. Introduce shared responsive page gutter tokens and use them for feature page outer padding.
4. Keep the current persistent desktop sidebar and compact lateral drawer, documenting the breakpoint.
5. Rebuild `AdminDataTable`: stretch wide tables to their constraints; below a legibility breakpoint, render each row as a vertical card pairing every column label with its cell widget, retaining row selection and cell actions where possible.
6. Inspect for horizontal scroll views and remove any that are used for screen content. Keep vertical dialog scrolling.

## Manual Acceptance Review
Review dashboard at 320, 768, 1024, and 1440 CSS pixels. Confirm no screen requires sideways movement, desktop sidebar stays visible, content uses the available width, and compact list cards show all headings, values, statuses, and actions.

## Complexity Tracking
None.
