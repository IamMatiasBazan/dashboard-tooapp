# Data Model: Reorganización de la administración

No se agregan entidades persistidas ni se cambia el esquema del API. Esta feature presenta lecturas y ediciones sobre modelos existentes.

## Account detail

| Field | Source | Use |
|---|---|---|
| `id`, `accountType` | `GET /admin/accounts` | Select detail route and type |
| `providerProfile.id` | `GET /admin/accounts` | Provider detail, availability and review queries |
| `isAccountActive`, name, email, locality | account DTO/detail | Existing account information |

## Provider availability

| Field | Source | Display |
|---|---|---|
| `providerProfileId` | `GET /admin/providers/:id/availability` | Association to provider |
| `isAvailable` | same | Available / not available badge |
| `availabilityLocationSource` | same | Location source, when present |
| `shiftEndsAt`, `lastPulseAt` | same | Localized timestamps, when present |
| `locality.id/name` | same | Locality label |

Availability is read-only and applies only to providers.

## Received review

| Field | Source | Display/behavior |
|---|---|---|
| `id`, `contactIntentId`, `direction` | admin review list/detail | Review identity and context |
| `rating`, `comment`, `createdAt` | same | Content, score and date |
| `visibility` | same | Current visibility and hide/restore action |
| `author` | same | Reviewer name |
| audit events | review audit route | Existing moderation history |

Only `CLIENT_TO_PROVIDER` received reviews are available in this increment. The client-side reciprocal review flow remains deferred.

## Locality

| Field | Source | Rule |
|---|---|---|
| `id` | `GET /localities` | Stable identifier |
| `name` | same | Display/sort label |
| `slug` | same | Secondary detail if useful |

The endpoint returns enabled localities. No dashboard write capability exists.

## Membership tier

| Field | Editable from dashboard |
|---|---|
| `id`, `code`, `name`, `isArchived` | No |
| `description` | Yes |
| `price` | Yes |
| assignments | No |

Gold/Silver artwork is selected by stable code `GOLD`/`SILVER`; custom or missing codes use a neutral visual.
