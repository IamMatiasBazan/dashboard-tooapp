# Feature: Approved administration design
Created: 2026-12-10
Status: Implemented; visual review pending

## Approved direction
Use the approved generated account-list proposal as visual reference. Flat grey background, white workspace, soft blue table headings, restrained white controls and persistent desktop navigation. The current route is identified in the app bar; do not repeat it with another title, icon and subtitle underneath.

## User stories and acceptance
- US1: As an administrator I scan a concise list in a unified white workspace. Search, filters, results and pagination are grouped; selecting a person opens their existing full details.
- US2: Every current and future table shares the soft blue heading, typography, row heights, borders, hover feedback and status design.
- US3: Navigation stays visible on desktop, with blue text/icons on a pale blue selected item; compact navigation remains accessible. No horizontal scrolling.

## Requirements
- FR001: Centralize palette, sizes, spacing and control shapes in AdminTheme.
- FR002: Use canvas #F2F2F4, surface #FFFFFF, blue #0875CE, heading #E6F1FB, text #171719, muted #626269, border #D9D9DC.
- FR003: Use Readex Pro; body/action 14, supporting 12, page/workspace title 20 semibold.
- FR004: Table heading height 48; standard rows 72; card radius 16; control radius 12; outer gutters 16/24/32.
- FR005: Account workspace groups filters and results; type selection uses Todos/Usuarios/Prestadores; extended data is deferred until explicit entry.
- FR006: Remove redundant route heading blocks and repeated explanatory filter banners globally; preserve any primary action they carry.
- FR007: Shared positive badges use green success text and a pale green surface.
- FR008: Preserve existing filtering, detail, edit, status, pagination and permission behavior.

## Success criteria
Shared tables/navigation inherit the approved tokens. Account list contains brief records and visible detail/edit actions. No horizontal scroll is introduced. Route titles are not repeated below the app bar.

## Visual correction — 2026-12-10
- FR009: Keep logout in a fixed footer at the bottom of the drawer. Navigation above it scrolls independently when viewport height is limited. Apply to both desktop and compact drawers.
- FR010: Use concise filter placeholders so locality/category/status/availability labels remain understandable within shared filter widths.
