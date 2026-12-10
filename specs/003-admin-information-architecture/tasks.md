# Tasks: Reorganización de la administración

**Input**: Design documents from `specs/003-admin-information-architecture/`

**Prerequisites**: `plan.md`, `spec.md`, `research.md`, `data-model.md`, `contracts/admin-dashboard-ui.md`, `quickstart.md`

**Tests**: No automated test tasks were requested. Acceptance scenarios are recorded in `quickstart.md`.

## Phase 1: User Story 1 — Contactos como métrica en Inicio (Priority: P1)

**Independent Test**: Inicio muestra el conteo de contactos pendientes como métrica general y ninguna acción abre una pantalla de contactos.

- [X] T001 [P] [US1] Mover `summary.contactRequests` desde la cola de pendientes a Métricas generales y adaptar `_MetricOverview` para tres métricas responsivas en `lib/src/features/home/presentation/home_page.dart`.
- [X] T002 [US1] Quitar el destino Contactos del drawer y la ruta `/contacts` del router, conservando la lectura del resumen en `lib/src/app/layout/admin_scaffold.dart` y `lib/src/app/router/admin_router.dart`.

## Phase 2: User Story 2 — Reseñas y disponibilidad en el detalle contextual (Priority: P1)

**Independent Test**: Abrir una cuenta desde la lista; clientes no muestran disponibilidad ni reseñas recibidas no soportadas; prestadores muestran disponibilidad y sus reseñas recibidas con estado de carga/error, detalle/auditoría y acción de visibilidad existente.

- [X] T003 [US2] Añadir apertura de detalle al seleccionar una fila de cuenta y mostrar los datos de cliente/prestador mediante un diálogo adaptable en `lib/src/features/accounts/presentation/accounts_page.dart`.
- [X] T004 [US2] Incorporar al detalle de prestador la consulta bajo demanda de disponibilidad y su presentación de localidad, estado, fin de jornada y último pulso en `lib/src/features/accounts/presentation/accounts_page.dart` y `lib/src/features/availability/data/availability_remote_data_source.dart`.
- [X] T005 [US2] Reubicar en el detalle del prestador la lista paginada de reseñas recibidas, detalle/auditoría y moderación de visibilidad existentes, reutilizando `lib/src/features/reviews/{data,models}/` desde `lib/src/features/accounts/presentation/accounts_page.dart`.
- [X] T006 [US2] Quitar Reseñas y Disponibilidad del drawer/router y retirar sus pantallas globales no utilizadas, manteniendo `/provider-reviews` como cola distinta de revisión de onboarding.

## Phase 3: User Story 3 — Localidades como sección propia (Priority: P2)

**Independent Test**: El administrador abre Localidades desde el menú, ve localidades habilitadas o estados vacíos/error y no encuentra acciones de escritura.

- [X] T007 [P] [US3] Crear la consulta tipada y pantalla de solo lectura para `GET /localities` en `lib/src/features/localities/data/localities_remote_data_source.dart`, `lib/src/features/localities/data/localities_repository.dart`, `lib/src/features/localities/models/admin_locality.dart` y `lib/src/features/localities/presentation/localities_page.dart`.
- [X] T008 [US3] Registrar `/localities` en GoRouter y agregar Localidades como destino independiente del grupo Gestión en `lib/src/app/router/admin_router.dart` y `lib/src/app/layout/admin_scaffold.dart`.

## Phase 4: User Story 4 — Membresías con edición limitada (Priority: P2)

**Independent Test**: El catálogo mantiene datos y monedas Gold/Silver; para tiers existentes se pueden guardar descripción/precio, sin acciones de alta, archivo, asignación o edición de nombre.

- [X] T009 [US4] Limitar la presentación de Membresías a consulta y edición de descripción/precio, quitando alta, archivo y asignación en `lib/src/features/memberships/presentation/memberships_page.dart`.
- [X] T010 [US4] Restringir el diálogo y el PATCH de nivel a descripción/precio, conservar `code` y las monedas locales Gold/Silver y retirar controladores/validaciones de nombre en `lib/src/features/memberships/data/memberships_remote_data_source.dart` y `lib/src/features/memberships/presentation/memberships_page.dart`.

## Phase 5: User Story 5 — Marca consistente en el dashboard web (Priority: P2)

**Independent Test**: El wordmark local aparece en acceso, shell e Inicio; la pestaña/PWA usa el icono de mobile y las monedas permanecen locales, legibles y proporcionadas.

- [X] T011 [P] [US5] Copiar el wordmark aprobado desde `too_app_mobile/assets/logo/too-wordmark.png` a `assets/branding/too-wordmark.png`, registrarlo en `pubspec.yaml` y usarlo en login, drawer y portada de Inicio en `lib/src/features/access/presentation/login_page.dart`, `lib/src/app/layout/admin_scaffold.dart` y `lib/src/features/home/presentation/home_page.dart`.
- [X] T012 [P] [US5] Reemplazar favicon, iconos de navegador/PWA y metadatos genéricos por los activos de marca aprobados de mobile en `web/favicon.ico`, `web/icons/`, `web/index.html` y `web/manifest.json`.
- [X] T013 [US5] Confirmar que Membresías selecciona monedas solo por código estable GOLD/SILVER y conserva fallback neutral con activos locales en `lib/src/features/memberships/presentation/membership_coin.dart`, `lib/src/features/memberships/presentation/memberships_page.dart` y `pubspec.yaml`.

## Phase 6: User Story 6 — Simplificar la administración de ciclo (Priority: P2)

**Independent Test**: La configuración móvil no aparece como una operación del administrador; la extensión individual se ejecuta desde la ficha del prestador y no hay una sección adicional para buscarlo.

- [X] T014 [US6] Quitar edición de versión/build, flags móviles y extensión global de trials activos de Trials y pagos; conservar duración por defecto para nuevos trials y pagos en `lib/src/features/lifecycle_admin/`.
- [X] T015 [US6] Mostrar fechas de trial/cobertura en el detalle y ofrecer extensión individual con fecha posterior, motivo, command ID e idempotencia usando la operación API existente en `lib/src/features/accounts/presentation/accounts_page.dart`.
- [X] T016 [US6] Exponer las fechas necesarias desde `GET /admin/providers/:providerProfileId` y documentarlas en API Speckit `specs/013-lifecycle-mvp/contracts/api.md`; conservar la validación de elegibilidad en servidor.

## Dependencies and Execution Order

- T001–T002 completan Inicio y navegación de Contactos.
- T003 debe completarse antes de T004 y T005, que extienden el diálogo de prestador.
- T006 se completa después de reubicar disponibilidad/reseñas en T004–T005.
- T007 debe completarse antes de T008, que publica la nueva ruta.
- T009 y T010 se ejecutan secuencialmente porque comparten la pantalla de Membresías.
- T011 y T012 pueden ejecutarse en paralelo después de confirmar activos de mobile; T013 verifica la integración de monedas ya presentes.

## Parallel Opportunities

- T001 y T007 pueden trabajarse en paralelo en archivos distintos.
- T011 y T012 pueden trabajarse en paralelo en archivos distintos.
- T004 y T005 comparten el diálogo de detalle y deben integrarse secuencialmente.

## Implementation Strategy

1. Completar US1 para quitar el destino de Contactos y convertir su conteo en métrica.
2. Completar US2 para concentrar reseñas/disponibilidad en fichas de prestador antes de retirar rutas globales.
3. Completar US3, US4 y US5 en sus módulos aislados.
4. Usar `quickstart.md` como guía de aceptación manual cuando el dashboard se ejecute en web.
