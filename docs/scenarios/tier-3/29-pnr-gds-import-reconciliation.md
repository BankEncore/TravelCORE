# Tier 3: PNR/GDS import — ongoing sync reconciliation

**ID:** `import_pnr_reconcile`  
**Prerequisites:** [corporate/01](../corporate/01-gds-pnr-air-hotel-car-emd.md), [tier-2/17](../tier-2/17-passive-hotel-pay-at-property.md), [tier-2/19](../tier-2/19-split-pnr-passive-segments.md)

## Summary

PNR changes after initial book: segment added, ticket issued, hotel confirmed, schedule change. Import updates **structure**; financial changes only on defined triggers.

## Reconciliation states

| PNR state vs system | Action |
|-------------------|--------|
| Segment in PNR, no booking | Suggest booking draft or attach to existing |
| Ticket issued in GDS, no doc in CORE | Alert: issue document + emit FIs |
| Doc in CORE, cancelled in GDS | Alert: cancellation workflow |
| Passive hotel became active | Advisor confirm profile before FI |
| Schedule change only | Update segments/itinerary; no FI |

## Invariants

- PNR sync **idempotent** on segment keys.
- No auto FI on passive → active without confirmation.

## Related

- [tier-2/17](../tier-2/17-passive-hotel-pay-at-property.md)
