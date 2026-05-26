# Corporate: Single GDS PNR (air, hotel, car, ARC fee, seat EMD)

**ID:** `corporate_pnr_multi_booking`  
**Segment:** corporate  
**Prerequisite:** [01-booking-commercial-profiles-and-fi-emission.md](../../01-booking-commercial-profiles-and-fi-emission.md)

## Summary

One corporate traveler, one GDS PNR containing airline ticket, seat EMD, hotel, car, and ARC service fee. TravelCORE uses **one Trip, one PnrRecord, multiple Bookings** because money-flow rules differ by product.

## What the GDS provides

| Content | Typical PNR representation |
|---------|---------------------------|
| Air | Active segments + ticketed TST |
| Seat EMD | EMD-A/S linked to ticket/passenger/segment |
| Hotel | Passive or active segment + confirmation |
| Car | Car segment (often passive) + confirmation |
| ARC service fee | TASF / OB fee—sometimes ticketed or billed via ARC |

**One PNR ≠ one commercial arrangement.** Air is ARC-shaped; hotel/car are often supplier-direct or net remit; fee is agency income; EMD is a separate accountable document.

## Entity layout

```
Trip (corporate)
├── client_party: employer org
├── TripTraveler: employee
├── PnrRecord (1)
│     record_locator, GDS, raw snapshot ref
│
├── Booking: Air (arc_agency_collect or arc_client_card)
│     ├── Segment × n
│     ├── TravelDocument: Ticket
│     ├── TravelDocument: EMD (seats) → primary_document → ticket
│     └── Financial Items
│
├── Booking: Hotel (agency_collect_net OR supplier_collect_commission)
│     ├── TravelService, SupplierReservation
│     └── Financial Items
│
├── Booking: Car (supplier_collect_commission OR agency_collect_net)
│     ├── TravelService, SupplierReservation
│     └── Financial Items
│
├── Booking: ARC service fee (agency_fee_only OR TASF on air — see below)
├── ItineraryItems (derived)
├── Payments (trip-level; applications per booking/FI)
└── Balances (rollup views)
```

**Link rule:** `PnrRecord` → many `Booking`s (`booking.pnr_record_id` or `pnr_bookings`). PNR hotel/car segments are references, not unified finance.

## Why not one booking for the whole PNR?

| Single booking problem | |
|------------------------|---|
| One `commercial_profile_code` | Air needs `arc_*`; hotel may be `supplier_collect_commission` |
| One FI ruleset | Wrong payables (ARC vs supplier) |
| Cancellation | Cancel hotel must not void ticket FIs |
| Settlement | ARC weekly vs supplier commission statements |

## Air + EMD (same air booking)

| Entity | Notes |
|--------|--------|
| Booking | `arc_air`, `arc_agency_collect` (org pays agency) or `arc_client_card` |
| Segments | One per leg |
| Documents | Ticket; EMD with `primary_document_id` → ticket |

### Financial emission (`arc_agency_collect`)

**On ticket issue (`on_document_issue`):**

| item_type | Amount basis |
|-----------|--------------|
| `client_receivable` | Ticket face (+ taxes per pricing lines) |
| `arc_payable` | Agency owes ARC for ticket |
| `commission_receivable` | ○ per fare |

**On EMD issue (same booking, separate trigger):**

| item_type | Amount basis |
|-----------|--------------|
| `client_receivable` | EMD amount |
| `arc_payable` | EMD remit to ARC |
| `commission_receivable` | Usually none for seat-only EMD |

Do not lump PNR pricing in one event. Seat EMD may link via passenger/segment metadata, not coupons.

## ARC service fee — pick one model

| Model | When |
|-------|------|
| **A.** Separate booking `agency_fee_only` | Independent fee line / invoice |
| **B.** `TravelDocument` `tasf_arc_pay` on air booking | Fee tied to ticket / ARC period |

**MVP:** Pick one; do not double-create on air booking and fee booking.

## Hotel and car

| Entity | Hotel | Car |
|--------|-------|-----|
| Booking | `hotel` + channel profile | `car` + profile |
| TravelService | Stay | Rental |
| SupplierReservation | Conf # | Conf # |
| Segment | Optional MVP | Optional MVP |

| Product | Common profile | FIs |
|---------|----------------|-----|
| Hotel – agency net | `agency_collect_net` | CR, SP, Comm ○ |
| Hotel – pay at property | `supplier_collect_commission` | Comm + info cost |
| Car – direct bill | `supplier_collect_commission` / `commission_only` | Comm |

Do not attach hotel/car CR to `arc_payable` unless hotel is truly remitted through ARC.

## Parties

| Role | Party |
|------|--------|
| Trip client | Organization (employer) |
| Traveler | Person (employee) |
| Payer (typical) | Organization on payments |
| ARC | One arc counterparty for ticket + EMD (+ TASF if applicable) |
| Hotel / car | Supplier on respective bookings |

## Payments and trip rollup

1. Org pays agency (may be one or split payments).
2. Applications across bookings’ `client_receivable` FIs.
3. Agency remits ARC for ticket + EMD (+ TASF if on ARC).
4. Hotel: remit if net; else commission only.

**Trip financial summary:** client balance (agency), ARC due, supplier remit due, commission expected, trip total cost (informational, includes supplier-direct).

## Sequence (happy path)

```mermaid
sequenceDiagram
  participant GDS as GDS PNR
  participant T as Trip
  participant Air as Booking Air
  participant H as Booking Hotel
  participant ARC as ARC settlement

  GDS->>T: Import/sync PNR
  T->>Air: Segments + ticket + EMD
  T->>H: Service + confirmation
  Air->>Air: Issue ticket + EMD FIs
  H->>H: Confirm → hotel FIs
  Note over T: Client payment(s)
  T->>Air: Apply to air CRs
  Air->>ARC: Corp remit → arc_payable
```

## Example FI sketch (agency collects air+EMD+fee+hotel)

| Component | Amount |
|-----------|--------|
| Ticket | $800 |
| EMD seats | $60 |
| TASF | $25 |
| Hotel | CR $400, SP $350, Comm $50 |
| Car | Comm $30 (info $300) |

| Booking | Emitted (high level) |
|---------|---------------------|
| Air | CR/AP $800; CR/AP $60; CR $25 fee |
| Hotel | CR $400; SP $350; Comm $50 |
| Car | Comm $30 |

One org payment $915 → applications; ARC remittance $860; hotel/car commission later.

## Policy decisions

| # | Question | Recommendation |
|---|----------|----------------|
| 1 | Booking count | 4 (air, hotel, car, fee) or 3 (fee on air doc) |
| 2 | Passive PNR segments | Create bookings on confirm or import + review |
| 3 | EMD on air booking? | Yes, second document |
| 4 | Corp card via ARC for ticket | `arc_client_card` — no ticket CR |
| 5 | Hotel/car segments in MVP | Optional; TravelService enough |
| 6 | PNR re-sync | Update segments; financial history via new docs/events only |

## Related scenarios

- [arc-and-payments/01-markup-arc-corp-card-stripe.md](../arc-and-payments/01-markup-arc-corp-card-stripe.md)
- [tier-1/02-arc-client-card-commission-only.md](../tier-1/02-arc-client-card-commission-only.md)
- [leisure/01-cruise-cabin-per-traveler-pricing.md](../leisure/01-cruise-cabin-per-traveler-pricing.md) (contrast: 1 booking)

## Bottom line

**One PNR → one `PnrRecord` → multiple `Booking`s** by commercial profile. Ticket + EMD = two documents on air booking. Hotel/car = separate bookings with supplier reservations.
