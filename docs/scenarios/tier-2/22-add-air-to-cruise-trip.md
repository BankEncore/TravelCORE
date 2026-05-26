# Tier 2: Add air (PNR) to existing cruise trip

**ID:** `trip_cruise_plus_air`  
**Prerequisites:** [leisure/01](../leisure/01-cruise-cabin-per-traveler-pricing.md), [corporate/01](../corporate/01-gds-pnr-air-hotel-car-emd.md)

## Summary

Trip starts as **cruise-only** (one booking, no PNR). Later advisor adds **corporate/leisure air** with new PNR—trip grows without merging commercial rules.

## Before

```
Trip
└── Booking: cruise (agency_collect_net, 4 traveler TRs)
```

## After

```
Trip
├── Booking: cruise (unchanged)
├── PnrRecord (new)
└── Booking: air (arc_agency_collect or arc_client_card)
      Segments, ticket, optional EMD
```

## Payments

- Trip-level payment pool: new air CR applications separate from cruise TRs.
- If cruise cancel produced **StoredValue**, optional [21](21-future-travel-credit-cross-trip.md) apply to air CR on **same trip** (simpler than cross-trip).

## Itinerary

Regenerate from cruise service + air segments.

## Invariants

- Do not fold air into cruise booking.
- Cruise SP/commission unchanged when air added.

## Related

- [leisure/03-traveler-removal-manifest-change.md](../leisure/03-traveler-removal-manifest-change.md) (cruise-only changes)
