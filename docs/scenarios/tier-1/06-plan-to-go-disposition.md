# Tier 1: Plan-to-go fee — book cruise or forfeit

**ID:** `plan_to_go_disposition`  
**Profile:** `plan_to_go`

## Setup

$500 plan-to-go; client pays; later books cruise or walks away.

### Phase A — fee

| | |
|---|---|
| Booking | `plan_to_go` |
| FI | CR $500 → payment → closed |

### Phase B1 — books cruise

| | |
|---|---|
| Disposition | SV $500 applicable |
| New cruise booking | CR $8,600; **SVApplication** $500 → CR |
| Income | Do **not** also recognize $500 as income |

### Phase B2 — forfeit

| | |
|---|---|
| Disposition | $300 income, $200 refund |
| FI | RP $200 → refund payment |

## Invariant

Same $500 cannot be open CR + SV + recognized income simultaneously.

## Related

[leisure/01-cruise-cabin-per-traveler-pricing.md](../leisure/01-cruise-cabin-per-traveler-pricing.md)
