# Research: Dashboard visual system

## Existing evidence
- Mobile visual source: `too_app_mobile/docs/design/visual-system.md` and `lib/src/globals/app_theme.dart`.
- Approved palette: canvas `#F2F2F4`, white surfaces, primary text `#171719`, secondary text `#626269`, border `#D9D9DC`, blue `#0875CE`, success `#007A59`, destructive `#B42318`.
- Mobile declares the Readex Pro font in `assets/fonts/ReadexPro.ttf` with the OFL license. The dashboard can reuse these local assets without adding a package or relying on network font loading.
- `AdminScaffold` already has a permanent 264 px navigation drawer at widths of 900 px and above, and a lateral drawer below that threshold. This behavior matches the user's approved desktop preference and is retained.
- `AdminDataTable` was the only discovered screen-level horizontal scroll view; it wrapped every table in a horizontal `SingleChildScrollView`.
- Feature page roots repeated conditional 16/32 px gutters, while the mobile system calls for shared responsive spacing.

## Decisions
- Use Readex Pro and the approved mobile palette as the authoritative dashboard system.
- Centralize the page gutter by viewport width: 16 px compact, 24 px medium, 32 px wide, with shared vertical padding.
- Use a full-width data table only when there is enough width and a manageable number of columns. At narrower widths, represent each record as a labelled card and retain all cell actions.
- Keep the desktop drawer permanent and the compact drawer accessible from the app bar.
- Preserve vertical scrolling for long pages and dialogs; prohibit horizontal scrolling for application content.

## Risks and mitigations
- Some cell widgets are custom action controls; compact cards render the same `DataCell.child` and retain cell tap/long-press callbacks.
- A large font or browser zoom can reduce effective layout space; the table threshold conservatively switches to cards before columns become cramped.
- This change does not alter API or data behavior.
