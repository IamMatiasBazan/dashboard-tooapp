# Ficha, estado de cuenta y confirmación de cambios

## User Scenarios & Testing

- US1 (P1). El administrador abre la ficha de cliente o prestador desde Cuentas y ve los datos del rol seleccionado.
- US2 (P1). El administrador confirma la reactivación o desactivación con un motivo obligatorio. Cancelar conserva el estado anterior.
- US3 (P1). Al editar una membresía se vuelve a consultar el listado. Si la lectura no confirma el cambio, el aviso distingue esa situación de un guardado fallido.

## Functional Requirements

- FR-001. La ficha muestra el contacto disponible para cada rol.
- FR-002. El cambio de estado registra el motivo y actualiza el listado tras guardar.
- FR-003. La confirmación de membresía requiere que la tabla refleje el precio y la descripción guardados.

## Success Criteria

- SC-001. Ambas fichas abren con sus datos correspondientes.
- SC-002. El estado mostrado coincide con el resultado al volver a consultar la cuenta.
- SC-003. Una lectura anterior al cambio recibe un aviso de actualización pendiente.
