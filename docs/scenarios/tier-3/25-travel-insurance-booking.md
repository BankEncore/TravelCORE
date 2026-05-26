# Tier 3: Travel insurance — separate booking on trip

**ID:** `booking_travel_insurance`  
**Prerequisites:** [leisure/01](../leisure/01-cruise-cabin-per-traveler-pricing.md), [corporate/01](../corporate/01-gds-pnr-air-hotel-car-emd.md)

## Summary

Trip has cruise + air; advisor adds **travel insurance** as its own **booking** (supplier = insurer), often `agency_collect_net` or fee-like with different remit rules.

## Entities

```
Trip
├── Booking: cruise
├── Booking: air
└── Booking: insurance
      supplier_party: insurer
      TravelService: policy
      SupplierReservation: policy #
      commercial_profile: agency_collect_net OR agency_fee_only (policy)
```

## Emission (example agency collects $400 premium)

| FI | Amount |
|----|--------|
| CR | $400 |
| SP | $320 (net to insurer) |
| Comm | $80 ○ |

## Cancel interaction

Trip cancel may trigger **insurance claim** booking event—separate from cruise `CancellationEvent`; may produce RP from insurer later, not cruise line.

## Invariants

- Insurance premium not folded into cruise SP.
- Per-traveler policies → traveler TRs or one CR with allocation.

## Related

- [22-add-air-to-cruise-trip](../tier-2/22-add-air-to-cruise-trip.md)
