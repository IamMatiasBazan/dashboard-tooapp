# Modelo de datos

- Category conserva id, name, status e isActive. PENDING es seleccionable, REJECTED no admite nuevas selecciones.
- ProviderProfile admite una principal nula durante el borrador y ProviderSecondaryCategory las asociaciones distintas de la principal.
- AppSettings.maxSecondaryCategories comienza en 2 y admite valores de 0 a 100. Al reducirlo se conservan las asociaciones existentes y se impiden incorporaciones mientras excedan el límite.
- ContactIntent conserva su categoría al fusionar el origen con el destino.
- AdminAuditEvent registra cambios de configuración y correcciones. La propuesta se limita a una por perfil durante onboarding.

La habilitación de búsqueda conserva las reglas existentes de verificación, disponibilidad y membresía.

