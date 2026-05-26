# Tier 1: Air exchange — even exchange + add collect

**ID:** `air_exchange_add_collect`  
**Profile:** `arc_agency_collect`

## Setup

Original ticket AP $800 cleared; client paid $850; new ticket $900; **$100 add collect** from client.

## Entities

| | |
|---|---|
| Booking | Same air booking (preferred) |
| Documents | Original `exchanged`; new ticket issued |
| Event | `ExchangeEvent` |

## Steps

| Step | Action |
|------|--------|
| Original | Document status exchanged; retain history |
| Adjust | Reverse/adjust AP/CR tied to old doc per ARC advice |
| New doc | $900 ticket; AP $900; CR $900 (+ markup if any) |
| Add collect | CR $100 delta; client pays via Stripe |
| Commission | Delta adjustment on Comm |
| Corp card | Second AP payment on card; add collect reimburses float |

## Even exchange ($0 add collect)

Value dispositions balance old/new; AP delta on card only.

## Links

`ExchangeEvent.original_document_id`, `new_document_id`, `add_collect_amount`.

## MVP

Defer coupon math; capture amounts + document links + event.

## Related

[arc-and-payments/01-markup-arc-corp-card-stripe.md](../arc-and-payments/01-markup-arc-corp-card-stripe.md)
