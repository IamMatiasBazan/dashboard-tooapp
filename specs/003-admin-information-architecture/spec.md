# Feature Specification: Reorganización de la administración

**Feature Branch**: `003-admin-information-architecture`

**Created**: 2026-12-10

**Status**: Draft

**Input**: User description: Reorganizar la navegación y las vistas del dashboard: llevar contactos a las métricas de Inicio; consultar reseñas desde el detalle de las cuentas; mantener Localidades como sección propia; ver disponibilidad dentro del detalle de prestadores, nunca de clientes; limitar Membresías a consultar niveles y editar descripción y precio; aplicar el wordmark TÖÖ y las monedas Gold/Silver tomadas de mobile en todo el dashboard web.

## User Scenarios & Testing *(mandatory)*

### User Story 1 — Consultar métricas de contactos en Inicio (Priority: P1)

Como administrador, quiero consultar la cantidad de contactos pendientes desde Inicio para ver esa actividad junto con las demás métricas sin navegar a una pantalla exclusiva.

**Why this priority**: La pantalla de contactos se considera innecesaria y sus datos ya forman parte del resumen administrativo.

**Independent Test**: Abrir Inicio y comprobar que la métrica de contactos se ve junto a las métricas generales y no navega a una sección de contactos.

**Acceptance Scenarios**:

1. **Given** que Inicio carga correctamente el resumen, **When** el administrador consulta las métricas generales, **Then** ve el valor de contactos pendientes informado por el sistema.
2. **Given** que la navegación administrativa está visible, **When** el administrador recorre sus destinos, **Then** no encuentra una pantalla independiente de Contactos.

### User Story 2 — Consultar actividad dentro del detalle de una cuenta (Priority: P1)

Como administrador, quiero abrir el detalle de una cuenta para consultar ahí la información relacionada con esa persona, incluidas sus reseñas recibidas como prestador y la disponibilidad laboral propia de esa función.

**Why this priority**: Las reseñas y la disponibilidad deben dar contexto a la ficha, no ocupar destinos principales independientes.

**Independent Test**: Abrir los detalles de una cuenta cliente y de una cuenta prestador y comprobar que cada ficha muestra solo información respaldada y propia de ese tipo.

**Acceptance Scenarios**:

1. **Given** una ficha de prestador, **When** el administrador abre su detalle, **Then** puede consultar su disponibilidad y las reseñas de clientes que recibió.
2. **Given** una ficha de cliente, **When** el administrador abre su detalle, **Then** no se le presenta disponibilidad laboral ni una lista de reseñas recibidas no respaldada por el flujo actual.
3. **Given** que la navegación está visible, **When** el administrador recorre sus destinos, **Then** no encuentra pantallas independientes de reseñas o disponibilidad.
4. **Given** una reseña recibida por un prestador, **When** el administrador abre su detalle, **Then** conserva la consulta de detalle/auditoría y las acciones de visibilidad ya respaldadas por el servidor.

### User Story 3 — Consultar localidades desde una sección propia (Priority: P2)

Como administrador, quiero encontrar las localidades en su propia sección para consultarlas sin tener que abrir filtros de cuentas o prestadores.

**Why this priority**: Localidades es una entidad compartida que conserva valor como área de consulta independiente.

**Independent Test**: Abrir Localidades desde la navegación y comprobar que la lista refleja las localidades devueltas por el sistema.

**Acceptance Scenarios**:

1. **Given** que el administrador abre Localidades, **When** la consulta termina, **Then** ve las localidades disponibles y un estado vacío o de error comprensible cuando corresponda.
2. **Given** que el contrato vigente no ofrece operaciones administrativas de escritura, **When** se muestra una localidad, **Then** no se ofrecen controles para modificarla ni se simula una escritura.
3. **Given** la navegación administrativa, **When** el administrador busca Localidades, **Then** la encuentra como sección propia.

### User Story 4 — Consultar y editar lo permitido en Membresías (Priority: P2)

