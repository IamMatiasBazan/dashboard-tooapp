# Feature Specification: Consistencia de experiencia administrativa

**Feature Branch**: `008-admin-experience-consistency`  
**Created**: 2026-12-15  
**Status**: Draft  
**Input**: Unificar navegación, pantallas de listas, edición confiable y presentación de cuentas en la administración TooApp.

## Clarifications

### Session 2026-12-15

- Q: ¿Cómo se organiza la búsqueda y los filtros en listas con tabla según el ancho y el tipo de cuenta? → A: En desktop comparten una barra horizontal; el buscador tiene un máximo global de 360 px y los filtros se acomodan junto a él o pasan a otra línea. En ancho compacto, el buscador ocupa la fila superior y los filtros quedan debajo. Disponibilidad solo aparece al seleccionar Prestadores y se limpia al cambiar a otro tipo.
- Q: ¿Dónde se ubican las acciones principales y la unificación de categorías? → A: Actualizar permanece alineado a la derecha junto al título; crear se alinea con búsqueda y filtros. La unificación se ofrece desde los tres puntos de cada categoría pendiente, sin una tarjeta separada arriba de la tabla.

## User Scenarios & Testing

### User Story 1 - Encontrar cada pantalla en una navegación clara (Priority: P1)

Como administrador, quiero que la navegación y el encabezado indiquen el área y la pantalla que estoy usando, para orientarme sin rutas redundantes ni secciones confusas.

**Why this priority**: La estructura actual repite “Inicio” como si fuera un área y mantiene una subsección Operaciones que el responsable quiere retirar.

**Independent Test**: Recorrer todas las rutas visibles en desktop y ancho compacto y comprobar que cada una aparece una sola vez bajo la sección acordada, y que el encabezado muestra `Sección > Pantalla`.

**Acceptance Scenarios**:

1. **Given** que el administrador abre Inicio, **When** consulta el encabezado, **Then** ve `Principal > Inicio`.
2. **Given** que el administrador abre Reportes, **When** consulta la navegación, **Then** encuentra la pantalla en Personas y el encabezado indica `Personas > Reportes`.
3. **Given** que el administrador abre Trials, **When** consulta la navegación, **Then** encuentra su configuración dentro de Membresías y no como pantalla independiente.
4. **Given** que el administrador abre Pagos, **When** consulta la navegación, **Then** encuentra una pantalla independiente bajo Principal enfocada en ingresos y pagos registrados.
5. **Given** que el administrador usa un ancho compacto, **When** abre y recorre la navegación, **Then** conserva las mismas áreas y destinos disponibles sin scroll horizontal.

### User Story 2 - Administrar listas con una línea visual común (Priority: P1)

Como administrador, quiero que las pantallas de listas compartan la composición que ya me resulta cómoda en Usuarios y prestadores, para poder buscar, filtrar y actuar de forma predecible.

**Why this priority**: Hoy las pantallas similares varían en la ubicación del buscador, los filtros, las acciones y la tabla.

**Independent Test**: Abrir cada pantalla de lista y comparar jerarquía y ubicación del título, acciones, buscador, filtros y resultados en desktop y ancho compacto.

**Acceptance Scenarios**:

1. **Given** una lista que incluye búsqueda y filtros, **When** se abre en desktop, **Then** el buscador de ancho máximo 360 px y los filtros comparten una barra; si el ancho no alcanza, los filtros pasan a otra línea. En ancho compacto, el buscador ocupa una fila completa encima de los filtros.
2. **Given** que las pantallas tienen distintas cantidades de filtros o acciones, **When** se representan, **Then** conservan el mismo orden, alineación, espaciado, tipografía, controles y estados compartidos.
3. **Given** una pantalla que no necesita buscador o filtros, **When** se representa, **Then** omite esos controles sin romper la composición común.
4. **Given** cualquier ancho soportado, **When** la tabla o sus acciones ocupan más espacio, **Then** la pantalla adapta su disposición sin requerir desplazamiento horizontal.
5. **Given** que una lista contiene pocos registros, **When** se muestra en un viewport alto, **Then** el área de resultados ocupa el espacio vertical disponible bajo título, búsqueda y filtros, conservando altura constante de fila.
6. **Given** que la lista de cuentas no está filtrada por tipo Prestadores, **When** se eligen los filtros disponibles, **Then** Disponibilidad no aparece; si el tipo cambia desde Prestadores, su filtro se limpia.
7. **Given** una lista paginada con búsqueda, **When** el administrador confirma una consulta, **Then** el cliente envía la consulta y los filtros al API junto con la página actual y no descarga el conjunto completo para filtrarlo en memoria.
8. **Given** que hay una categoría pendiente y existe al menos una aprobada, **When** el administrador abre las acciones de esa fila, **Then** puede elegir Unificar, seleccionar una categoría destino y confirmar; la tabla ocupa el espacio liberado y la opción no aparece en filas que no están pendientes.
9. **Given** una lista con una acción principal de creación, **When** se abre, **Then** la acción se alinea con búsqueda/filtros y Actualizar permanece en el extremo derecho de la fila del título.

