# Feature Specification: Dashboard visual system and responsive layout

**Feature Branch**: `004-dashboard-visual-system`
**Created**: 2026-12-10
**Status**: In Progress
**Input**: User approved aligning the administration visual language to mobile, keeping desktop navigation permanently visible, using available screen width, and eliminating horizontal scrolling.

## User Scenarios & Testing

### User Story 1 - Consistent administration appearance (Priority: P1)
As an administrator, I want every area to use the same visual language as the mobile app so that the console feels coherent and predictable.

**Why this priority**: Shared visual rules affect every present and future screen.

**Independent Test**: Review shared theme and common controls across the dashboard and confirm the approved palette, typeface, spacing, cards, fields, and actions are applied consistently.

**Acceptance Scenarios**:
1. **Given** any dashboard screen, **When** it renders, **Then** it uses the shared background, white surfaces, blue emphasis, text colors, borders, typography, and spacing.
2. **Given** a newly added feature using shared components, **When** it renders, **Then** it inherits the dashboard system without feature-specific global style overrides.

### User Story 2 - Efficient desktop navigation (Priority: P1)
As an administrator working on desktop, I want the navigation drawer to remain visible so I can switch areas quickly.

**Why this priority**: The user explicitly prefers persistent navigation for faster daily operation.

**Independent Test**: At desktop widths, navigate between areas and confirm the drawer remains on screen; at compact widths, confirm it is accessible from a menu drawer.

**Acceptance Scenarios**:
1. **Given** a desktop viewport, **When** any route is open, **Then** the full navigation drawer remains visible beside the content.
2. **Given** a compact viewport, **When** the navigation menu is opened, **Then** the same authorized areas remain reachable in a lateral drawer.

### User Story 3 - Readable content without horizontal scrolling (Priority: P1)
As an administrator, I want all content and actions to fit the available width so I do not have to scroll sideways.

**Why this priority**: Sideways scrolling harms usability and obscures data, especially in administrative lists.

**Independent Test**: Inspect screens and data lists at compact, tablet, and desktop widths and confirm every value/action remains reachable without horizontal scrolling.

**Acceptance Scenarios**:
1. **Given** a wide viewport, **When** a data list is displayed, **Then** it fills the available content width without an arbitrary narrow maximum.
2. **Given** a viewport too narrow for the full table, **When** records are displayed, **Then** each record reflows into a labelled vertical card with all values and actions visible and no horizontal scroll.
3. **Given** long labels or values, **When** the viewport is compact, **Then** text wraps or truncates accessibly without forcing horizontal overflow.

## Edge Cases
- A record includes long email, location, or category text.
- A table has action menus, selection callbacks, or status badges.
- Viewport width changes while a page is open.
- User increases text scaling or uses keyboard and screen reader navigation.

## Requirements

### Functional Requirements
- **FR-001**: The dashboard MUST use one centralized theme for approved colors, typography, spacing, surfaces, borders, and control shapes.
- **FR-002**: The dashboard MUST use the mobile app's Readex Pro typeface and approved palette: canvas `#F2F2F4`, white surface, text `#171719`, muted text `#626269`, border `#D9D9DC`, blue `#0875CE`, and green `#007A59`.
- **FR-003**: Desktop navigation MUST stay permanently visible alongside the current screen.
- **FR-004**: Compact navigation MUST remain available through an accessible lateral drawer.
- **FR-005**: No screen or shared component MUST require horizontal scrolling.
- **FR-006**: Data tables MUST use available width on wide viewports and reflow records into labelled cards when the available width cannot present the columns legibly.
- **FR-007**: Compact record cards MUST retain every column value, status, and action, including labels for values previously identified by column headings.
- **FR-008**: Shared page layout MUST define consistent responsive gutters and MUST NOT impose arbitrary content width caps that leave useful viewport space unused.
- **FR-009**: Responsive layouts MUST preserve keyboard operation, readable text, accessible labels, and current feature behavior.

## Success Criteria

### Measurable Outcomes
- **SC-001**: All dashboard screens use the centralized approved theme and shared content gutters.
- **SC-002**: At viewport widths of 320 px and above, no dashboard view requires horizontal scrolling.
- **SC-003**: Every record column and action is visible or reachable in its stacked compact representation.
- **SC-004**: At desktop widths, navigation remains continuously visible while the active page uses the remaining width.

## Assumptions
- Existing API contracts and page behaviors remain unchanged.
- The mobile visual-system document is the source for approved tokens.
- “No horizontal scrolling” applies to application screens and data views; wrapping long text is preferred over clipping or requiring sideways movement.
- Desktop navigation breakpoint remains the current responsive layout threshold unless implementation inspection requires a small adjustment.
