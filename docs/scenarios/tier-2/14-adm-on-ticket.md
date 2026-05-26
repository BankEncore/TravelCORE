# Tier 2: ADM on ticket

**ID:** `arc_adm`  
**Prerequisites:** [corporate/01](../corporate/01-gds-pnr-air-hotel-car-emd.md)

## Summary

Carrier/agency billing issues **ADM** $150 (agency owes ARC). Links to original ticket; appears on ARC settlement; may trigger commission clawback.

## Entities

- `TravelDocument`: type `adm`, amount $150
- Same air **Booking** as ticket
- `SettlementBatch` (weekly ARC) + `SettlementLine`

## Financial emission

| item_type | Owing → Owed | Amount |
|-----------|--------------|--------|
| `adjustment` or increased `arc_payable` | agency → arc | $150 |
| ○ Commission reversal | supplier/arc → agency | negative or reversal FI |

## Payments

Agency pays ARC (or nets in settlement) → application to ADM/adjustment FI.

## Invariants

- ADM is not a “memo” on the ticket row—it is a document with settlement impact.
- Do not mutate original ticket document amount in place.

## Related

- [15-acm-on-ticket.md](15-acm-on-ticket.md)
