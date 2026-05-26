# Tier 3: Tax and fee pricing lines — reporting vs remittance

**ID:** `pricing_tax_lines`  
**Prerequisites:** [corporate/01](../corporate/01-gds-pnr-air-hotel-car-emd.md), [tier-2/20](../tier-2/20-conjunctive-tickets-one-pnr.md)

## Summary

Ticket **pricing_lines**: base fare, US tax, UK tax, YQ surcharge, agency markup. Clarify which lines flow to **arc_payable**, which are **informational** on itinerary, which are **agency income**.

## Example breakdown ($850 client total)

| Line type | Amount | FI impact |
|-----------|--------|-----------|
| Base fare | $700 | Part of doc face → AP |
| US tax | $50 | Part of doc face → AP |
| Agency markup | $50 | Part of CR; not AP |
| Service fee | $50 | CR fee booking or separate |

## Reporting

- **Trip total cost** for client: sum all client-facing lines.
- **ARC remit**: sum lines flagged `remit_to_arc`.
- **Tax reporting** (Phase 14): export by line type without changing AP total if face is consolidated on ticket doc.

## Invariants

- Line types are not separate bookings unless different commercial profiles.
- AP on ticket doc = accountable **document face** from GDS, may differ from pricing line sum if not modeled per line in MVP.

## MVP

Store lines on booking; single AP from document face; lines for **display and future GL**.

## Related

- [01-booking-commercial-profiles](../../01-booking-commercial-profiles-and-fi-emission.md)
