---
description: "Tasks for the approved dashboard visual system"
---

# Tasks: Dashboard visual system and responsive layout

**Input**: Design documents in `specs/004-dashboard-visual-system/`
**Prerequisites**: `spec.md`, `plan.md`
**Tests**: No automated tests were requested; validation tasks are static/manual review only.

## Phase 1: Foundation

- [x] T001 Update dashboard constitution and approve shared mobile-aligned design rules in `.specify/memory/constitution.md`
- [x] T002 [P] Create the feature specification and plan in `specs/004-dashboard-visual-system/`
- [x] T003 [P] Register Readex Pro and its license in `pubspec.yaml` and `assets/fonts/`
- [x] T004 [P] Centralize approved colors, type hierarchy, radii, spacing, and responsive page gutters in `lib/src/core/theme/admin_theme.dart`

## Phase 2: User Story 1 - Consistent administration appearance (P1)

- [x] T005 [US1] Apply shared responsive gutters to account, category, lifecycle, locality, membership, provider review, provider, report, and user screens
- [x] T006 [US1] Apply global typeface and theme tokens to all Material controls and shared layout components

## Phase 3: User Story 2 - Efficient desktop navigation (P1)

- [x] T007 [US2] Preserve the permanent desktop drawer and compact lateral drawer behavior in `lib/src/app/layout/admin_scaffold.dart`
- [ ] T008 [US2] Review navigation and content at desktop and compact widths for clipping and accessible operation

## Phase 4: User Story 3 - No horizontal scrolling (P1)

- [x] T009 [US3] Replace horizontal table scrolling with full-width desktop tables and labelled compact record cards in `lib/src/app/layout/admin_data_table.dart`
- [x] T010 [US3] Inspect remaining screen and dialog scroll views; confirm horizontal scroll is absent and vertical dialog scrolling remains usable
- [ ] T011 [US3] Perform manual visual acceptance review at 320, 768, 1024, and 1440 CSS pixels

## Phase 5: Final Review

- [x] T012 Run `git diff --check` and Speckit prerequisite checks; report remaining visual limitations
