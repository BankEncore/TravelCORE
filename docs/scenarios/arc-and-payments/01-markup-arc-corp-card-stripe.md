# ARC ticket + markup: agency corp card settles ARC, client pays via Stripe

**ID:** `arc_markup_corp_card_stripe`  
**Segment:** arc-and-payments  
**Profile:** `arc_agency_collect` + markup in `pricing_lines`

## Summary

Commissionable ARC ticket with agency markup. ARC settled on **agency corporate card**; client pays **face + markup** via **Stripe**. Four money stories: ARC payable, client receivable, commission, processor fees.

## Commercial facts (example)

| Component | Amount | Channel |
|-----------|--------|---------|
| Ticket face | $800 | ARC / agency corp card |
| Markup | $50 | Agency income |
| Client charge | $850 | Stripe (agency MoR) |
| Commission | $80 | Later from carrier/ARC |

## Entity layout

```
Trip
└── Booking: ARC air
      commercial_profile_code: arc_agency_collect
      pricing_lines: fare_to_arc $800, markup $50
      TravelDocument: Ticket $800
      Segments, optional PnrRecord
```

One booking; markup is not a separate booking.

## FIs at ticket issue

| item_type | Owing → Owed | Amount |
|-----------|--------------|--------|
| `client_receivable` | client → agency | $850 |
| `arc_payable` | agency → arc | $800 |
| `commission_receivable` | carrier/arc → agency | $80 ○ |

**Do not** put markup on `arc_payable`.

## Rail A — Agency corp card → ARC

| | |
|---|---|
| Payment | agency → arc, $800, corp card |
| Application | → `arc_payable` |

After A: card floated $800; client CR $850 still open.

## Rail B — Client → agency via Stripe

| | |
|---|---|
| Payment | client → agency, $850, `processor_reference` |
| Application | → `client_receivable` $850 |

## Processor fees

| | |
|---|---|
| Payment amount | Gross $850 |
| Processor fee | Separate FI (~$25); not netted into CR |
| Bank deposit | Settlement batch later (~$825) |

## Agency card reimbursement

**Implicit (recommended):** CR $850 covers reimbursing $800 pass-through; corp card only clears `arc_payable`. Use explicit `agency_card_reimbursement` FI only when pass-through and markup are billed separately.

## P&L net

| Flow | Effect |
|------|--------|
| Corp card → ARC | −$800 pass-through |
| Stripe | +$850 clears CR |
| Processor fee | −$25 expense |
| Commission | +$80 when received |
| Markup | $50 in $850 − $800 |

**Float:** If A before B, alert “client due $850 / ARC paid on agency card.”

## Sequences

```mermaid
sequenceDiagram
  participant Agency
  participant ARC
  participant Client
  participant Stripe

  Note over Agency,ARC: Ticket issued
  Agency->>ARC: Corp card $800
  Client->>Stripe: $850
  Stripe->>Agency: Capture
  Agency->>Agency: Apply to CR $850
```

## Anti-patterns

| Don't | Why |
|-------|-----|
| arc_payable $850 | Markup not owed to ARC |
| Client payment $800 | Undercollects markup |
| Stripe net $825 as payment | Breaks audit |
| Treat $850 as all income | $800 is pass-through |

## Related

- [tier-1/01-stripe-chargeback-after-arc-corp-card.md](../tier-1/01-stripe-chargeback-after-arc-corp-card.md)
- [corporate/01-gds-pnr-air-hotel-car-emd.md](../corporate/01-gds-pnr-air-hotel-car-emd.md)

## Bottom line

**One air booking:** CR $850, AP $800 (corp card), Stripe clears CR, commission separate, processor fee separate.
