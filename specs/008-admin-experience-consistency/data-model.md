# Data and UI State Model: Consistencia de experiencia administrativa

This feature adds no persisted domain entity. Existing records remain owned by the API.

## Existing domain projections

| Projection | Identity and relevant fields | Authority |
| --- | --- | --- |
| Account | User ID, CLIENT/PROVIDER type, names, email, account active state, locality, optional provider profile ID/category/availability | `GET /admin/accounts` and existing account detail operations |
| Provider review | Provider profile ID, owning user identity, submitted time, status, professional profile, missing fields, review history, optional signed avatar URL | Existing provider-review list/detail and decision API |
| Membership tier | Tier ID, name/code, description, price, archive state | Existing membership tier API |
| Lifecycle settings | Trial/cycle configuration currently returned by lifecycle settings API | Existing lifecycle settings API; exact editable fields require source audit |
| Payment page | Paginated payment attempts/transactions, status, currency, amount and references where returned | `GET /admin/payments` |

## Mutation and refresh UI state

The interface must represent these states independently:

1. `idle`: no operation is pending.
2. `saving`: one write is in flight; duplicate submission is disabled.
3. `saveFailed`: the API did not acknowledge the write; retain the previous known state and show the write error.
4. `refreshingAfterSave`: the API acknowledged the write; perform an authoritative read for the affected resource/list.
5. `savedAndRefreshed`: read succeeded; display the response from that read and confirm success.
6. `savedRefreshFailed`: write succeeded but the authoritative read failed; state that the save was confirmed, explain the visible data may be stale, and provide a retry-read action.

No UI state may treat an optimistic local value, cached list, or mutation payload alone as proof that the current displayed record matches persisted data.

## Relationships and privacy

- A provider review belongs to a provider profile owned by a user account. The account catalog and review queue must resolve to that same identity.
- Avatar URLs are temporary API projections, not stored account data. Do not persist signed URLs in browser storage or logs.
- Payment status and amount remain the server-provided financial facts; presentation does not infer or recalculate unsupported revenue aggregates.
