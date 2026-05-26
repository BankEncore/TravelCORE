# Tier 3: Accounting / GL export from operational FIs

**ID:** `gl_export_month_end`  
**Prerequisites:** Tier 1–2 operational scenarios

## Summary

Month-end export: map **posted** FIs, payments, and income recognition to **journal lines** for QuickBooks/Xero/generic CSV—not a parallel ledger.

## Example mappings

| Operational | GL (example) |
|-------------|----------------|
| Client payment received | Dr Cash, Cr Unearned revenue / AR |
| Commission receivable earned | Dr AR Comm, Cr Revenue |
| Supplier payable remitted | Dr AP Supplier, Cr Cash |
| Processor fee | Dr Expense CC fees, Cr Cash |
| Markup income on ticket | Cr Revenue markup (when recognized) |

## Rules

| Rule | Detail |
|------|--------|
| Source of truth | Operational FIs + applications |
| Export snapshot | Point-in-time; idempotent export batch id |
| Recognition | `recognition_status` on FI drives timing |
| Pass-through | Client cash for ARC face ≠ revenue |

## Invariants

- Editing GL export does not mutate FIs.
- Double-entry balance per export batch.

## Related

- [32-advisor-ic-commission-split.md](32-advisor-ic-commission-split.md)
- [34-multi-currency-fx-payment.md](34-multi-currency-fx-payment.md)
