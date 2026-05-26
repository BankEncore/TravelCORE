# Tier 1: ARC client card — commission only

**ID:** `arc_client_card_commission`

## Setup

Corporate trip; ticket $1,200 on **company card through ARC**; agency commission $120.

## Entities

- Trip: `client_party` = employer org
- Booking: `arc_client_card`, ticket document $1,200
- PNR: optional

## At `on_document_issue`

| FI | Amount |
|----|--------|
| — | No CR for ticket |
| Comm | $120 |
| info | Trip cost $1,200 |

## Payments

None for ticket face. Later: carrier/ARC → agency $120 → apply to Comm.

## Optional

Agency fee $40 → separate CR on fee booking or air booking (policy).

## Contrast

[arc-and-payments/01](../arc-and-payments/01-markup-arc-corp-card-stripe.md) = agency collects full retail via Stripe.