### User Story 3 - Confirmar cambios con datos del servidor (Priority: P1)

Como administrador, quiero que al guardar una edición la pantalla vuelva a mostrar el valor confirmado por el servidor y que los mensajes reflejen el resultado real, para confiar en que el cambio persistió.

**Why this priority**: Las pantallas pueden informar un error después de guardar correctamente y no muestran el nuevo valor hasta que se sale y vuelve a entrar.

**Independent Test**: Editar registros de cada tipo de pantalla, observar la respuesta del servidor, comprobar la recarga de la información y comparar el valor visible con una lectura posterior desde el contrato del API.

**Acceptance Scenarios**:

1. **Given** una edición válida, **When** el servidor confirma el guardado, **Then** la interfaz solicita nuevamente los datos del servidor y presenta el valor persistido sin requerir navegación fuera de la pantalla.
2. **Given** que el guardado falla, **When** vuelve el error del servidor, **Then** la interfaz conserva el valor anterior y muestra un error de guardado comprensible.
3. **Given** que el guardado se confirmó pero falla la recarga, **When** se informa el resultado, **Then** la interfaz distingue el guardado confirmado de la actualización visual pendiente y ofrece reintentar la lectura, sin decir que el guardado falló.
4. **Given** que una operación está en curso, **When** el administrador vuelve a accionar el control, **Then** se evita duplicar la operación y se comunica el estado actual.
5. **Given** que se reporta éxito, **When** el administrador inspecciona el registro, **Then** el dato mostrado procede de una respuesta actual del API y no de una confirmación optimista o caché local.

### User Story 4 - Encontrar y revisar cuentas sin confundir la entidad con su flujo (Priority: P2)

Como administrador, quiero un catálogo llamado Cuentas de usuario para encontrar todos los tipos de cuenta, y una bandeja de revisión que me permita atender prestadores pendientes, para distinguir la entidad de cuenta de su proceso de revisión.

**Why this priority**: Las cuentas de prestador pendientes aparecen en el catálogo general y en la revisión; sin una relación clara, ambas pantallas pueden parecer listados distintos de entidades.

**Independent Test**: Encontrar una cuenta de prestador en Cuentas de usuario, abrir su ficha, encontrar la misma solicitud en Revisión de prestadores y comprobar que ambas rutas conservan identidad, estado e historial coherentes.

**Acceptance Scenarios**:

1. **Given** que el administrador abre el catálogo de cuentas, **When** consulta la navegación y el título, **Then** identifica que reúne todas las cuentas y puede filtrar por tipo.
2. **Given** una solicitud pendiente, **When** se abre Revisión de prestadores, **Then** la pantalla funciona como bandeja de trabajo con los detalles y acciones de revisión disponibles por contrato.
3. **Given** que el administrador abre una cuenta desde cualquiera de las dos pantallas, **When** consulta la ficha, **Then** la persona, sus datos y su estado representan la misma cuenta.
4. **Given** que la API entrega un avatar temporal autorizado, **When** se muestra una cuenta o solicitud, **Then** la imagen se carga desde el origen entregado por API, se renueva mediante la lectura permitida al vencer y presenta un respaldo claro ante ausencia o error.
5. **Given** que el contrato no entrega un avatar autorizado para una de estas vistas, **When** el dashboard carga la ficha, **Then** usa un respaldo neutral y documenta la dependencia sin inventar rutas ni exponer archivos privados.

