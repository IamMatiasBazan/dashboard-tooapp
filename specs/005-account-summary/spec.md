# Feature Specification: Basic account summary and detail actions

**Feature Branch**: `005-account-summary`
**Created**: 2026-12-10
**Status**: In Progress
**Input**: Keep the users and providers list concise; expose clear actions to view the complete account details or edit the person.

## User Scenarios & Testing

### User Story 1 - Scan a concise account list (Priority: P1)
As an administrator, I want the account list to show only basic information so I can scan people without seeing each full account record expanded inline.

**Why this priority**: The current compact layout makes each row look like a full detail form and pushes other accounts far down the page.

**Independent Test**: Open Usuarios y prestadores at desktop and compact widths and verify rows/cards show only name, email, type, status, and intentional actions.

**Acceptance Scenarios**:
1. **Given** the unified account list, **When** it displays accounts, **Then** it shows the person's name, email, type, and active status without locality, availability, registration date, or other extended details.
2. **Given** a compact viewport, **When** accounts are listed, **Then** each account is a concise summary card, not a vertical rendering of the full table.

### User Story 2 - Open or edit the full account (Priority: P1)
As an administrator, I want explicit “Ver ficha” and “Editar” actions so I can open full details or edit the account only when needed.

**Why this priority**: The complete provider/user record is useful for administration but should not dominate the initial list.

**Independent Test**: Choose “Ver ficha” and “Editar” for both a client and provider, then confirm the existing detail and edit flows are used.

**Acceptance Scenarios**:
1. **Given** an account summary, **When** I choose “Ver ficha”, **Then** the existing complete person detail opens.
2. **Given** an account summary, **When** I choose “Editar”, **Then** the existing account-specific edit form opens.
3. **Given** status management is available, **When** I open more actions, **Then** activate/deactivate behavior remains accessible and unchanged.

## Edge Cases
- Email or name is missing or unusually long.
- A provider has no category, locality, or profile attached.
- Viewport is compact and action buttons need to wrap without horizontal scrolling.
- Detail or edit data loading fails; existing errors remain visible.

## Requirements

### Functional Requirements
- **FR-001**: The initial unified account list MUST show only basic account information: name, email, type, and status.
- **FR-002**: The initial list MUST NOT show extended account details such as availability, registration date, or provider lifecycle data as columns or expanded compact fields.
- **FR-003**: Every summary MUST expose an explicit “Ver ficha” action that opens the existing complete detail view.
- **FR-004**: Every summary MUST expose an explicit “Editar” action that opens the existing user- or provider-specific editor.
- **FR-005**: Existing status actions MUST remain available without changing their behavior or API contracts.
- **FR-006**: Compact summaries MUST wrap to the available width and MUST NOT introduce horizontal scrolling.
- **FR-007**: The full detail and edit experiences MUST remain deferred until an administrator chooses the corresponding action.

## Success Criteria

### Measurable Outcomes
- **SC-001**: Desktop list displays four account attributes plus available actions; no extended detail columns remain.
- **SC-002**: Compact list cards do not render all table columns as a vertical detail stack.
- **SC-003**: “Ver ficha”, “Editar”, and account status actions remain reachable for client and provider accounts.
- **SC-004**: No horizontal scrolling is introduced at compact widths.

## Assumptions
- The existing `_AccountDetailsDialog` is the approved full-detail destination.
- Existing user/provider edit dialogs and API contracts are reused without changing permissions or data behavior.
- Status changes remain in the overflow menu.
