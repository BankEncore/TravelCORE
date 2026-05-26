# Leisure: Traveler removed from cabin before final payment

**ID:** `cruise_manifest_removal`  
**Segment:** leisure  
**Builds on:** [01-cruise-cabin-per-traveler-pricing.md](01-cruise-cabin-per-traveler-pricing.md), optionally [02-split-payer-two-households.md](02-split-payer-two-households.md)

## Summary

One traveler (e.g. Child B2) removed; line reprices for three pax. **One booking**, `manifest_change` lifecycle event, reverse/reprice FIs, refund to **paying household**.

## Starting state

```
Booking: cruise (agency_collect_net)
  TR: A1 $2,500, A2 $2,500, B1 $1,800, B2 $1,800
  supplier_payable: $7,200 open
  commission_receivable: $1,400 open

Deposits paid (example): A $1,000; B $720 applied to TRs
TripTraveler B2 → status removed (history retained)
```

## Line outcome branches

| Branch | Behavior |
|--------|----------|
| **R1 Reprice** | New 3-pax totals; new SP |
| **R2 Penalty only** | Penalty; may forfeit deposit |
| **R3 Credit** | Refund payable and/or stored value |

All via **events + FIs**, not a new booking.

## Core rule

Keep one `Booking`. Do not delete TRs or payment applications. Offset, reissue, dispose.

```
LifecycleEvent: manifest_change
  booking_id, removed_traveler_party_id, effective_date
  → ValueDispositions, Adjustment/Reversal FIs
```

## Steps

1. **Freeze** payments/applications; compute paid-to-date per traveler and per payer.
2. **Offset B2 TR** — reversal FI; do not zero original row in place.
3. **Reprice (R1)** — new TRs for A1, A2, B1; reverse/adjust SP and Comm.
4. **Penalty/forfeit** — value disposition on B2’s $360 paid; `refund_payable` to **Household B** (payer) e.g. $40.
5. **Deposit credit policy** — roll to remaining pax (**P-credit-remaining**) or refund payer (**P-refund-payer**).

## Example (R1 + penalty)

| | Before | After |
|---|--------|-------|
| Client total | $8,600 | $7,400 |
| Net | $7,200 | $6,100 |
| B2 | TR open $1,800, paid $360 | Removed; $40 refund to B |

## Split payers

Refund B2’s share to **Household B** per `Payment.payer_party_id` on applications to B2’s TR.

## Anti-patterns

| Don't | Why |
|-------|-----|
| New “3 pax” booking | Loses CONF123, deposits, audit |
| Delete B2 TR/applications | Breaks refund trace |
| Refund 25% to each traveler | Wrong if only B paid for B2 |

```mermaid
flowchart TB
  before[Open TRs + SP 7200] --> E[manifest_change]
  E --> REV[Reverse B2 TR]
  E --> VD[Disposition B2 paid]
  E --> TRnew[New TRs 3 pax]
  E --> SP2[SP 6100]
  VD --> RP[refund_payable to B]
```

## Policy decisions

| # | Decision |
|---|----------|
| 1 | Event name: `manifest_change` vs `traveler_removal` |
| 2 | New TR rows vs single CR + realloc |
| 3 | Deposit credit: remaining pax vs refund payer |
| 4 | Itinerary: strikethrough vs hide removed traveler |

## Related

- [tier-1/07-whole-cabin-cancel-split-payers.md](../tier-1/07-whole-cabin-cancel-split-payers.md)

## Bottom line

**One trip, one booking, one confirmation.** Removal = lifecycle event + financial offsets; refunds to **payer**, not traveler count.
