# Tier 3: Agency corporate card statement reconciliation

**ID:** `agency_card_statement_recon`  
**Prerequisites:** [arc-and-payments/01](../arc-and-payments/01-markup-arc-corp-card-stripe.md), [26-arc-bsp-settlement-import.md](26-arc-bsp-settlement-import.md)

## Summary

Month-end **card statement** lists ARC charges, hotel charges, fees. Match to `Payment` records (agency → arc/supplier) and open `arc_payable` / `supplier_payable`.

## Example statement lines

| Date | Merchant | Amount | Match to |
|------|----------|--------|----------|
| 3/1 | ARC | $800 | Payment → arc_payable ticket |
| 3/1 | ARC | $60 | Payment → arc_payable EMD |
| 3/5 | Marriott | $420 | Payment → hotel SP |

## Unmatched

| Line | Action |
|------|--------|
| Charge no Payment in CORE | Exception: missing payment entry |
| Payment no statement line | Outstanding until statement import |

## Settlement batch type

`agency_corporate_card_statement` — distinct from ARC BSP file (may overlap ARC lines; dedupe by ref).

## Invariants

- Card statement import does not create new AP FIs if already issued at document issue.
- Float report: AP paid on card, CR still open from client.

## Related

- [tier-1/01](../tier-1/01-stripe-chargeback-after-arc-corp-card.md)