Como administrador, quiero consultar los niveles de membresía y actualizar solo su descripción y precio para mantener la información comercial sin alterar su identidad ni asignaciones.

**Why this priority**: El alcance administrativo de membresías queda reducido a los dos campos que el responsable aprobó por ahora.

**Independent Test**: Consultar los niveles y editar la descripción o el precio de uno, comprobando que el nombre, el código estable y las asignaciones no se editan desde esta vista.

**Acceptance Scenarios**:

1. **Given** un nivel Gold o Silver, **When** el administrador consulta el catálogo, **Then** ve su moneda correspondiente y sus datos disponibles.
2. **Given** un nivel existente, **When** el administrador lo edita, **Then** solo puede cambiar descripción y precio.
3. **Given** la pantalla de Membresías, **When** el administrador la utiliza, **Then** no puede crear niveles, archivarlos ni asignarlos a prestadores.
4. **Given** un nivel personalizado o un código desconocido, **When** se muestra en el catálogo, **Then** el dashboard usa un recurso neutral sin atribuirle una moneda Gold o Silver.

### User Story 5 — Reconocer la marca TÖÖ en el dashboard web (Priority: P2)

Como administrador, quiero encontrar el wordmark aprobado y las monedas de membresía de forma consistente para reconocer la marca en todas las superficies del dashboard web.

**Why this priority**: La administración debe compartir los activos de marca vigentes de mobile, adaptados al espacio disponible en web.

**Independent Test**: Revisar acceso, shell autenticado, Inicio, Membresías y metadatos/iconos web en desktop y ancho compacto.

**Acceptance Scenarios**:

1. **Given** que el wordmark TÖÖ aprobado está disponible, **When** se muestran zonas de marca del dashboard, **Then** se utiliza ese activo en lugar de reconstruir el wordmark con texto.
2. **Given** que el código del nivel es GOLD o SILVER, **When** se muestra ese nivel en el dashboard, **Then** se usa la moneda local correspondiente.
3. **Given** que el dashboard se muestra en un ancho compacto o amplio, **When** se adaptan las zonas de marca, **Then** los activos conservan proporción, legibilidad y espacio suficiente.

### Edge Cases

- El resumen no carga, no contiene un valor válido de contactos o falla la red.
- La ficha de cuenta no incluye un perfil de prestador válido, o la consulta de disponibilidad/reseñas devuelve un error.
- Una cuenta cliente no tiene reseñas recibidas según las capacidades actuales del servidor.
- La consulta de localidades devuelve una lista vacía o falla.
- La membresía usa un código personalizado, no tiene descripción o el servidor rechaza la actualización del precio.
- Un activo de marca o moneda no puede cargarse en una superficie web.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: Inicio MUST presentar el total de contactos pendientes como una métrica general junto con los otros indicadores administrativos.
- **FR-002**: La navegación MUST omitir destinos independientes de Contactos, Reseñas y Disponibilidad.
- **FR-003**: El detalle de cada cuenta MUST permitir consultar información contextual de la cuenta seleccionada.
- **FR-004**: El detalle de prestadores MUST presentar su disponibilidad laboral y las reseñas `CLIENT_TO_PROVIDER` recibidas que el sistema exponga, conservando consulta de detalle/auditoría y acciones de visibilidad existentes.
- **FR-005**: El detalle de clientes MUST omitir disponibilidad laboral y MUST NOT presentar una sección de reseñas recibidas mientras el flujo `PROVIDER_TO_CLIENT` siga diferido.
- **FR-006**: Localidades MUST figurar como sección propia y MUST mostrar solamente datos que autorice la capacidad vigente del sistema.
- **FR-007**: Membresías MUST permitir consultar niveles y editar únicamente descripción y precio; nombre, código, archivo y asignaciones quedan fuera de las acciones disponibles.
- **FR-008**: Los niveles identificados con código GOLD o SILVER MUST mostrar la moneda local correspondiente; otros códigos MUST usar un recurso neutral.
- **FR-009**: Las superficies de marca web MUST usar el wordmark TÖÖ aprobado tomado de los activos locales de mobile, manteniendo su proporción en layouts compactos y amplios.
- **FR-010**: El dashboard MUST comunicar estados de carga, vacío y error para las consultas de Inicio, detalle de cuenta, reseñas, disponibilidad, localidades y membresías.
- **FR-011**: El detalle de prestador MUST mostrar inicio/vencimiento de trial y cobertura paga; si el perfil tiene trial iniciado y aún no tiene cobertura paga, debe permitir extenderlo a una fecha posterior con motivo. La API valida elegibilidad y registra la auditoría.
- **FR-012**: La administración MUST NOT exponer controles para editar versión/build móvil ni flags de obligatoriedad/verificación de versión.
- **FR-013**: La extensión individual del trial MUST estar dentro del detalle de la cuenta prestadora; no debe requerir una sección o búsqueda administrativa aparte.

