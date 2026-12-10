# Implementation Plan: Reorganización de la administración

**Branch**: `003-admin-information-architecture` | **Date**: 2026-12-10 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `specs/003-admin-information-architecture/spec.md`

## Summary

Reorganizar los destinos del dashboard sin cambiar contratos del API: el conteo de contactos pendientes pasa a Métricas generales en Inicio; las reseñas recibidas y la disponibilidad de prestadores se consultan desde el detalle contextual de cuenta; Localidades obtiene una sección propia de solo lectura; Membresías conserva consulta y edición limitada a descripción/precio; el wordmark y las monedas locales se usan en las superficies web correspondientes.

## Technical Context

**Language/Version**: Dart con Flutter Web; SDK `^3.13.5`.

**Primary Dependencies**: Flutter, Provider, Dio y GoRouter ya presentes en `pubspec.yaml`; no se agregan paquetes.

**Storage**: Sin almacenamiento nuevo. Los datos proceden del API autenticado; marca y monedas son activos locales.

**Testing**: Guía manual de aceptación en `quickstart.md`; no se agregan pruebas automatizadas nuevas en esta feature.

**Target Platform**: Navegadores web, layouts amplios y compactos.

**Project Type**: Dashboard web Flutter.

**Performance Goals**: Mantener consultas bajo demanda al abrir detalles; no cargar reseñas/disponibilidad para cada fila de la lista de cuentas.

**Constraints**: No cambiar API ni base de datos. No ofrecer edición de localidades por falta de contrato de escritura. No ofrecer reseñas recibidas por clientes ni el flujo inverso prestador→cliente; la documentación mobile vigente lo difiere. El API actual para reseñas recibidas filtra por prestador y dirección `CLIENT_TO_PROVIDER`.

**Scale/Scope**: 5 historias: Inicio, detalles de cuenta, localidades, membresías y marca web. Se mantienen las operaciones preexistentes que se reubican; solo se retiran sus destinos globales independientes.

## Constitution Check

- **I. Cobertura trazable**: PASS. Los destinos retirados se reubican o suprimen explícitamente; Localidades es consulta separada.
- **II. API autoritativo**: PASS. Se usan operaciones actuales; localidades es solo lectura y no se crea reseña recibida por cliente.
- **III. Mínimo privilegio**: PASS. Se conservan el login ADMIN y las rutas/acciones protegidas por el servidor.
- **IV. Navegación por módulos**: PASS. Se eliminan Contactos, Reseñas y Disponibilidad del menú; se añaden Localidades.
- **V. Arquitectura por funcionalidad**: PASS. Localidades y el panel de detalle se ubican en sus features; networking permanece en data/repository.
- **VI. Desktop, móvil y accesibilidad**: PASS. Se mantiene layout adaptable, foco, semántica y scroll para tabla, detalle y formularios.
- **VII. Identidad visual**: PASS. Se reutilizan los activos aprobados de mobile y las monedas locales existentes.
- **VIII. Resultado confirmado**: PASS. Los cambios de Membresías se comunican solo tras confirmación del API; lecturas distinguen carga/vacío/error.
- **IX. Consultas eficientes**: PASS. Reseñas y disponibilidad se cargan al abrir el detalle, con paginación/filtros vigentes.
- **X. Verificación proporcional**: PASS. `quickstart.md` define aceptación manual; no se inventan suites ni métricas de cobertura.
- **Límite de base de datos**: PASS. No se consulta ni modifica ninguna base de datos ni se ejecutan migraciones.

## Project Structure

### Documentation (this feature)

```text
specs/003-admin-information-architecture/
├── spec.md
├── plan.md
├── research.md
├── data-model.md
├── quickstart.md
├── contracts/
│   └── admin-dashboard-ui.md
├── checklists/
│   └── requirements.md
└── tasks.md
```

### Source Code (repository root)

```text
assets/
└── branding/too-wordmark.png
lib/src/
├── app/
│   ├── layout/admin_scaffold.dart
│   └── router/admin_router.dart
├── features/
│   ├── accounts/presentation/
│   │   ├── accounts_page.dart
│   │   └── widgets/account_details_dialog.dart
│   ├── availability/{data,models}/
│   ├── home/presentation/home_page.dart
│   ├── localities/{data,models,presentation}/
│   ├── memberships/{data,models,presentation}/
│   └── reviews/{data,models,presentation}/
web/
├── index.html
├── manifest.json
├── favicon.png
└── icons/
```

**Structure Decision**: Mantener el proyecto Flutter por features. La lista unificada de cuentas abre un diálogo responsivo; la sección de reseñas recibidas reutiliza el data source/modelo de moderación existente con filtro de prestador. Localidades se implementa como feature de consulta que usa `GET /localities`. El router y el scaffold centralizan los destinos. La carpeta de tests no cambia.

## Complexity Tracking

No hay violaciones de la constitución que requieran excepción.
