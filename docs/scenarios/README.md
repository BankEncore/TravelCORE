# TravelCORE Scenario Library

Worked examples for validating the domain model, commercial profiles, and financial flows. Each scenario answers: **entities**, **profiles**, **FIs emitted**, **payments**, **invariants**, and **policy forks**.

## Companion documents

- [02-domain-model-summary.md](../02-domain-model-summary.md) — consolidated overview
- [03-implementation-conventions.md](../03-implementation-conventions.md) — Rails/DB conventions
- [00-travelcore-concept-and-architecture-plan.md](../00-travelcore-concept-and-architecture-plan.md)
- [01-booking-commercial-profiles-and-fi-emission.md](../01-booking-commercial-profiles-and-fi-emission.md)

## How scenarios are grouped

| Folder | Focus | Typical pattern |
|--------|--------|-----------------|
| [corporate/](corporate/) | GDS PNR, ARC, multi-booking trips | 1 PNR → many bookings |
| [leisure/](leisure/) | Cruise, packages, traveler allocation | 1 confirmation → 1 booking |
| [arc-and-payments/](arc-and-payments/) | ARC + agency card + processors | Multi-rail money on one air booking |
| [tier-1/](tier-1/) | Focused regression cases (shorter) | Single stress per doc |
| [tier-2/](tier-2/) | ARC/document depth, PNR import edge cases | Exchange, ADM/ACM, mixed MoR |
| [tier-3/](tier-3/) | Imports, reconciliation, group/leisure, GL/FX | Settlement batches, exceptions, splits |

## Scenario index

### Corporate

| Doc | Title |
|-----|--------|
| [01-gds-pnr-air-hotel-car-emd.md](corporate/01-gds-pnr-air-hotel-car-emd.md) | Single PNR: air, hotel, car, ARC fee, seat EMD |

### Leisure (cruise)

| Doc | Title |
|-----|--------|
| [01-cruise-cabin-per-traveler-pricing.md](leisure/01-cruise-cabin-per-traveler-pricing.md) | Family of 4, one cabin, per-traveler pricing |
| [02-split-payer-two-households.md](leisure/02-split-payer-two-households.md) | Same cabin, two households pay separately |
| [03-traveler-removal-manifest-change.md](leisure/03-traveler-removal-manifest-change.md) | One traveler off cabin before final payment |

### ARC and payments

| Doc | Title |
|-----|--------|
| [01-markup-arc-corp-card-stripe.md](arc-and-payments/01-markup-arc-corp-card-stripe.md) | Commissionable ARC ticket + markup; corp card settles ARC; client pays via Stripe |

### Tier 1 playbook

| Doc | Title |
|-----|--------|
| [README.md](tier-1/README.md) | Index + quick matrix + cross-scenario invariants |
| [01-stripe-chargeback-after-arc-corp-card.md](tier-1/01-stripe-chargeback-after-arc-corp-card.md) | Chargeback after ARC corp card + Stripe |
| [02-arc-client-card-commission-only.md](tier-1/02-arc-client-card-commission-only.md) | Corporate air: client card via ARC, commission only |
| [03-hotel-pay-at-property.md](tier-1/03-hotel-pay-at-property.md) | Pay at property + commission after stay |
| [04-hotel-gross-client-net-remit.md](tier-1/04-hotel-gross-client-net-remit.md) | Agency net remit, gross client presentation |
| [05-deposit-agency-supplier-balance.md](tier-1/05-deposit-agency-supplier-balance.md) | Agency deposit + supplier-collected balance |
| [06-plan-to-go-disposition.md](tier-1/06-plan-to-go-disposition.md) | Plan-to-go fee → book or forfeit |
| [07-whole-cabin-cancel-split-payers.md](tier-1/07-whole-cabin-cancel-split-payers.md) | Full cabin cancel, two paying households |
| [08-supplier-commission-statement.md](tier-1/08-supplier-commission-statement.md) | One check, ten bookings |
| [09-unapplied-credit-before-bookings.md](tier-1/09-unapplied-credit-before-bookings.md) | Client overpays before bookings exist |
| [10-air-exchange-add-collect.md](tier-1/10-air-exchange-add-collect.md) | Even exchange + add collect |

### Tier 2 — ARC / PNR depth

See [tier-2/README.md](tier-2/README.md) for the full matrix (scenarios 11–22).

| Doc | Title |
|-----|--------|
| [11-refund-exchange.md](tier-2/11-refund-exchange.md) | Refund exchange (lower fare) |
| [12-residual-emd-after-exchange.md](tier-2/12-residual-emd-after-exchange.md) | Residual EMD after exchange |
| [13-even-exchange-zero-add-collect.md](tier-2/13-even-exchange-zero-add-collect.md) | Even exchange, zero add collect |
| [14-adm-on-ticket.md](tier-2/14-adm-on-ticket.md) | ADM on ticket |
| [15-acm-on-ticket.md](tier-2/15-acm-on-ticket.md) | ACM on ticket |
| [16-tasf-arc-pay-same-pnr.md](tier-2/16-tasf-arc-pay-same-pnr.md) | TASF / ARC Pay on same PNR |
| [17-passive-hotel-pay-at-property.md](tier-2/17-passive-hotel-pay-at-property.md) | Passive hotel, pay at property |
| [18-mixed-mor-ticket-emd.md](tier-2/18-mixed-mor-ticket-emd.md) | Client-card ticket + agency-collected EMD |
| [19-split-pnr-passive-segments.md](tier-2/19-split-pnr-passive-segments.md) | Split PNR, passive segments, ARNK |
| [20-conjunctive-tickets-one-pnr.md](tier-2/20-conjunctive-tickets-one-pnr.md) | Conjunctive tickets, one PNR |
| [21-future-travel-credit-cross-trip.md](tier-2/21-future-travel-credit-cross-trip.md) | Future travel credit on new trip |
| [22-add-air-to-cruise-trip.md](tier-2/22-add-air-to-cruise-trip.md) | Add air PNR to cruise trip |

