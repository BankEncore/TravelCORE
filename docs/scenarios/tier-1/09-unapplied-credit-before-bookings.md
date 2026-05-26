# Tier 1: Client overpays before bookings exist

**ID:** `unapplied_then_cruise`

## Setup

Trip created; client pays $5,000 “for Europe”; no bookings yet.

## Model

| Step | Action |
|------|--------|
| Payment | client → agency $5,000 |
| FIs | None yet — no application targets |
| Hold | SV type `unapplied_client_credit`, `owner_party_id` = client |
| Add cruise | Emit CR $8,600 |
| Apply | SVApplication or application from unapplied → CR (up to $5,000) |

## Split payers

Unapplied is **per payer party**, not trip-global.

## Invariant

Unapplied ≠ `client_receivable` (no obligation until booking exists).
