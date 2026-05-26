# Tier 2: TASF / ARC Pay fee on same PNR as ticket

**ID:** `arc_tasf_on_air_booking`  
**Prerequisites:** [corporate/01](../corporate/01-gds-pnr-air-hotel-car-emd.md)

## Summary

Corporate PNR includes ticket + **TASF/ARC Pay** service fee. Lock **one** model: accountable **document on air booking** vs separate **fee booking**.

## Option A — Document on air booking (recommended corporate)

| Trigger | Emission |
|---------|----------|
| `on_document_issue` `tasf_arc_pay` $25 | CR $25 + AP $25 (if agency collects and remits via ARC) |

Same booking as ticket; linked to `PnrRecord`.

## Option B — Separate booking

| Booking | `agency_fee_only` |
| CR | $25 |

## Anti-pattern

Emit fee on **both** air doc and fee booking.

## Policy

| # | Choice |
|---|--------|
| 1 | A vs B for MVP |
| 2 | TASF on same ARC settlement period as ticket |

## Related

- [corporate/01](../corporate/01-gds-pnr-air-hotel-car-emd.md) § ARC service fee