### Tier 3 — Integrations, group, accounting

See [tier-3/README.md](tier-3/README.md) for groups A–D and build order (scenarios 23–36).

| Doc | Title |
|-----|--------|
| [23-whole-cabin-cancel-full-disposition.md](tier-3/23-whole-cabin-cancel-full-disposition.md) | Whole-cabin cancel — full disposition matrix |
| [24-group-tour-attrition-minimum.md](tier-3/24-group-tour-attrition-minimum.md) | Group tour attrition / minimum pax |
| [25-travel-insurance-booking.md](tier-3/25-travel-insurance-booking.md) | Travel insurance booking |
| [26-arc-bsp-settlement-import.md](tier-3/26-arc-bsp-settlement-import.md) | ARC/BSP settlement file import |
| [27-processor-settlement-import.md](tier-3/27-processor-settlement-import.md) | Processor (Stripe) payout import |
| [28-commission-statement-import.md](tier-3/28-commission-statement-import.md) | Commission statement import + match |
| [29-pnr-gds-import-reconciliation.md](tier-3/29-pnr-gds-import-reconciliation.md) | PNR/GDS sync reconciliation |
| [30-settlement-exception-unmatched.md](tier-3/30-settlement-exception-unmatched.md) | Unmatched settlement exception |
| [31-chargeback-in-processor-batch.md](tier-3/31-chargeback-in-processor-batch.md) | Chargeback in processor batch |
| [32-advisor-ic-commission-split.md](tier-3/32-advisor-ic-commission-split.md) | Advisor / IC commission split |
| [33-accounting-gl-export.md](tier-3/33-accounting-gl-export.md) | GL / accounting export |
| [34-multi-currency-fx-payment.md](tier-3/34-multi-currency-fx-payment.md) | Multi-currency / FX payment |
| [35-agency-card-statement-reconciliation.md](tier-3/35-agency-card-statement-reconciliation.md) | Agency card statement recon |
| [36-tax-and-fee-line-reporting.md](tier-3/36-tax-and-fee-line-reporting.md) | Tax and fee pricing lines |

## Modeling rules (all scenarios)

1. **Booking** = minimum unit where **money-flow rules** are the same.
2. **Reservation / PNR** = external references; not the commercial root.
3. **Payments** record movement; **applications** connect to FIs; do not mutate FI amounts in place.
4. **Refunds** follow **who paid** (application history), not traveler count alone.
5. **Markup** is not included in `arc_payable`.

## Suggested implementation fixtures

| Fixture | Scenario doc |
|---------|----------------|
| `corporate_pnr_multi_booking` | corporate/01 |
| `cruise_family_per_traveler` | leisure/01 |
| `cruise_split_payer` | leisure/02 |
| `cruise_manifest_removal` | leisure/03 |
| `arc_markup_corp_card_stripe` | arc-and-payments/01 |
| `arc_stripe_chargeback` | tier-1/01 |
| `arc_client_card_commission` | tier-1/02 |
| `hotel_pay_at_property` | tier-1/03 |
| `hotel_gross_remit` | tier-1/04 |
| `package_deposit_supplier_balance` | tier-1/05 |
| `plan_to_go_disposition` | tier-1/06 |
| `cruise_cancel_split_payer` | tier-1/07 |
| `commission_statement_jan` | tier-1/08 |
| `unapplied_then_cruise` | tier-1/09 |
| `air_exchange_add_collect` | tier-1/10 |
| `air_refund_exchange` | tier-2/11 |
| `air_residual_emd` | tier-2/12 |
| `air_even_exchange` | tier-2/13 |
| `arc_adm` | tier-2/14 |
| `arc_acm` | tier-2/15 |
| `arc_tasf_on_air_booking` | tier-2/16 |
| `pnr_passive_hotel_pay_at_property` | tier-2/17 |
| `air_mixed_mor_ticket_emd` | tier-2/18 |
| `pnr_passive_segments` | tier-2/19 |
| `air_conjunctive_tickets` | tier-2/20 |
| `stored_value_cross_trip` | tier-2/21 |
| `trip_cruise_plus_air` | tier-2/22 |
| `cruise_cancel_full_disposition` | tier-3/23 |
| `group_tour_attrition` | tier-3/24 |
| `booking_travel_insurance` | tier-3/25 |
| `import_arc_bsp_weekly` | tier-3/26 |
| `import_stripe_payout` | tier-3/27 |
| `import_commission_statement` | tier-3/28 |
| `import_pnr_reconcile` | tier-3/29 |
| `settlement_exception_unmatched` | tier-3/30 |
| `processor_batch_chargeback` | tier-3/31 |
| `advisor_ic_split` | tier-3/32 |
| `gl_export_month_end` | tier-3/33 |
| `payment_fx_eur_usd` | tier-3/34 |
| `agency_card_statement_recon` | tier-3/35 |
| `pricing_tax_lines` | tier-3/36 |

## Related follow-ups (not yet written)

- Payment reallocation audit workflow (expand tier-1 reallocation note)
- Supplier API real-time booking (vs batch import)
- Multi-tenant host agency isolation
- Automated fare audit / best fare guarantee disputes
