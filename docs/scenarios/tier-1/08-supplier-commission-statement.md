# Tier 1: Supplier commission statement — one check, ten bookings

**ID:** `commission_statement_jan`

## Setup

January statement; Comm open on 10 hotel/car bookings; supplier pays $1,150 (short $50).

## Entities

| | |
|---|---|
| `SettlementBatch` | `supplier_commission_statement`, period Jan |
| `SettlementLine` | Per booking Comm FI |
| `Payment` | supplier → agency $1,150 |

## Applications

Apply across Comm FIs until exhausted (oldest-first or line-match — **policy**).

## Short pay

$50 remains open **or** adjustment/write-off −$50.

## Overpay

$1,200 payment → $50 unapplied on payment for later application.

## Note

No new bookings—payment + application + settlement only.
