# Tier 3: Group tour — minimum pax, attrition, block cancellation

**ID:** `group_tour_attrition`  
**Prerequisites:** [leisure/01](../leisure/01-cruise-cabin-per-traveler-pricing.md)

## Summary

**One group booking** (or one tour booking + traveler manifest): contracted **minimum 20 paying**; actual 17; attrition fee $3,000. Stress **group-level SP/CR** with traveler allocation for billing, not 20 bookings.

## Entities

```
Trip: "Smith Wedding Group"
└── Booking: tour (agency_collect_net or custom group profile)
      group_contract: min_pax 20, actual 17, attrition_fee $3000
      TripTraveler × 17 (or 20 with 3 no-shows — policy)
      pricing_lines: per traveler OR group lump + attrition line
```

## Financial emission

| Event | FIs |
|-------|-----|
| On confirm | CR/TR per traveler; SP net for 17 pax |
| Attrition assessed | `client_receivable` or `supplier_payable` increase $3,000 (who bears — **policy**) |
| Attrition commission impact | Comm adjustment |

## Attrition policy forks

| Policy | Model |
|--------|--------|
| Client owes attrition | CR $3,000 to group client org |
| Agency owes supplier | SP increase; client CR only for travel portion |

## Invariants

- Attrition is **lifecycle event** + FIs, not manual trip note.
- Do not create 20 tour bookings for 20 people.

## Related

- [leisure/03](../leisure/03-traveler-removal-manifest-change.md) (per-traveler vs group)
