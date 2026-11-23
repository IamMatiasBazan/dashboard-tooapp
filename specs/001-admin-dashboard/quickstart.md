# Quickstart: pantalla Usuarios y prestadores

Esta guía valida la pantalla conjunta con fixtures y contratos mock. **No requiere ni permite conexión a una base de datos**. No ejecutar SQL, migraciones, Prisma contra un entorno, ni pruebas PostgreSQL para este incremento.

## Prerrequisitos

- Flutter SDK compatible con el `pubspec.yaml` de `dashboard_tooapp`.
- Node.js compatible con `api-tooapp` (`>=22 <25`) y dependencias del repositorio instaladas.
- No se requiere `DATABASE_URL`, cuenta ADMIN real ni servidor de base de datos.

## Escenarios de aceptación mock

1. Un ADMIN solicita `GET /admin/accounts` y recibe una única página con filas CLIENT y PROVIDER discriminadas.
2. `q`, tipo, localidad y estado se aplican antes del conteo; categoría/disponibilidad filtran prestadores.
3. `page`/`limit` calculan límites globales correctos; los empates de fecha se ordenan por id ascendente.
4. Cuenta CLIENT con filtro exclusivo de PROVIDER obtiene `422`; sesión ausente obtiene `401`; rol distinto de ADMIN obtiene `403`.
5. DTO de lista no contiene DNI, credenciales, tokens ni coordenadas; la fila ofrece edición permitida y cambio de estado de cuenta, sin creación/borrado, cambio de rol, verificación de prestador ni moderación de portafolio.
6. Dashboard conserva Inicio y los demás módulos; hay una sola entrada Usuarios y prestadores.
7. Flutter presenta carga, error/reintento, conjunto vacío y resultados; filtros y paginación funcionan en ancho compacto y amplio.

## Comandos focalizados para la fase de implementación

Desde `/Users/matybazan/Documents/api-tooapp`:

```bash
npx vitest run tests/unit/admin-accounts.test.ts
npx vitest run tests/unit/admin-accounts-routes.test.ts
```

Desde `/Users/matybazan/Documents/dashboard_tooapp`:

```bash
flutter test --no-pub test/src/features/accounts/accounts_page_test.dart
flutter test --no-pub test/src/features/accounts/accounts_data_source_test.dart
flutter analyze --no-pub
```

Las pruebas API deben inyectar/mokear el repositorio; las pruebas Flutter deben usar un cliente HTTP falso. No correr `test:integration`, no iniciar servicios de base de datos y no consultar datos reales.

## Resultado esperado

El endpoint aplica autorización y paginación global; la tabla muestra ambos tipos de cuenta y sus acciones PATCH permitidas; cualquier cambio visible vuelve a consultarse desde el API tras confirmación; ningún cambio de esquema o base de datos forma parte de la entrega.

## Aclaración de formularios (2026-11-23)

- Revisar los formularios de carga y edición de todos los módulos: campos consecutivos separados verticalmente por 16 px y grupos de campos separados por 24 px.
- Comprobar que los formularios largos y diálogos se desplazan verticalmente en viewport compacto, mantienen orden de foco y no recortan acciones.
- Confirmar que las zonas de búsqueda y filtros conservan la composición compacta y no heredan el espaciado de formularios.
- Para usuarios/prestadores, confirmar que el guardado usa el PATCH existente, muestra éxito solo después de la respuesta y actualiza los valores visibles al recargar el listado.

### Implementación del espaciado (2026-11-23)

- Se centralizaron 16 px entre campos y 24 px entre grupos en `AdminTheme` y se creó `AdminFormLayout` para componer formularios de manera uniforme.
- Se aplicó a formularios de categorías, reseñas, membresías, edición conjunta de cuentas y pantallas heredadas de usuarios/prestadores. Los diálogos extensos de edición de prestadores, categorías y membresías permiten desplazamiento vertical; las barras de búsqueda/filtros mantienen su espaciado compacto.
- `dart format` en los archivos afectados y `flutter analyze --no-pub` — sin hallazgos. No se agregaron ni ejecutaron pruebas automatizadas; no se usó una base de datos.
- La revisión visual manual en anchos amplios y compactos queda pendiente; por eso T110 permanece abierta.


## Ejecución en este incremento (2026-11-18)

- API: `npx vitest run tests/unit/admin-accounts.test.ts tests/unit/admin-accounts-routes.test.ts` — 2 archivos, 4 pruebas aprobadas. `npm run typecheck` — aprobado.
- Dashboard: 11 pruebas enfocadas de `accounts_data_source_test.dart`, `accounts_page_test.dart`, `router_access_test.dart` y `admin_scaffold_accessibility_test.dart` aprobadas; `flutter analyze --no-pub` sin hallazgos.
- Las pruebas usan repositorio/HTTP simulados. No se conectó ni consultó una base de datos; no se ejecutaron SQL ni migraciones.

## Quickstart: Inicio operativo (2026-11-23)

Revisar el contrato consolidado en [admin-api-matrix.md](contracts/admin-api-matrix.md). El API existente protege `GET /admin/dashboard/summary?periodDays=7|30` con `ADMIN`; esta entrega no cambia API, Prisma ni base de datos.

### Escenarios

1. El resumen autorizado se muestra con “Pendientes por resolver” antes que métricas, en orden prestadores, reseñas reportadas y contactos.
2. Las tarjetas navegan a `/accounts?accountType=PROVIDER`, `/reports` y `/contacts`; la lista de prestadores no expone aprobación, rechazo ni estado de verificación.
3. `reportedReviews` aparece como reseñas reportadas, sin afirmar equivalencia con filas en `/reports`; `contactRequests` se describe como solicitudes de contacto.
4. `registeredUsers`, `activeProviders`, `newUsers` y `newProviders` aparecen debajo de pendientes. No se presenta `publishedServices`.
5. Carga, error/reintento, respuesta vacía y 401/403 no se presentan como cifras exitosas ni como ceros inferidos.
6. Tarjetas y métricas reflowan a 1 columna bajo 768 px, 2 columnas entre 768–1199 px y 3 desde 1200 px; navegación por teclado y nombres accesibles funcionan.

### Verificación focalizada

Desde `/Users/matybazan/Documents/dashboard_tooapp`:

```bash
flutter test --no-pub test/src/features/home/
flutter analyze --no-pub
```

No ejecutar integración con PostgreSQL ni consultas reales. La revisión de navegación se limita al comportamiento Flutter y mocks HTTP.

### Ejecución de Inicio operativo (2026-11-23)

- `flutter test --no-pub test/src/features/home/home_page_test.dart test/src/app/router_access_test.dart test/src/features/accounts/accounts_page_test.dart` — 12 pruebas aprobadas, con HTTP simulado.
- `flutter analyze --no-pub` — sin hallazgos.
- `dart format` en los cinco archivos Dart afectados — completado; no quedaron cambios de formato.
- No se modificó ni ejecutó el API, no se usó una base de datos y no se ejecutó una revisión manual en navegador.
