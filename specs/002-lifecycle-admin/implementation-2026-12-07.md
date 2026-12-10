# Correcciones implementadas — 2026-12-07

Segundo paso autorizado; A007–A011 aplicadas en código. A012 (visual/teclado) y A013 (aceptación coordinada) siguen abiertas.

## Arquitectura

- lifecycle_admin/models/lifecycle_admin.dart: settings y pagos tipados.
- lifecycle_admin/data/lifecycle_admin_repository.dart: HTTP mediante ApiClient y parsing de respuestas.
- lifecycle_admin/presentation/lifecycle_admin_controller.dart: carga, errores, operaciones, paginación, búsqueda y comando idempotente.
- lifecycle_admin_page: campos y presentación sin solicitudes HTTP/JSON; selección por nombre y fecha/hora local convertida a UTC con zona explícita al enviar.
- provider_reviews/models/provider_review.dart: lista, identidad, perfil, historial y detalle tipados; UI no interpreta mapas.
- core/utils/command_id.dart compartido; ApiClient.getNullableData normaliza error y data null del documento privado.

## Mejoras funcionales

- Paginar/actualizar pagos no vuelve a cargar settings. Formulario inicializado por separado; recarga de settings con cambios locales pide confirmación. Campos y flags se actualizan juntos al confirmar.
- Cambios globales/extensión y decisiones de revisión piden confirmación, mantienen motivo y preservan commandId al reintentar mismo payload.
- 401/403/409 pasan por errores de API; conflicto de revisión cierra detalle y actualiza cola. Guards de ciclo de vida para callbacks.
- Documento: primero consulta auditada y después botón «Abrir documento» bajo gesto sin await, evitando depender de un popup disparado tras petición. Se conserva opción de renovar enlace temporal. No se imprime URL completa en interfaz.
- Revisión no se cierra por barrera; PopScope protege back durante operación. Aprobación deshabilitada si hay requisitos faltantes.
- Paneles reutilizan AdminFormLayout/espaciado de grupo; aceptación de tablas/modales compactos, foco y teclado permanece pendiente.

## Verificación acreditada

Helper oficial Spec Kit: feature 002; sin hooks/checklists adicionales.
Dart format completado. Flutter analyze --no-pub --no-fatal-infos de las capas modificadas: exit 0, sin errores ni warnings; 2 infos por import Material deprecado en SDK actual.
No pruebas de navegador, tests ni aceptación externa ejecutadas; no se concede validación por el HTTP del backend ni por compilación mobile anterior.

## Límites

Búsqueda de prestador muestra hasta 100 coincidencias; refinar por nombre para encontrar el perfil. API valida elegibilidad y fecha de extensión: la UI no inventa una nueva política. No se ejecutan reembolsos ni se concede cobertura desde dashboard. Settings puede configurar obligatoriedad, pero su cumplimiento exige la nueva versión mobile desplegada.
