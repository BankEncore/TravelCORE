# Tier 2 scenarios

**Corporate / ARC depth** and **PNR import edge cases**. These extend Tier 1 by stressing document lifecycle, settlement adjustments, mixed collection on one air sale, and import guardrails.

**Prerequisites:** Tier 1 complete (especially [10-air-exchange-add-collect](../tier-1/10-air-exchange-add-collect.md), [02-arc-client-card](../tier-1/02-arc-client-card-commission-only.md)), plus [corporate/01](../corporate/01-gds-pnr-air-hotel-car-emd.md) and [arc-and-payments/01](../arc-and-payments/01-markup-arc-corp-card-stripe.md).

**Product phase (approx.):** MVP-B / architecture plan Phases 10–12 (settlement shell, ARC documents, exchanges).

## Quick matrix

| # | Doc | Primary stress |
|---|-----|----------------|
| 11 | [11-refund-exchange.md](11-refund-exchange.md) | Lower fare; refund payable + ARC card credit vs client refund |
| 12 | [12-residual-emd-after-exchange.md](12-residual-emd-after-exchange.md) | Residual value; stored value + document link |
| 13 | [13-even-exchange-zero-add-collect.md](13-even-exchange-zero-add-collect.md) | Doc swap; value disposition; no client cash |
| 14 | [14-adm-on-ticket.md](14-adm-on-ticket.md) | ADM; agency owes ARC; settlement line |
| 15 | [15-acm-on-ticket.md](15-acm-on-ticket.md) | ACM; ARC owes agency |
| 16 | [16-tasf-arc-pay-same-pnr.md](16-tasf-arc-pay-same-pnr.md) | TASF on air booking vs separate fee booking |
| 17 | [17-passive-hotel-pay-at-property.md](17-passive-hotel-pay-at-property.md) | PNR import must not emit phantom hotel CR |
| 18 | [18-mixed-mor-ticket-emd.md](18-mixed-mor-ticket-emd.md) | Client-card ticket + agency-collected EMD |
| 19 | [19-split-pnr-passive-segments.md](19-split-pnr-passive-segments.md) | PNR ↔ booking cardinality; passive/ARNK |
| 20 | [20-conjunctive-tickets-one-pnr.md](20-conjunctive-tickets-one-pnr.md) | Multiple ticket documents; one air booking |
| 21 | [21-future-travel-credit-cross-trip.md](21-future-travel-credit-cross-trip.md) | SV from cancel on trip A → air on trip B |
| 22 | [22-add-air-to-cruise-trip.md](22-add-air-to-cruise-trip.md) | Leisure trip + new PNR/air booking |

## Schema / API decisions Tier 2 forces

| Decision | Scenarios |
|----------|-----------|
| FI emission **per travel document** (override booking profile) | 18, 16, 12 |
| Document types: `adm`, `acm`, `refund_document`, `tasf_arc_pay` | 11, 14–16 |
| PNR import creates **draft** bookings (no FI until confirmed) | 17, 19 |
| Exchange/refund **multi-rail** (ARC card credit ≠ Stripe refund) | 11, 12 |
| Document-level vs coupon-level tracking (MVP: document-level) | 13, 20 |

## Cross-scenario invariants

1. **Exchange/refund** preserves original documents and payment history; use events + reversals.
2. **ADM/ACM** are adjustment/accountable docs—not informal notes.
3. **PNR sync** updates structure; money changes only via confirm, document issue, or lifecycle events.
4. **Markup and seat EMD** are not automatically the same commercial treatment as the ticket.
5. **ARC payable** always matches accountable document face (per doc), not client retail total.

## Suggested fixtures

| Fixture | Doc |
|---------|-----|
| `air_refund_exchange` | 11 |
| `air_residual_emd` | 12 |
| `air_even_exchange` | 13 |
| `arc_adm` | 14 |
| `arc_acm` | 15 |
| `arc_tasf_on_air_booking` | 16 |
| `pnr_passive_hotel_pay_at_property` | 17 |
| `air_mixed_mor_ticket_emd` | 18 |
| `pnr_passive_segments` | 19 |
| `air_conjunctive_tickets` | 20 |
| `stored_value_cross_trip` | 21 |
| `trip_cruise_plus_air` | 22 |

## Build order (recommended)

1. 17 → 18 → 11 → 14 → 16 → 12 → 19 → 15 → 13 → 20 → 22 → 21
