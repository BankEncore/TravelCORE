# Tier 2: Passive hotel in PNR, pay-at-property

**ID:** `pnr_passive_hotel_pay_at_property`  
**Prerequisites:** [corporate/01](../corporate/01-gds-pnr-air-hotel-car-emd.md), [tier-1/03](../tier-1/03-hotel-pay-at-property.md)

## Summary

GDS PNR contains **passive hotel** segment with confirmation in remarks. Client pays hotel at checkout. Import must **not** create `client_receivable` for room charges.

## Entities

- `PnrRecord` (one)
- `Booking`: hotel, `supplier_collect_commission`
- `SupplierReservation` from segment/remarks
- **No** CR for room

## Import rules

| Stage | Behavior |
|-------|----------|
| PNR sync | Create/update segment + reservation shell; status `draft` or `awaiting_confirmation` |
| Advisor confirms pay-at-property | Set profile `supplier_collect_commission`; emit **Comm only** + info cost |
| Wrong path | Auto `agency_collect_net` + CR from PNR TST → **reject** |

## On confirm

| FI | Amount |
|----|--------|
| Comm | $60 (example) |
| info | Room $400 |

## Trip view

Trip total cost includes $400 informational; **client balance (agency)** excludes it.

## Related

- [18-mixed-mor-ticket-emd.md](18-mixed-mor-ticket-emd.md)
- [19-split-pnr-passive-segments.md](19-split-pnr-passive-segments.md)
