# Contratos de categorías

| Operación | Permiso | Resultado |
|---|---|---|
| GET /categories | Público | Catálogo activo aprobado y pendiente |
| GET /categories/selection-policy | Público | maxSecondaryCategories |
| PATCH /provider/me/onboarding | Prestador con edición de onboarding | Acepta primaryCategoryId o proposedCategoryName y secondaryCategoryIds |
| GET /provider/me/categories | Prestador habilitado | Categorías secundarias |
| PUT /provider/me/categories | Prestador habilitado | Reemplazo atómico mediante categoryIds |
| GET /providers/search | Cliente habilitado | Orden global principal antes de secundaria, con page y limit |
| PATCH /admin/categories/:categoryId | ADMIN | Edición y moderación de pendientes |
| POST /admin/categories/unify | ADMIN | Reasigna referencias y elimina origen pendiente |
| GET/PATCH /admin/settings | ADMIN | Configuración con commandId y reason al guardar |

Los errores de validación y conflicto se muestran al usuario. Los cambios de configuración no modifican selecciones existentes.

