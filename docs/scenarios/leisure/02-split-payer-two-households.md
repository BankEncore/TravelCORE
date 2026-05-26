# Leisure: Same cabin, two households paying separately

**ID:** `cruise_split_payer`  
**Segment:** leisure  
**Builds on:** [01-cruise-cabin-per-traveler-pricing.md](01-cruise-cabin-per-traveler-pricing.md)

## Summary

Four travelers, one cabin, one booking—travelers 1–2 in **Household A**, 3–4 in **Household B**. Stress is **payer on Payment** and **party-scoped unapplied credit**, not extra bookings.

## What stays the same

| Layer | Count |
|-------|-------|
| Trip | 1 |
| Booking | 1 |
| SupplierReservation | 1 |
| supplier_payable / commission_receivable | 1 each |
| traveler_receivable | 4 |

## Trip / client modeling

### Pattern A (MVP)

- `Trip.client_party_id` = Household A (lead) or neutral trip name.
- Household B = `Payment.payer_party_id` only; link travelers via `bill_to_party_id` or person household FK.

### Pattern B (later)

- `TripClient` × 2 with travelers tagged to bill-to client.

## Financial items (example)

| Traveler | Household | TR |
|----------|-----------|-----|
| A1, A2 | A | $2,500 each |
| B1, B2 | B | $1,800 each |
| **Total** | | **$8,600** |

Booking-level: SP $7,200; Comm $1,400. Tag TRs with `traveler_party_id` and optional `bill_to_party_id`.

## Payments and applications

> Payer on `Payment`; obligation on `FinancialItem`; `PaymentApplication` links them (include `traveler_party_id`).

**Deposit 20% ($1,720):**

| Payment | Payer | Amount | Applications |
|---------|-------|--------|--------------|
| P1 | A | $1,000 | $500 → A1 TR, $500 → A2 TR |
| P2 | B | $720 | $360 → B1, $360 → B2 |

**Final:** P3 (A) clears A travelers; P4 (B) clears B travelers. One agency remit $7,200 to line on single SP.

## Balance views

| View | Definition |
|------|------------|
| Trip total – agency | Sum all open TRs |
| Household A / B | Open TRs for that bill-to group |
| Unapplied credit | **Party-scoped** (owner = payer), not trip-global |

**Anti-pattern:** Trip header “client balance $8,600” attributed only to Household A.

## Refunds and cancel

Refunds follow **application history** (who paid which TR), not 25% per traveler.

```mermaid
flowchart LR
  PA[Household A payments] --> TR1[A1 TR]
  PA --> TR2[A2 TR]
  PB[Household B payments] --> TR3[B1 TR]
  PB --> TR4[B2 TR]
  SP[supplier_payable] --> Line[Cruise line]
```

## Schema hints

| Field | Use |
|-------|-----|
| `Payment.payer_party_id` | Who sent money |
| `FinancialItem.traveler_party_id` | Who charge is for |
| `FinancialItem.bill_to_party_id` | Who owes (A or B) |
| `StoredValue.owner_party_id` | Unapplied per payer |

## Related

- [03-traveler-removal-manifest-change.md](03-traveler-removal-manifest-change.md)
- [tier-1/07-whole-cabin-cancel-split-payers.md](../tier-1/07-whole-cabin-cancel-split-payers.md)

## Bottom line

**One cabin → one booking → one SP.** Split **collections and refunds**, not commercial contracts.