## Edge Cases

- La operación de guardado confirma el cambio, pero el refresco falla por red, timeout o sesión vencida.
- El registro cambia desde otra sesión entre la carga inicial y la lectura posterior al guardado.
- Un enlace temporal de avatar está vencido, no disponible o devuelve acceso denegado.
- La lista no contiene resultados, está cargando o falla la carga inicial.
- En ancho compacto, títulos, acciones, filtros y mensajes ocupan más de una línea.
- Un intento de acceso a una sección no autorizada recibe 401 o 403 del servidor.
- La API no ofrece una fuente de datos de ingresos agregados; no se deben calcular cifras que el contrato no respalde.

## Requirements

### Functional Requirements

- **FR-001**: La navegación DEBE retirar la subsección Operaciones y reagrupar destinos de acuerdo con esta especificación.
- **FR-002**: El encabezado de cada ruta DEBE mostrar `Sección > Pantalla`; Inicio DEBE aparecer bajo Principal.
- **FR-003**: Reportes DEBE aparecer bajo Personas.
- **FR-004**: La configuración de duración del trial DEBE aparecer en Membresías y no como una pantalla autónoma. El sistema DEBE conservar las reglas administrativas actuales y no cambiar períodos existentes fuera de las capacidades del API.
- **FR-005**: Pagos DEBE ser una pantalla independiente bajo Principal, enfocada en pagos e ingresos cuyo origen y estado estén confirmados por el API.
- **FR-006**: Las pantallas que comparten búsqueda, filtros y resultados DEBEN utilizar una composición visual y un orden comunes basados en Cuentas de usuario.
- **FR-007**: Los tokens, estilos y componentes repetidos DEBEN centralizarse; las pantallas DEBEN configurar componentes compartidos en lugar de duplicar constantes visuales.
- **FR-008**: La composición común DEBE permitir pantallas con distinto número de filtros, acciones, columnas y búsqueda sin duplicar su marco visual.
- **FR-008a**: El área de resultados DEBE expandirse hasta ocupar el espacio vertical disponible del viewport después de título, búsqueda y filtros, aunque la página tenga pocos registros; la altura de fila DEBE permanecer estable y el espacio libre debe quedar dentro de la superficie de resultados, no repartirse deformando las filas.
- **FR-009**: Después de una mutación confirmada, el cliente DEBE leer los datos actualizados desde el API antes de mostrar el nuevo valor como confirmado.
- **FR-010**: El mensaje de resultado DEBE distinguir el fallo de guardado del fallo de recarga posterior a un guardado confirmado.
- **FR-011**: Ninguna pantalla DEBE presentar una actualización optimista o valor de caché local como confirmación de persistencia.
- **FR-012**: Los errores de lectura, carga y mutación DEBEN conservar su estado distinguible y ofrecer acciones de recuperación cuando correspondan.
- **FR-013**: La pantalla Cuentas de usuario DEBE representar todos los tipos de cuenta soportados por el contrato, con filtros por tipo dentro del mismo catálogo.
- **FR-014**: Revisión de prestadores DEBE conservarse como flujo de bandeja de solicitudes pendientes, vinculada a la misma identidad de cuenta y ficha que el catálogo general.
- **FR-015**: El dashboard DEBE mostrar avatares solo desde campos y enlaces temporales autorizados que el API entregue; no DEBE fabricar rutas, persistir URLs firmadas ni acceder directamente a objetos privados.
- **FR-016**: La nueva presentación de Pagos DEBE usar únicamente datos disponibles en el contrato actual. Si no existe una métrica respaldada para ingresos, esa limitación DEBE registrarse antes de implementar cualquier agregado.
- **FR-017**: Las pantallas DEBEN conservar roles, permisos, filtros, paginación, acciones y comportamiento funcional existentes salvo cambios explícitos de esta especificación.
- **FR-018**: La administración DEBE mantener navegación y pantallas accesibles en desktop y ancho compacto, sin scroll horizontal y con controles utilizables por teclado y tecnología asistiva.
- **FR-019**: La solución DEBE respetar la arquitectura por funcionalidad y separar presentación, estado, acceso a datos y modelos tipados.
- **FR-020**: En listas con tabla, el buscador y los filtros DEBEN compartir una barra horizontal en desktop cuando haya espacio; el ancho máximo global del buscador DEBE ser 360 px y los filtros DEBEN acomodarse en una o más filas. En ancho compacto, el buscador DEBE ocupar su propia fila antes de los filtros.
- **FR-021**: El filtro Disponibilidad en Cuentas de usuario DEBE aparecer solo cuando el tipo Prestadores esté seleccionado y DEBE limpiarse al cambiar a Todos o Usuarios.
- **FR-022**: La búsqueda de listas paginadas DEBE conservar el filtrado del lado del servidor y enviar los valores de búsqueda y filtros al API; el cliente NO DEBE descargar todos los registros para filtrarlos localmente.
- **FR-023**: La unificación de categorías DEBE iniciarse desde el menú de acciones de cada fila pendiente y DEBE conservar selección de destino, confirmación, manejo de errores y refresco posterior. No DEBE ocupar una tarjeta separada en la parte superior del catálogo.
- **FR-024**: En listas compartidas, Actualizar DEBE permanecer junto al título en el extremo derecho y la acción principal de creación DEBE alinearse con el buscador y los filtros.

