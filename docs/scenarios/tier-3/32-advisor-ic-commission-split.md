# Tier 3: Host agency — advisor / IC commission split

**ID:** `advisor_ic_split`  
**Prerequisites:** [tier-1/04](../tier-1/04-hotel-gross-client-net-remit.md), [corporate/01](../corporate/01-gds-pnr-air-hotel-car-emd.md)

## Summary

Agency earns **$800 commission** on booking; contract: advisor (IC) **70%**, host **30%**. Split applies to **agency income**, not client pass-through.

## Entities

- Booking: `advisor_id` (user/party)
- Commission FI: Comm $800 closed when paid
- Internal settlement records (conceptual):

```
AgencyIncomeSplit
  financial_item_id (commission or fee income)
  advisor_party_id, host_agency_party_id
  advisor_amount $560, host_amount $240
```

## Timing forks

| Policy | When to split |
|--------|----------------|
| On recognition | When Comm FI created |
| On receipt | When supplier pays |
| On payroll export | Phase 14 GL |

## Invariants

- Client CR/SP unchanged by split.
- Split sum = commission amount.

## Related

- [33-accounting-gl-export.md](33-accounting-gl-export.md)
