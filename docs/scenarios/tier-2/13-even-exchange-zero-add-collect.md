# Tier 2: Even exchange (zero add collect)

**ID:** `air_even_exchange`  
**Prerequisites:** [tier-1/10-air-exchange-add-collect](../tier-1/10-air-exchange-add-collect.md)

## Summary

New ticket same value as old; **no client payment**. Agency corp card may still have AP delta from reissue. Value balanced via **ValueDisposition** and document links—not a $0 client payment hack.

## Entities

- Same air Booking
- Original + new `TravelDocument`
- `ExchangeEvent`: `add_collect_amount` = 0

## Financial steps

| Step | Action |
|------|--------|
| 1 | Exchange event; original doc `exchanged` |
| 2 | Reverse/adjust old doc AP/CR/Comm |
| 3 | New doc FIs at new doc amounts (may equal old) |
| 4 | **ValueDisposition** explains fare/tax transfer old → new |
| 5 | Corp card: second AP charge/credit netted per ARC; **Payment** records card movement |

## Invariants

- Do not create `Payment` client → agency for $0.
- Do not skip exchange event because “no money.”

## MVP

Document-level amounts only; defer per-coupon status if not modeled.

## Related

- [11-refund-exchange.md](11-refund-exchange.md)
