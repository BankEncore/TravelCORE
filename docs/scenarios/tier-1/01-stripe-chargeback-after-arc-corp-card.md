# Tier 1: Stripe chargeback after ARC paid on agency card

**ID:** `arc_stripe_chargeback`  
**Prerequisite:** [arc-and-payments/01-markup-arc-corp-card-stripe.md](../arc-and-payments/01-markup-arc-corp-card-stripe.md)

## Setup

Ticket $800 + markup $50; CR $850; AP $800 paid on agency corp card; client paid $850 via Stripe; processor fee separate.

## Event

Client disputes; Stripe chargeback $850 (pending or lost).

## Model

| Step | Action |
|------|--------|
| Open dispute | `Payment` → `chargeback_open`; optional `LifecycleEvent` |
| Audit | Do **not** delete original payment or application |
| Client obligation | Re-open CR $850 **or** `chargeback_receivable` (policy) |
| ARC | AP closed; no auto reversal unless ticket refunded in GDS |
| Corp card | Agency at risk until chargeback won |
| Won | Reverse chargeback receivable; Stripe may credit agency |
| Lost | Agency absorbs loss; commission clawback via reversal/adjustment |
| Airline refund | Separate RP or ARC card credit; link `CancellationEvent` |

## Views

Alert: chargeback open — client due / ARC exposure; show corp card outlay vs recovered.

## Invariant

Chargeback ≠ void ticket. Three rails: Stripe, ARC/card, commission.
