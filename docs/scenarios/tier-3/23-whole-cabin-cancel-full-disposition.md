# Tier 3: Whole-cabin cancel — full disposition matrix (split payers)

**ID:** `cruise_cancel_full_disposition`  
**Prerequisites:** [tier-1/07](../tier-1/07-whole-cabin-cancel-split-payers.md), [leisure/02](../leisure/02-split-payer-two-households.md)

## Summary

Expand tier-1/07 with **full dollar trace**: four traveler TRs, deposits from Household A and B, line penalty, commission clawback, refund payables **by payer**, optional future cruise credit.

## Starting position (example)

| | Amount |
|---|--------|
| 4× TR total | $8,600 open after deposits |
| Deposits paid | A $1,000; B $720 |
| SP open | $7,200 |
| Comm open | $1,400 |

## Line assessment

| Component | Amount |
|-----------|--------|
| Supplier penalty | $500 |
| Agency cancel fee | $100 |
| Refund to clients | $1,220 |
| Commission clawback | $200 |
| Future credit (optional) | $2,000 → SV |

## Disposition steps

| Step | Model |
|------|--------|
| 1 | `CancellationEvent` on cruise booking |
| 2 | Reverse/close all TRs; reverse SP/Comm per line quote |
| 3 | `ValueDisposition` rows tie to **paid-by-payer** totals |
| 4 | `refund_payable`: RP → A $refund_A; RP → B $refund_B |
| 5 | Payments agency → A, agency → B; applications to RPs |
| 6 | SV $2,000: owner parties per policy; restrictions from line |

## Refund allocation example

| Payer | Paid to date | Refund due (example) |
|-------|--------------|----------------------|
| A | $1,000 | $680 |
| B | $720 | $540 |

Must reconcile to line total $1,220 + penalties/fees/credit per contract.

## Invariants

- No even 4-way refund split unless policy explicitly equal.
- Preserve all deposit **PaymentApplication** rows.

## Related

- [leisure/03](../leisure/03-traveler-removal-manifest-change.md) (partial vs full cabin)
