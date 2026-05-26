# Tier 1: Whole-cabin cancel with split payers

**ID:** `cruise_cancel_split_payer`  
**Prerequisite:** [leisure/02-split-payer-two-households.md](../leisure/02-split-payer-two-households.md)

## Setup

Four pax, two households; deposits paid; finals open. Full cabin cancel: penalty $500, refund $1,220, commission clawback $200.

## Model

| Step | Action |
|------|--------|
| Event | `CancellationEvent` on **one** cruise booking |
| Penalties | Supplier penalty; agency cancel fee if any |
| Comm / SP | Reverse or adjust open FIs |
| Refunds | Compute paid-by-payer from applications |
| RP | RP to Household A and B separately |
| SV | Future cruise credit per policy + disposition |
| TRs | Reverse/close all four traveler receivables |

## Rule

Refund ∝ **who paid**, not 25% per traveler.
