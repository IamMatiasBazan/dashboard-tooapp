# TOO administration visual system — approved 2026-12-10



Reference: admin-accounts-approved.png. The image is a composition reference; use exact flat tokens from AdminTheme, not generated image gradients or text artefacts.



## Global authority

AdminTheme owns colors, typography and metrics. Shared app/layout widgets own page structure. All new list screens should use AdminListWorkspace with outlined responsive filters and AdminDataTable. Screen identity belongs to the app bar; never repeat the route title/subtitle below it. Preserve primary actions without a duplicate heading block.



## Tokens

Canvas #F2F2F4; white surfaces; blue #0875CE; table heading #E6F1FB; text #171719; muted #626269; borders #D9D9DC. Readex Pro: workspace title 20 semibold, section 16 semibold, body/actions 14, supporting 12. Card radius 16, controls 12; spacing 4/8/12/16/20/24; page gutters 16 compact, 24 medium, 32 wide. Table heading 48 and rows 72 logical pixels. Positive statuses use green #007A59 on #E5F6EC.



## Composition

White workspace groups the title/actions, list toolbar, results and pagination. On desktop, search and filters share a horizontal toolbar; the search field has a global maximum width of 360 logical pixels and filters wrap beside it as needed. At compact widths, search gets its own full-width row above filters. Lists without search or filters omit those slots. Account lists show identifying information and status only; full records open intentionally. Table heading text is blue on pale blue. Hover uses a subtle blue tint. Actions use a clear detail link, labelled edit icon and overflow for additional operations. Desktop sidebar remains visible from 900 logical pixels, with pale blue selection and blue foreground. At compact widths, wrap controls and present concise records without sideways scrolling.

For standard list screens, keep **Actualizar** at the far right of the title row. Put the primary create action alongside search and filters in the shared toolbar, so it does not consume a separate row above results. Category unification is a row-specific overflow action shown only for pending categories when an approved destination exists; do not add a separate unification card above the table. Preserve target selection, confirmation, API error handling and an authoritative list refresh after the operation.



## Future changes

Change tokens/shared components before introducing screen-specific styling. Keep API-backed behavior, keyboard focus, tooltips and status text. Generated assets do not define permissions, prices or data.



The drawer ends with a fixed logout footer separated by a divider and safe-area padding. Navigation scrolls independently above it on short viewports; logout remains reachable. Use concise filter placeholders (Estado, Localidad, Categoría, Disponibilidad) and show the selected value within the shared control.


## Existing screen migration - feature 007
Use AdminListPage for standard list screens. It owns responsive page gutters and the white workspace. Supply search and filters in its shared slots, feature results as children, and refresh through its common heading action. An existing AdminPageHeader contributes its primary action without repeating a route introduction. Use AdminListWorkspace directly only for custom compositions such as account summaries. AdminFilterPanel is a compatibility wrapper without a separate nested filter card. AdminFilterSelect is the shared outlined filter. Tables and badges remain shared.

Availability is an Accounts filter and appears only when Prestadores is selected. Clear it when switching to Todos or Usuarios so no hidden filter remains active.

Inventory: Cuentas de usuario uses the custom shared workspace with search, filters and a table. Categories, Localities, Memberships, Payments, and Provider Review use the standard list workspace and shared heading actions. Reports uses the standard workspace with its card-based results and feature filters. Home uses a white welcome surface and existing metric sections. Login uses the shared theme and a vertically scrollable form.

Drawer group headings (Principal, Personas, Gestión) use AdminTheme.brand blue with the shared label typography. This applies to desktop and compact navigation.

## Configuración general — categorías

La navegación de Gestión incluye Configuración general. La pantalla utiliza la superficie blanca, borde tenue y radio compartido de AdminTheme, con márgenes adaptables. Las secciones de trial y categorías secundarias usan formularios y acciones compartidos, títulos de sección y divisores. Cada cambio solicita motivo, confirmación y refresca los valores del servidor. El catálogo conserva las acciones de fila para aprobar, rechazar y unificar propuestas.
