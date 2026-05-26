# Tier 3: ARC/BSP weekly settlement file import

**ID:** `import_arc_bsp_weekly`  
**Prerequisites:** [tier-2/14](../tier-2/14-adm-on-ticket.md), [arc-and-payments/01](../arc-and-payments/01-markup-arc-corp-card-stripe.md), [corporate/01](../corporate/01-gds-pnr-air-hotel-car-emd.md)

## Summary

Import weekly BSP/ARC settlement file; create `SettlementBatch`; `SettlementLine` per ticket/EMD/ADM; **match** to existing `TravelDocument` and `arc_payable` / payments; mark settled.

## Import flow

| Step | Action |
|------|--------|
| 1 | Upload file → `SettlementBatch` period, status `imported` |
| 2 | Parse lines → provisional `SettlementLine` (doc #, amount, line type) |
| 3 | Auto-match to `TravelDocument` + open FI |
| 4 | Matched → line status `matched`; FI `settlement_status` updated |
| 5 | Net amount → reconcile to agency **corp card** payment or ARC draft |
| 6 | Unmatched → [30-settlement-exception-unmatched.md](30-settlement-exception-unmatched.md) |

## Example week

| Line type | Docs | Net |
|-----------|------|-----|
| Tickets + EMDs | 12 | AP $9,400 |
| ADM | 1 | $150 |
| ACM | 1 | −$75 |
| **Net owed ARC** | | $9,475 |

## Invariants

- Import does not create duplicate ticket FIs.
- Adjustments (ADM/ACM) match by document number.

## Related

- [tier-1/08](../tier-1/08-supplier-commission-statement.md) (supplier, manual)
