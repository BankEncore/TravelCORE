# Tier 2: Refund exchange (lower fare, refund to client)

**ID:** `air_refund_exchange`  
**Prerequisites:** [tier-1/10-air-exchange-add-collect](../tier-1/10-air-exchange-add-collect.md), [arc-and-payments/01](../arc-and-payments/01-markup-arc-corp-card-stripe.md)

## Summary

Original ticket $800 (AP cleared on agency corp card; client paid $850 via Stripe). Exchanged to $600 ticket; **$200 refund** owed to client. ARC may **credit agency card** while client refund goes through **Stripe**—two rails.

## Entities

- Same **air Booking** (preferred)
- `TravelDocument`: original ticket → status `exchanged`
- `TravelDocument`: new ticket $600
- `ExchangeEvent` with `refund_amount`, document links

## Financial steps

| Step | Action |
|------|--------|
| 1 | `ExchangeEvent`; link original + new documents |
| 2 | Reverse/adjust FIs tied to **original** doc (AP, CR, Comm per ARC advice) |
| 3 | Issue new doc: CR $600 + markup?, AP $600, Comm delta |
| 4 | `refund_payable` $200 (agency → client) |
| 5 | Client refund: **Payment** agency → client via Stripe refund → apply to RP |
| 6 | ARC: card credit $200 (or net in exchange settlement)—**Payment** arc → agency or card statement credit; do not conflate with Stripe |

## Invariants

- Do not delete original Stripe payment/application.
- Refund amount follows exchange event, not a manual CR edit.
- Commission reversal/adjustment separate from client refund rail.

## Policy forks

| # | Question |
|---|----------|
| 1 | Refund includes markup portion of original $850? |
| 2 | Who posts Stripe refund vs who records ARC card credit |

## Related

- [12-residual-emd-after-exchange.md](12-residual-emd-after-exchange.md)
- [13-even-exchange-zero-add-collect.md](13-even-exchange-zero-add-collect.md)
