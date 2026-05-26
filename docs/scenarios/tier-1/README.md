# Tier 1 scenarios

Focused cases for regression tests and MVP validation. Each doc is shorter than corporate/leisure walkthroughs; see [../README.md](../README.md) for the full index.

**Legend:** CR = `client_receivable`, SP = `supplier_payable`, AP = `arc_payable`, Comm = `commission_receivable`, RP = `refund_payable`, SV = stored value.

## Quick matrix

| # | Doc | Profile(s) | Key FIs | Key payments |
|---|-----|------------|---------|--------------|
| 1 | [01-stripe-chargeback-after-arc-corp-card.md](01-stripe-chargeback-after-arc-corp-card.md) | `arc_agency_collect` + markup | CR reopen, chargeback status | Stripe dispute; ARC separate |
| 2 | [02-arc-client-card-commission-only.md](02-arc-client-card-commission-only.md) | `arc_client_card` | Comm only | Commission in |
| 3 | [03-hotel-pay-at-property.md](03-hotel-pay-at-property.md) | `supplier_collect_commission` | Comm; info cost | Commission in |
| 4 | [04-hotel-gross-client-net-remit.md](04-hotel-gross-client-net-remit.md) | `agency_collect_gross` | CR, SP, Comm | Client in; remit out |
| 5 | [05-deposit-agency-supplier-balance.md](05-deposit-agency-supplier-balance.md) | `deposit_agency_balance_supplier` | CR deposit, Comm | Deposit; comm later |
| 6 | [06-plan-to-go-disposition.md](06-plan-to-go-disposition.md) | `plan_to_go` | CR → SV / income / RP | Fee in; apply to cruise |
| 7 | [07-whole-cabin-cancel-split-payers.md](07-whole-cabin-cancel-split-payers.md) | `agency_collect_net` | Reverse TRs, RP by payer | Refunds out |
| 8 | [08-supplier-commission-statement.md](08-supplier-commission-statement.md) | (existing Comm) | Settlement batch | One payment → many apps |
| 9 | [09-unapplied-credit-before-bookings.md](09-unapplied-credit-before-bookings.md) | — then profile | SV unapplied | Payment first |
| 10 | [10-air-exchange-add-collect.md](10-air-exchange-add-collect.md) | `arc_agency_collect` | Doc swap, AP/CR delta | Card + add collect |

## Cross-scenario invariants

1. Payments do not change FI amounts—applications, reversals, adjustments do.
2. Markup is not on `arc_payable`.
3. Gross hotel: client payment ≠ supplier remittance application.
4. Refunds follow payer application history.
5. Unapplied credit is party-scoped.
6. One commission payment → many applications + settlement lines.
7. Chargeback / exchange = new events + links; no deleted history.

## Deep-dive prerequisites

| Tier 1 | Builds on |
|--------|-----------|
| 1 | [arc-and-payments/01-markup-arc-corp-card-stripe.md](../arc-and-payments/01-markup-arc-corp-card-stripe.md) |
| 7 | [leisure/02-split-payer-two-households.md](../leisure/02-split-payer-two-households.md) |
| 6 | [leisure/01-cruise-cabin-per-traveler-pricing.md](../leisure/01-cruise-cabin-per-traveler-pricing.md) |
