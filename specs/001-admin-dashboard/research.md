# Research: pantalla conjunta Usuarios y prestadores

**Feature**: `001-admin-dashboard`  
**Fecha**: 2026-11-18

## Decision: endpoint combinado de lectura con paginación global

Implementar `GET /admin/accounts` dentro de `src/modules/admin-read/` y protegerlo con el guard existente `authenticate` + `requireRole('ADMIN')`. Las listas actuales `/admin/users` y `/admin/providers` tienen parámetros de página separados; mezclarlas en Flutter produciría páginas globales incorrectas. El endpoint nuevo combina filas CLIENT y PROVIDER, aplica filtros antes del conteo y devuelve una única página ordenada globalmente.

**Rationale**: el usuario aprobó una sola pantalla y búsqueda/paginación globales. Las entidades ya existen; se reutilizan las consultas de `User` y `ProviderProfile`, sin cambio de esquema ni migración. La autorización sigue en servidor.

**Alternatives considered**:
- Combinar páginas en el cliente: descartado porque páginas independientes no garantizan orden ni límites globales.
- Crear una nueva entidad/tabla de cuenta: descartado; duplicaría el modelo `User` y requeriría cambios de esquema innecesarios.
- Añadir escritura/edición desde la lista: se descartó en la decisión inicial de 2026-11-18 y luego se aprobó mediante el Addendum 2026-11-23 usando los PATCH existentes.

**Implementation note**: obtener candidatos suficientes de cada rama de rol, ordenar con una única clave estable (`createdAt DESC, User.id ASC`) y recortar la página global; calcular `total` con los filtros de ambas ramas. No concatenar resultados de las páginas actuales. El límite de página se conserva en 100. No hay objetivo de latencia aprobado; registrar el costo de páginas profundas para una revisión posterior si el volumen real lo requiere.

## Decision: contrato paginado `admin-read`

Usar `page` (1 por defecto), `limit` (20 por defecto, máximo 100), `q` (máximo 100), `accountType`, `isAccountActive`, `localityId`, `categoryId` y `isAvailable`, según aplicabilidad por tipo. La respuesta es `{data,total,page,limit}`, como las listas paginadas actuales de `admin-read`.

## Decisión inicial (2026-11-18): módulo Flutter de solo lectura

Crear `features/accounts/` y una ruta/entrada `Usuarios y prestadores`. Mantener los demás módulos. En esa fecha, la pantalla se definió con una tabla, filtros, paginación global, carga/error/vacío/reintento y sin acciones de edición, estado o moderación. La restricción de solo lectura fue reemplazada por el Addendum 2026-11-23.

## Addendum 2026-11-23: acciones permitidas y espaciado de formularios

La decisión de solo lectura anterior fue reemplazada por la aclaración vigente de FR-024/FR-025: la pantalla conjunta admite edición de campos permitidos a través de los GET/PATCH administrativos existentes. El listado `GET /admin/accounts` sigue siendo de lectura y no contiene campos de escritura; la edición requiere cargar detalle (`GET /admin/users/:userId` o `GET /admin/providers/:providerProfileId`), enviar el PATCH correspondiente y volver a consultar el listado tras la respuesta confirmada. El estado de cuenta se actualiza con `PATCH /admin/users/:userId/account-status`; no es una decisión de verificación del prestador. No se agregan rutas, métodos ni cambios de esquema.

Para la separación visual, aplicar un patrón común de formulario de carga/edición con 16 px entre campos y 24 px entre grupos. Esto da consistencia a formularios largos y diálogos sin afectar densidad de búsqueda/filtros; estos últimos se mantienen compactos. No requiere paquetes ni cambios de modelo. Validar responsividad, foco/teclado y las distancias indicadas.

## Decision: verificación sin base de datos

La estrategia usa pruebas de unidad de servicio/repositorio mockeado y pruebas de widget/data source Flutter con respuestas de fixture. No se conecta a PostgreSQL, no se ejecutan consultas/SQL, y no se crean ni aplican migraciones.
