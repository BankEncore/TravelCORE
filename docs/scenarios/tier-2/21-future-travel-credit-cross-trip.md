# Tier 2: Future travel credit applied on a new trip

**ID:** `stored_value_cross_trip`  
**Prerequisites:** [tier-1/06](../tier-1/06-plan-to-go-disposition.md), [tier-1/07](../tier-1/07-whole-cabin-cancel-split-payers.md) (optional)

## Summary

Airline or cruise line issues **future travel credit** from cancel on **Trip A**. Client books **Trip B** (new trip); credit applied to new booking CR.

## Entities

- Trip A: `CancellationEvent` → `StoredValue` $1,500, restrictions (carrier, expiry)
- Trip B: new booking(s); `StoredValueApplication` → `client_receivable` on Trip B

## Rules

| Rule | Detail |
|------|--------|
| SV owner | `owner_party_id` = client (or payer from Trip A) |
| Cross-trip link | `StoredValue.source` → Trip A booking/event; application on Trip B |
| No double pay | SVApplication reduces CR; not a Payment |
| Partial use | Remaining SV balance until expiry |

## Invariants

- Do not create Trip B CR and also treat SV as duplicate income.
- Refund-to-cash and SV-from-same cancel are mutually exclusive per disposition.

## Related

- [22-add-air-to-cruise-trip.md](22-add-air-to-cruise-trip.md)
- [12-residual-emd-after-exchange.md](12-residual-emd-after-exchange.md)
