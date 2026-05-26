# Tier 2: Mixed MoR — client-card ticket + agency-collected EMD

**ID:** `air_mixed_mor_ticket_emd`  
**Prerequisites:** [tier-1/02](../tier-1/02-arc-client-card-commission-only.md), [corporate/01](../corporate/01-gds-pnr-air-hotel-car-emd.md)

## Summary

One PNR, one **air booking**, two documents:

- **Ticket** $1,200: corporate card via ARC → `arc_client_card` (commission only)
- **Seat EMD** $60: agency collects from client → `arc_agency_collect` on **EMD only**

## Entities

```
Booking: air (single commercial root)
  TravelDocument: ticket → profile arc_client_card
  TravelDocument: emd   → profile arc_agency_collect (document override)
  Segments, PnrRecord
```

## Emission

**Ticket issue:**

| FI | Amount |
|----|--------|
| Comm | $120 |
| info | $1,200 |

**EMD issue:**

| FI | Amount |
|----|--------|
| CR | $60 |
| AP | $60 |
| Comm | usually — |

## Payments

- Ticket: commission in only.
- EMD: client → agency; agency → ARC for $60.

## Design requirement

Support **per-document commercial override** (or pricing line type) on one booking—booking-level `commercial_profile_code` alone is insufficient.

## Related

- [corporate/01](../corporate/01-gds-pnr-air-hotel-car-emd.md)
- [16-tasf-arc-pay-same-pnr.md](16-tasf-arc-pay-same-pnr.md)
