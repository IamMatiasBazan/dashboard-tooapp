# Plan: Approved administration design
Dart/Flutter Web with existing packages. No API or database changes.

## Constitution check
Uses approved centralized tokens, persistent navigation, responsive layouts, accessible actions, and existing API capabilities.

## Implementation
1. Extend AdminTheme and shared table/badge styling.
2. Add AdminListWorkspace and AdminFilterSelect as reusable layout primitives.
3. Apply the workspace to accounts, retaining current state and callbacks.
4. Simplify shared page/filter headings; retain trailing actions.
5. Apply soft selected navigation globally.
6. Document the visual standard and approved reference; format and analyze changed code.

## Validation
Dart format/analyze on changed layout/theme/account files, git diff whitespace check and official Spec Kit prerequisites. Manual browser acceptance remains required for final pixel comparison.
