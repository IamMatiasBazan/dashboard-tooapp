# Feature Specification: Aprobación de clientes y email de bienvenida

**Feature Branch**: `015-client-approval-notice`  
**Created**: 2026-12-30  
**Status**: Specified

## User Story

Como administrador, puedo usar la acción existente de activar una cuenta de cliente pendiente. Al confirmar esa transición, el servidor envía al cliente un email de bienvenida que confirma que ya puede ingresar a TooApp.

El flujo de revisión profesional existente también envía un email de aceptación al prestador cuando el administrador aprueba su perfil.

## Acceptance Scenarios

1. **Given** un cliente nuevo pendiente, **When** el administrador pulsa activar y confirma el motivo, **Then** el dashboard informa que la operación se procesó y el servidor envía el email.
2. **Given** que una cuenta ya está activa, **When** el administrador repite una activación, **Then** no se crea un segundo email de bienvenida por esa operación idempotente.
3. **Given** que el servicio SMTP no está disponible, **When** se activa la cuenta, **Then** el dashboard conserva el resultado exitoso de activación y el servidor registra el fallo de email.
4. **Given** un prestador con revisión pendiente, **When** el administrador aprueba su perfil, **Then** el servidor envía el email de aceptación después de confirmar la decisión.

## Requirements

- **FR-001**: El dashboard MUST seguir usando `PATCH /admin/users/:userId/account-status` con `isAccountActive=true` y el comando idempotente existente.
- **FR-002**: El dashboard MUST mostrar el resultado del cambio de cuenta sin asumir que el proveedor SMTP confirmó entrega.
- **FR-003**: La notificación de aceptación se genera en API únicamente en una transición real de CLIENT inactivo a activo.
- **FR-004**: La aprobación profesional de un PROVIDER genera el email una sola vez para la decisión idempotente.
- **FR-005**: No se requiere una migración ni acceso directo a la base de datos.

## Scope Decision

El dashboard ya ofrece filtros, detalle y activación/reactivación de cuentas. Esta feature usa ese control sin añadir una pantalla ni cambiar el contrato; el nuevo comportamiento de email vive en la API.
