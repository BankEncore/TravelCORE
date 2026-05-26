# Tier 3: Chargeback appearing in processor settlement batch

**ID:** `processor_batch_chargeback`  
**Prerequisites:** [tier-1/01](../tier-1/01-stripe-chargeback-after-arc-corp-card.md), [27-processor-settlement-import.md](27-processor-settlement-import.md)

## Summary

Same period payout batch includes **chargeback deduction** for prior charge. Links to original `Payment` (chargeback status) and net deposit math.

## Example

| Component | Amount |
|-----------|--------|
| New charges | +$5,000 |
| Fees | −$145 |
| Chargeback (prior PI) | −$850 |
| **Net payout** | $4,005 |

## Model

| Step | Action |
|------|--------|
| 1 | Settlement line type `chargeback` → link `payment_id` |
| 2 | Payment already `chargeback_lost` or open dispute |
| 3 | Do not create duplicate client Payment |
| 4 | P&L: chargeback loss + fee expense separate |

## Invariants

- Batch net = bank deposit.
- Chargeback line ≠ new negative Payment from client.

## Related

- [tier-2/11](../tier-2/11-refund-exchange.md) (airline refund separate rail)