### Key Entities

- **Cuenta de usuario**: cuenta CLIENT o PROVIDER con sus datos disponibles, estado y, si corresponde, ficha de prestador.
- **Solicitud de revisión**: estado y datos del proceso de revisión asociados a la misma cuenta de prestador.
- **Registro de membresía**: nivel de membresía y la configuración de trial que el contrato administrativo vigente permita editar.
- **Pago**: intento o transacción financiera informada por el API, con estado y monto en su moneda declarada.
- **Lectura de lista**: resultado actual entregado por el API para una búsqueda, filtro o paginación.

## Success Criteria

### Measurable Outcomes

- **SC-001**: Todas las rutas administrativas visibles muestran sección y pantalla correctas en el encabezado, y ninguna ruta visible sigue agrupada en Operaciones.
- **SC-002**: En las listas tabulares que tienen búsqueda y filtros, estos comparten una barra con ancho de búsqueda consistente en desktop, se apilan en ancho compacto y preceden a resultados sin variaciones de estilo por implementación aislada.
- **SC-002a**: Con pocos registros, el área de resultados mantiene su altura de viewport y las filas conservan la misma altura que en listas completas.
- **SC-003**: En los recorridos de edición cubiertos, el valor persistido aparece sin salir de la pantalla después de una lectura confirmada del API.
- **SC-004**: Ningún caso con guardado confirmado y recarga fallida se comunica como fallo de guardado.
- **SC-005**: La misma cuenta conserva identidad y estado al navegar entre Cuentas de usuario y Revisión de prestadores.
- **SC-006**: Los avatares con enlace temporal vencido se recuperan mediante la lectura autorizada o muestran un respaldo neutral, sin dejar una imagen rota permanente.
- **SC-007**: La navegación y los flujos cubiertos funcionan en desktop y anchos compactos sin desplazamiento horizontal.

## Assumptions

- El listado actual de Usuarios y prestadores es la referencia visual preferida para componer listas.
- Las búsquedas de listas se delegan al API con paginación; el cliente no descarga todas las filas para filtrarlas en memoria.
- Revisión de prestadores permanece como flujo dedicado de trabajo; Cuentas de usuario es el catálogo canónico y las fichas corresponden a las mismas cuentas.
- La pantalla de Pagos presenta pagos e ingresos solo según el contrato vigente; el dashboard no crea métricas financieras no respaldadas.
- Los cambios se implementan en el repositorio de administración. Cualquier brecha que requiera cambios de API queda como dependencia para coordinación, no como modificación implícita del backend.
- La navegación sigue restringida por los permisos confirmados del servidor.

## Dependencies and Constraints

- El contrato y la implementación actual de API son autoridad para campos, operaciones, permisos, pagos, avatares y datos financieros.
- La búsqueda actual de cuentas contempla nombre, correo y teléfono; la búsqueda por DNI requiere ampliar el contrato de API y no se incluye en esta pasada.
- No se ejecutan operaciones contra la base de datos desde el agente ni se modifican datos de prueba sin autorización específica.
- Los cambios existentes sin commit en el dashboard forman parte del contexto de trabajo y deben preservarse.
