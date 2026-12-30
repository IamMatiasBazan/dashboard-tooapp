# Implementation Plan: Email en aprobación de cliente

**Branch**: `015-client-approval-notice` | **Date**: 2026-12-30 | **Spec**: [spec.md](spec.md)

## Summary

La UI ya ofrece activar cuentas y aprobar revisiones profesionales mediante acciones administrativas. Se conservan esos flujos; API envía email al activar un CLIENT o aprobar un PROVIDER.

## Technical Context

- **Language**: Dart / Flutter
- **Testing**: No se agregan ni ejecutan pruebas
- **Constraints**: No cambiar endpoint ni acceder a la DB desde el dashboard.

## Design

- La llamada actual contiene motivo y `commandId`; no requiere campos nuevos.
- El dashboard sigue comunicando el resultado del cambio de cuenta, no la entrega SMTP.
- La API es dueña del email y del manejo de fallos SMTP.

## Constitution Check

No se requiere implementación de UI en este repo porque la acción ya existe.
