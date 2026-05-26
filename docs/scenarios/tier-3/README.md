# Tier 3 scenarios

**Leisure/group depth**, **import & reconciliation automation**, and **accounting / internal settlement**. These assume Tier 1–2 spines work manually; Tier 3 stresses **batch imports**, **exception handling**, **splits**, and **GL/multi-currency**.

**Prerequisites:** Tier 1–2, especially [tier-1/07](../tier-1/07-whole-cabin-cancel-split-payers.md), [tier-1/08](../tier-1/08-supplier-commission-statement.md), [tier-2/11](../tier-2/11-refund-exchange.md).

**Product phase (approx.):** Plan Phases 13–14 (integrations, accounting expansion).

## Groups

| Group | Focus | Scenarios |
|-------|--------|-----------|
| **A — Leisure / group** | Packages, attrition, insurance, full cancel math | 23–25 |
| **B — Imports** | ARC BSP, processor, commission statement, PNR | 26–29 |
| **C — Reconciliation ops** | Exceptions, chargebacks in batch, reallocation | 30–31 |
| **D — Internal / accounting** | IC split, GL export, FX, card statement, tax lines | 32–36 |

## Quick matrix

| # | Doc | Primary stress |
|---|-----|----------------|
| 23 | [23-whole-cabin-cancel-full-disposition.md](23-whole-cabin-cancel-full-disposition.md) | Full numeric disposition; split payers |
| 24 | [24-group-tour-attrition-minimum.md](24-group-tour-attrition-minimum.md) | Group block; attrition; minimum pax |
| 25 | [25-travel-insurance-booking.md](25-travel-insurance-booking.md) | Insurance as separate booking/profile |
| 26 | [26-arc-bsp-settlement-import.md](26-arc-bsp-settlement-import.md) | Weekly BSP file → batch → match docs/FIs |
| 27 | [27-processor-settlement-import.md](27-processor-settlement-import.md) | Stripe payout batch; fees; net deposit |
| 28 | [28-commission-statement-import.md](28-commission-statement-import.md) | Imported statement auto-match + exceptions |
| 29 | [29-pnr-gds-import-reconciliation.md](29-pnr-gds-import-reconciliation.md) | Ongoing PNR sync vs booked/ticketed state |
| 30 | [30-settlement-exception-unmatched.md](30-settlement-exception-unmatched.md) | Unmatched line; advisor resolution |
| 31 | [31-chargeback-in-processor-batch.md](31-chargeback-in-processor-batch.md) | Chargeback + fees in same deposit period |
| 32 | [32-advisor-ic-commission-split.md](32-advisor-ic-commission-split.md) | Host/IC split on agency income |
| 33 | [33-accounting-gl-export.md](33-accounting-gl-export.md) | Operational FIs → journal lines |
| 34 | [34-multi-currency-fx-payment.md](34-multi-currency-fx-payment.md) | Quote EUR; pay USD; FI currency rules |
| 35 | [35-agency-card-statement-reconciliation.md](35-agency-card-statement-reconciliation.md) | Corp card statement vs AP payments |
| 36 | [36-tax-and-fee-line-reporting.md](36-tax-and-fee-line-reporting.md) | Pricing lines; pass-through vs income |

## Schema / API decisions Tier 3 forces

| Decision | Scenarios |
|----------|-----------|
| `SettlementBatch.source` = import file id | 26–28, 30 |
| Exception queue entity + resolution workflow | 28, 30 |
| `AdvisorSplit` or internal settlement on income FIs | 32 |
| `GlExportLine` mapping from item_type + profile | 33 |
| `currency_code` on FI/Payment; FX rate snapshot | 34 |
| Pricing line types for tax/VAT/resort fee | 36 |

## Cross-scenario invariants

1. **Import never silently overwrites** payment applications or issued document amounts.
2. **Matched** settlement lines link to existing FIs/documents; unmatched go to **exception**.
3. **GL export** is derived from operational truth, not a parallel ledger.
4. **IC split** applies to **agency income**, not client pass-through.
5. Group/attrition changes use **events + adjustments**, not deleted bookings.

## Suggested fixtures

| Fixture | Doc |
|---------|-----|
| `cruise_cancel_full_disposition` | 23 |
| `group_tour_attrition` | 24 |
| `booking_travel_insurance` | 25 |
| `import_arc_bsp_weekly` | 26 |
| `import_stripe_payout` | 27 |
| `import_commission_statement` | 28 |
| `import_pnr_reconcile` | 29 |
| `settlement_exception_unmatched` | 30 |
| `processor_batch_chargeback` | 31 |
| `advisor_ic_split` | 32 |
| `gl_export_month_end` | 33 |
| `payment_fx_eur_usd` | 34 |
| `agency_card_statement_recon` | 35 |
| `pricing_tax_lines` | 36 |

## Build order (recommended)

1. 23 → 26 → 27 → 28 → 30 → 31 → 32 → 33 → 34 → 35 → 24 → 25 → 29 → 36
