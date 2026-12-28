# Reseñas en desacuerdo

**Feature**: 014-review-disputes
**Status**: Approved scope

## User Scenarios & Testing

### US1 — Consultar desacuerdos (P1)
Un administrador autorizado abre la sección de reseñas y filtra los desacuerdos. Puede consultar el prestador, cliente, fecha y calificación retenida. No se crea una tarea obligatoria.

### Acceptance
1. El listado muestra solo desacuerdos al activar el filtro.
2. Un administrador sin acceso no puede consultar los datos.
3. Los desacuerdos no afectan promedios públicos.

## Requirements
- FR-001 Mostrar los desacuerdos de contactos con resultado contradictorio.
- FR-002 Permitir consultar datos sin generar tareas ni plazos.

## Success Criteria
El administrador puede localizar y leer un desacuerdo desde la sección de reseñas.
