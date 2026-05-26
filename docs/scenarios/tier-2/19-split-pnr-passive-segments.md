# Tier 2: Split PNR, passive segments, ARNK

**ID:** `pnr_passive_segments`  
**Prerequisites:** [corporate/01](../corporate/01-gds-pnr-air-hotel-car-emd.md)

## Summary

Stress **PNR ↔ booking** cardinality and non-ticketed segments. Money does not follow PNR structure until advisor confirms.

## Cases

| Case | Model |
|------|--------|
| **Child PNR** split from parent | Two `PnrRecord`s; bookings may link to same trip; air booking may reference primary PNR |
| **Passive air segment** (info only) | `Segment` status `passive`; no ticket doc; no FIs |
| **ARNK / surface** | Segment type `arnk`; itinerary only |
| **Hotel passive in PNR** | See [17-passive-hotel-pay-at-property.md](17-passive-hotel-pay-at-property.md) |

## Rules

1. `PnrRecord` can link to **0..n** bookings.
2. PNR re-sync updates segments/reservations; **no FI changes** without explicit event.
3. Ticketed segments → air booking + document issue triggers emission.

## Anti-patterns

- One booking per PNR segment automatically.
- FI generation on passive segment import.

## Related

- [17-passive-hotel-pay-at-property.md](17-passive-hotel-pay-at-property.md)
- [20-conjunctive-tickets-one-pnr.md](20-conjunctive-tickets-one-pnr.md)
