# Feature Specification: Configuración general y categorías

**Feature Branch**: `009-general-settings-categories`

**Created**: 2026-12-16

**Status**: Draft

## User Scenarios & Testing

### User Story 1 - Configuración general (P1)

Administración consulta y modifica el máximo de secundarias y la duración del trial para nuevas altas, conservando confirmación, motivo y auditoría.

**Independent Test**: Ejecutar el recorrido con datos de prueba y verificar el resultado y los permisos.

**Acceptance Scenarios**

1. Dado un usuario autorizado y datos válidos, al completar el recorrido se refleja el resultado confirmado.
2. Dado un dato inválido o un fallo de red, al guardar se informa el error y se conserva la edición recuperable.

### User Story 2 - Moderación (P1)

Desde el catálogo se editan nombres y se fusionan pendientes con aprobadas. La confirmación explica el alcance y se refresca la lista.

**Independent Test**: Ejecutar el recorrido con datos de prueba y verificar el resultado y los permisos.

**Acceptance Scenarios**

1. Dado un usuario autorizado y datos válidos, al completar el recorrido se refleja el resultado confirmado.
2. Dado un dato inválido o un fallo de red, al guardar se informa el error y se conserva la edición recuperable.

### User Story 3 - Corrección de perfil (P2)

Administración asigna una categoría existente a un perfil concreto mediante la gestión de cuentas y sus permisos.

**Independent Test**: Ejecutar el recorrido con datos de prueba y verificar el resultado y los permisos.

**Acceptance Scenarios**

1. Dado un usuario autorizado y datos válidos, al completar el recorrido se refleja el resultado confirmado.
2. Dado un dato inválido o un fallo de red, al guardar se informa el error y se conserva la edición recuperable.

## Edge Cases

- Categorías repetidas, inactivas o rechazadas no se agregan como nuevas selecciones.
- Un cambio concurrente del límite se valida al guardar. Las selecciones existentes se conservan si el máximo baja.
- La fusión evita duplicados y conserva referencias históricas. Usuarios sin permisos no pueden moderar ni configurar.

## Requirements

### Functional Requirements

- **FR-001**: Una principal obligatoria y no editable por el prestador tras el alta.
- **FR-002**: Secundarias opcionales con máximo configurable inicial de 2.
- **FR-003**: Una propuesta durante onboarding para la principal; las secundarias provienen del catálogo.
- **FR-004**: Las propuestas pendientes pueden utilizarse según las reglas de habilitación.
- **FR-005**: Búsqueda con principales primero, secundarias después y sin duplicados.
- **FR-006**: Moderación administrativa y fusión transaccional de referencias.
- **FR-007**: Configuración general con límite de secundarias y duración del trial existente.
- **FR-008**: Respetar permisos, auditoría y validación del servidor.
- **FR-009**: Mantener la identidad visual y los componentes compartidos.

### Key Entities

- Categoría, perfil de prestador, asociación secundaria, configuración de aplicación y contacto.

## Success Criteria

- **SC-001**: Ningún guardado nuevo excede el límite ni duplica la principal.
- **SC-002**: Las coincidencias principales preceden a las secundarias en la secuencia paginada.
- **SC-003**: Una fusión preserva referencias y evita asociaciones duplicadas.
- **SC-004**: La configuración y el perfil reflejan los valores confirmados al recargar.

## Reglas compartidas

- Una categoría principal obligatoria, bloqueada para el prestador tras el onboarding.
- Hasta dos secundarias inicialmente, opcionales, seleccionables mediante chips y editables desde el perfil. El máximo es configurable por administración.
- Una propuesta de categoría principal durante onboarding. Las secundarias se seleccionan del catálogo existente.
- Las categorías pendientes funcionan provisionalmente. La habilitación del perfil y la membresía determinan la visibilidad.
- La búsqueda prioriza todas las coincidencias principales y luego las secundarias, sin repetir prestadores entre páginas.
- Administración puede editar nombres y fusionar pendientes con aprobadas, reasignando perfiles y contactos y eliminando asociaciones duplicadas.
- Renombrar una categoría afecta a todos sus usuarios. Corregir la categoría de una persona afecta solo su perfil.
- La descripción no agrega coincidencias de búsqueda. No se incluyen subcategorías jerárquicas.

## Consideraciones de Dashboard

Usar componentes compartidos de listas y formularios, navegación existente y estados de carga, error y guardado. Contraseña de administrador y ajustes adicionales quedan para futuras iteraciones.


## Decisiones de onboarding

El registro crea una cuenta y un perfil en borrador sin oficio principal. El prestador selecciona o propone la principal en onboarding. El envío exige una principal válida. Después del primer envío, las correcciones de la principal corresponden a administración.

## Criterios de aceptación adicionales

- Al proponer una categoría existente sin distinguir mayúsculas, se informa el conflicto y se conserva el borrador.
- Tras una propuesta exitosa, el prestador no puede crear otra durante el onboarding.
- Al reducir el límite, los servicios guardados se conservan. El prestador puede quitarlos y no agregar otros hasta cumplir el límite.
- Si una categoría se fusiona con la principal de un perfil, se elimina la asociación secundaria redundante.
- Una corrección administrativa de un perfil en revisión invalida la confirmación de una revisión anterior.
- El límite y el trial se guardan de manera independiente con motivo y auditoría.
