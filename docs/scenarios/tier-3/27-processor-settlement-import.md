# Tier 3: Payment processor settlement import (Stripe payout)

**ID:** `import_stripe_payout`  
**Prerequisites:** [arc-and-payments/01](../arc-and-payments/01-markup-arc-corp-card-stripe.md)

## Summary

Stripe **payout** $12,400 hits bank; batch includes gross charges, refunds, **fees**, chargebacks. Reconcile to individual `Payment` records and processor fee FIs.

## Entities

- `SettlementBatch`: type `processor_deposit`, external_ref payout id
- `SettlementLine`: per charge id / refund id / fee summary

## Example batch

| Line | Amount |
|------|--------|
| Gross charges (15) | +$18,200 |
| Refunds (2) | −$1,700 |
| Fees | −$3,350 |
| Chargebacks (1) | −$850 |
| **Net deposit** | **$12,300** |

## Matching

| Match to | |
|----------|---|
| `Payment.processor_reference` | Each charge |
| Fee FI or batch fee line | Total processor expense |
| [31-chargeback-in-processor-batch.md](31-chargeback-in-processor-batch.md) | Disputed charge |

## Invariants

- Bank deposit = sum matched lines; not replacing client Payments.
- Gross payment amounts on `Payment` stay gross.

## Related

- [tier-1/01](../tier-1/01-stripe-chargeback-after-arc-corp-card.md)