### Key Entities

- **Cuenta administrativa**: persona cliente o prestador con datos de identidad, estado y contexto que se pueda consultar según el contrato vigente.
- **Reseña recibida**: evaluación `CLIENT_TO_PROVIDER` asociada a un prestador y a su autor, con visibilidad y fecha según los datos disponibles.
- **Disponibilidad del prestador**: estado laboral del prestador, incluyendo localidad y vigencia cuando estén presentes en el resumen devuelto.
- **Localidad**: ubicación habilitada devuelta por el sistema.
- **Nivel de membresía**: nivel identificado por código estable, nombre, descripción, precio y estado.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: El 100% de los destinos visibles de la navegación coincide con las secciones independientes aprobadas; Contactos, Reseñas y Disponibilidad no aparecen como destinos.
- **SC-002**: Un administrador puede identificar el conteo de contactos pendientes desde Inicio sin abrir otra pantalla.
- **SC-003**: En el detalle de un prestador se puede acceder a su disponibilidad y a las reseñas que recibió; un cliente nunca muestra disponibilidad laboral.
- **SC-004**: Los controles de edición de membresía permiten cambiar solo descripción y precio.
- **SC-005**: En el dashboard web, el wordmark aparece en todas las superficies de marca identificadas y Gold/Silver usan sus monedas correctas cuando la respuesta contiene sus códigos estables.

## Assumptions

- La navegación actual de Personas ya agrupa Usuarios y Prestadores en una pantalla de cuentas unificada; el detalle se abre desde esa lista.
- La API ofrece un resumen administrativo que incluye `contactRequests`, y consultas administrativas separadas de reseñas recibidas y disponibilidad para prestadores.
- La API ofrece actualmente lectura de localidades habilitadas, pero no operaciones administrativas de alta, edición o desactivación.
- Los activos `too-wordmark.png`, `coin-gold-too.png` y `coin-silver-too.png` del repositorio mobile son las fuentes aprobadas; los iconos del navegador pueden usar el icono de aplicación de mobile cuando el formato cuadrado lo requiera.
- El ciclo definido en Speckit actual crea una reseña pública cliente→prestador solo para contactos completados; contactos cancelados/no realizados no la crean. La calificación prestador→cliente y el recordatorio posterior para trabajos reprogramados están diferidos y no se agregan en esta feature.

## Incremento Speckit — simplificación de trials y configuración móvil (2026-12-10)

La versión/build y sus flags son configuración del producto que mantiene el programador fuera del dashboard. El ajuste de duración general para trials nuevos y la tabla de pagos se conservan; no se ofrece prolongación global de trials activos. La extensión individual se opera en el detalle del prestador, como una acción contextual con motivo; solo se puede proponer una fecha posterior y la API determina si el perfil es elegible.
- La sección Localidades es de consulta de localidades habilitadas porque la API no ofrece operaciones administrativas de escritura.
