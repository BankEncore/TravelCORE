# Leisure: Family cruise — one cabin, per-traveler pricing

**ID:** `cruise_family_per_traveler`  
**Segment:** leisure  
**Profile:** `agency_collect_net`

## Summary

Family of four, **one cruise confirmation / one cabin**, pricing broken out per traveler. **One booking**; supplier payable and commission at booking level; client obligations via `traveler_receivable` (recommended) or allocation + tagged applications.

## Real-world shape

| Fact | Implication |
|------|-------------|
| One confirmation, one cabin | One `SupplierReservation`, one `Booking` |
| Per-person quote | Traveler allocation—not four supplier bookings |
| Agency collects (typical) | `agency_collect_net` |
| Cruise-only | No `PnrRecord` unless air added later |

**Contrast corporate PNR:** many bookings per PNR. Here: **one confirmation → one booking, many travelers.**

## Entity layout

```
Trip
├── client_party → lead adult or household (policy)
├── TripTraveler × 4
├── Booking (1) — cruise, agency_collect_net
│     ├── TravelService (sailing)
│     ├── SupplierReservation (conf #, cabin)
│     ├── pricing_lines[] per traveler
│     └── Financial Items
├── ItineraryItems
├── Payments
└── Balances
```

Do **not** create four cruise bookings.

## Financial emission

| Trigger | FI | Owing → Owed | Amount |
|---------|-----|--------------|--------|
| `on_confirm` / `on_schedule` | `supplier_payable` | agency → supplier | `supplier_net` (cabin) |
| `on_confirm` | `commission_receivable` | supplier → agency | `commission` ○ |
| Per traveler | `traveler_receivable` | client → agency | per pricing line |

### Pattern A — Traveler receivables (recommended)

| Traveler | `traveler_receivable` |
|----------|----------------------|
| Adult 1 | $2,500 |
| Adult 2 | $2,500 |
| Child 1 | $1,800 |
| Child 2 | $1,800 |
| **Total** | **$8,600** |

One `supplier_payable` $7,200; one `commission_receivable` $1,400.

### Pattern B — Single CR + allocation table (simpler MVP)

One `client_receivable` $8,600 + `booking_traveler_allocation` rows; applications carry `traveler_party_id`.

## Deposit schedule

Same booking: multiple traveler CRs with due dates, or one deposit CR with split applications. One `supplier_payable` for total net unless line invoices remit twice.

## Not duplicated per traveler

| Entity | Count |
|--------|-------|
| Booking | 1 |
| SupplierReservation | 1 |
| TravelService | 1 |
| supplier_payable | 1 |
| commission_receivable | 1 |

## Payments

1. Payment(s) from lead client (typical).
2. Applications to each `traveler_receivable` (deposit then final).
3. Agency → cruise line clears `supplier_payable`.

## Balance views

| View | Content |
|------|---------|
| Trip client balance | Sum open traveler CRs |
| Per traveler | Open TR − applied |
| Supplier remit | Open SP |
| Trip total | Same as agency balance if all agency-collected |

## Sequence

```mermaid
sequenceDiagram
  participant Trip
  participant B as Booking Cruise
  participant CR as Traveler receivables
  participant SP as Supplier payable

  Trip->>B: Cabin + 4 pricing lines
  B->>CR: 4 traveler_receivables
  B->>SP: supplier_payable + commission
  Note over Trip: Deposits + final payments
  Trip->>CR: Apply payments
  Trip->>SP: Agency remits line
```

## Policy decisions

| # | Question | Suggestion |
|---|----------|------------|
| 1 | Trip client | Lead person MVP |
| 2 | Traveler FIs vs allocation | Traveler receivables for per-person UX |
| 3 | Deposits | Per schedule; split applications by traveler |
| 4 | Partial traveler cancel | Manifest change event—not four bookings |

## Related

- [02-split-payer-two-households.md](02-split-payer-two-households.md)
- [03-traveler-removal-manifest-change.md](03-traveler-removal-manifest-change.md)
- [corporate/01-gds-pnr-air-hotel-car-emd.md](../corporate/01-gds-pnr-air-hotel-car-emd.md)

## Bottom line

**One trip, four travelers, one cruise booking.** Per-traveler pricing = `traveler_receivable`; remit and commission = booking level.
