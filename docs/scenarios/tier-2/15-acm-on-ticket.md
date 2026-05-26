# Tier 2: ACM on ticket

**ID:** `arc_acm`  
**Prerequisites:** [14-adm-on-ticket.md](14-adm-on-ticket.md)

## Summary

**ACM** $150—ARC/carrier credits agency (inverse of ADM). Often offsets ADM or prior over-remittance.

## Entities

- `TravelDocument`: type `acm`
- `SettlementBatch` + line

## Financial emission

| item_type | Owing → Owed | Amount |
|-----------|--------------|--------|
| `adjustment` or `arc_receivable` | arc → agency | $150 |

## Payments

ARC remittance or card credit to agency → apply to receivable/adjustment.

## Related

- [14-adm-on-ticket.md](14-adm-on-ticket.md)
