# Tier 3: Supplier commission statement — automated import & match

**ID:** `import_commission_statement`  
**Prerequisites:** [tier-1/08](../tier-1/08-supplier-commission-statement.md)

## Summary

Extend manual tier-1/08: import CSV/portal file → `SettlementBatch` → auto-match lines to open `commission_receivable` on bookings → apply incoming **Payment** when check/ACH received.

## Flow

| Step | Action |
|------|--------|
| 1 | Import statement Jan-2026, supplier X |
| 2 | Lines: booking ref, comm amount, adjustments |
| 3 | Match 9/10 to Comm FIs; 1 orphan → exception |
| 4 | Record payment $1,150 when received |
| 5 | Auto-apply to matched FIs; short pay leaves $50 open |

## Matching keys (priority)

1. Supplier confirmation #  
2. Booking id / internal ref  
3. Traveler + date fuzzy (exception queue)

## Invariants

- Import never creates Comm FI if one already open for same period (idempotent).
- Short pay ≠ auto write-off without adjustment event.

## Related

- [30-settlement-exception-unmatched.md](30-settlement-exception-unmatched.md)
