# Búsqueda automática de cuentas

## User Scenarios & Testing

### US1 — Filtrar Cuentas mientras se escribe (P1)
Después de escribir tres caracteres de un nombre, correo o teléfono, el administrador obtiene resultados sin presionar Enter. Si sigue editando rápidamente, la lista se actualiza para la última consulta. Al borrar a menos de tres caracteres se recupera la lista con los demás filtros vigentes.

## Functional Requirements

- FR-001. La búsqueda automática comienza con tres caracteres después de quitar espacios exteriores.
- FR-002. Cambiar la consulta vuelve a la primera página, conserva los demás filtros y usa la búsqueda paginada existente.
- FR-003. Una respuesta anterior a la última consulta aplicada no reemplaza sus resultados.
- FR-004. Limpiar el campo, cambiar otros filtros o cerrar la pantalla cancela cualquier búsqueda programada que haya quedado obsoleta. La entrada respeta el máximo de 100 caracteres del contrato.

## Success Criteria

- SC-001. Escribir «ad» no envía un filtro de texto. «ada» carga la página uno automáticamente.
- SC-002. Escribir una segunda consulta antes de que termine la primera deja visibles los resultados de la segunda cuando ambas respuestas llegan.
- SC-003. Al volver a «ad» se retira el filtro de texto y se conserva, por ejemplo, el filtro de rol.
