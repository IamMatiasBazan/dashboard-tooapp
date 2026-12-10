---
description: "Tasks for concise account listings and deferred detail"
---

# Tasks: Basic account summaries and detail actions

**Input**: `spec.md`, `plan.md` in `specs/005-account-summary/`
**Tests**: No automated test tasks; perform static and manual visual review only.

## Phase 1: Setup

- [x] T001 Create feature 005 using official Spec Kit scripts and document the approved account-list behavior

## Phase 2: User Story 1 - Scan a concise list (P1)

- [x] T002 Add an optional compact row renderer to `lib/src/app/layout/admin_data_table.dart`, retaining the default cards for other feature tables
- [x] T003 Reduce account table to name, email, type, status, and actions in `lib/src/features/accounts/presentation/accounts_page.dart`
- [x] T004 Add compact account summary cards with wrapped actions; show no extended account fields in the list

## Phase 3: User Story 2 - Open full information or edit (P1)

- [x] T005 Add explicit “Ver ficha” and “Editar” actions and keep status control in overflow actions
- [x] T006 Preserve row/card selection to open the existing complete account detail view for clients and providers

## Phase 4: Final Review

- [ ] T007 Open the dashboard at compact and desktop widths, visually confirm the summary list, full-detail entry, and action wrapping, then complete Speckit prerequisites
