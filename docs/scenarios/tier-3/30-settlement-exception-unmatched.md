# Tier 3: Settlement exception — unmatched line

**ID:** `settlement_exception_unmatched`  
**Prerequisites:** [26-arc-bsp-settlement-import.md](26-arc-bsp-settlement-import.md), [28-commission-statement-import.md](28-commission-statement-import.md)

## Summary

Imported line **$175** does not match any open FI/document. Lands in **exception queue** until advisor links or creates adjustment.

## Resolution paths

| Resolution | Action |
|------------|--------|
| **Link** to existing ADM/doc | Match settlement line → document |
| **Create** missing doc/FI | Rare; with audit event |
| **Write off** | `adjustment` + approval |
| **Carry forward** | Leave open for next period |

## Entity (conceptual)

```
SettlementException
  settlement_line_id
  reason: unmatched | amount_mismatch | duplicate
  status: open | resolved
  resolved_by, resolution_type
```

## Invariants

- Batch cannot post as **fully reconciled** while exceptions open (policy).
- Resolution audit trail required.

## Related

- All import scenarios 26–28
