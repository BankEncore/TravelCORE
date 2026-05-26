# Tier 2: Conjunctive tickets — one PNR, multiple ticket documents

**ID:** `air_conjunctive_tickets`  
**Prerequisites:** [corporate/01](../corporate/01-gds-pnr-air-hotel-car-emd.md)

## Summary

Long itinerary issued as **two ticket numbers** (conjunctive) on one PNR. One **air booking**; multiple `TravelDocument` tickets; separate AP/CR per doc at issue.

## Example

| Document | Face |
|----------|------|
| Ticket 1 | $600 |
| Ticket 2 | $400 |
| **Total** | $1,000 |

## Emission (`on_document_issue` each)

Per ticket:

- `client_receivable` (if agency collects)
- `arc_payable` per face
- `commission_receivable` ○ per doc or combined policy

## Payments

- Client may pay once $1,000 + markup → applications split across both CRs.
- ARC remittance may be one corp card charge $1,000 → applications to both APs.
- Settlement batch: two document lines, one period.

## Invariants

- Do not merge into one document unless reissued that way in GDS.
- Markup: clarify on first doc, pro-rata, or trip-level CR—**policy**.

## Related

- [18-mixed-mor-ticket-emd.md](18-mixed-mor-ticket-emd.md)
