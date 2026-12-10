# Admin Dashboard UI Contract

## Navigation

- Keep `/` (Inicio), `/reports`, `/accounts`, `/provider-reviews`, `/lifecycle-admin`, `/categories`, `/memberships` and `/localities`.
- Remove `/contacts`, `/reviews` and `/availability` as standalone destinations. Their provider-received-review and availability content is available only from the relevant provider account detail; contacts remain a Home metric.
- Keep `/provider-reviews` distinct: it is the onboarding approval queue and is not the received customer-rating list.

## Read operations

| UI surface | Existing operation | Scope |
|---|---|---|
| Home contact metric | `GET /admin/dashboard/summary` | Read `pending.contactRequests`; no navigation link |
| Unified accounts list/detail | `GET /admin/accounts`, account/provider detail reads | Existing account type and IDs |
| Provider availability panel | `GET /admin/providers/:providerProfileId/availability` | Read-only provider data |
| Provider received-review panel | `GET /admin/reviews?providerProfileId=...` | `CLIENT_TO_PROVIDER` rows, existing pagination |
| Review detail/history | `GET /admin/reviews/:reviewId`, `GET /admin/reviews/:reviewId/audit` | Existing ADMIN access |
| Localities page | `GET /localities` | Enabled rows only; read-only |
| Membership catalog | `GET /admin/membership-tiers` | Existing tier data/code |

## Write operations

- Provider review visibility may use the current `PATCH /admin/reviews/:reviewId/visibility` action with reason and CSRF protection; preserve the current confirmation/audit feedback.
- Existing membership tier may be updated through `PATCH /admin/membership-tiers/:tierId`, sending only `description` and `price` with CSRF protection. No reason field is required by the current API schema. No create/archive/assign action is exposed.
- Provider detail reads trial/coverage dates from `GET /admin/providers/:providerProfileId`. Individual extension uses `POST /admin/providers/:providerProfileId/trial-extension` with a generated command ID, later `newEndsAt`, reason and CSRF protection. No separate trial search or extension page is exposed.
- The lifecycle operations page may edit the default trial duration for new trials and list payments. It does not expose global trial extension. App version/build and its flags are managed outside the dashboard.
- No locality write operation is exposed.

## Responsive and brand behavior

- Account detail and locality surfaces must scroll at compact widths and remain keyboard/screen-reader operable.
- Use the local TÖÖ wordmark in brand positions; use local Gold/Silver artwork only for those stable tier codes. No remote asset URLs.
