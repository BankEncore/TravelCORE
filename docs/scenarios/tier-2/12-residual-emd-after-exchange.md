# Tier 2: Residual EMD / MCO after exchange

**ID:** `air_residual_emd`  
**Prerequisites:** [11-refund-exchange.md](11-refund-exchange.md)

## Summary

Exchange or cancel leaves **$75** on an EMD not refunded to card. Track as **residual document** or **StoredValue** with restriction (carrier, traveler, air-only).

## Entities

- `TravelDocument`: residual EMD (or MCO)
- `primary_document_id` / `original_document_id` → prior ticket
- `StoredValue` type `residual_emd` OR FI `stored_value` + SV record (pick one canonical—prefer **StoredValue**)

## Flow

| Step | Action |
|------|--------|
| 1 | `ExchangeEvent` or `CancellationEvent` records `residual_amount` $75 |
| 2 | Create residual doc + SV $75, restrictions |
| 3 | New ticket later: `StoredValueApplication` $75 → new `client_receivable` or reduce CR |
| 4 | No duplicate client **Payment** for the $75 |

## Invariants

- Residual ≠ open `client_receivable` for the same dollars.
- Applying SV to new doc does not reopen old ticket AP.

## Related

- [11-refund-exchange.md](11-refund-exchange.md)
- [21-future-travel-credit-cross-trip.md](21-future-travel-credit-cross-trip.md)
