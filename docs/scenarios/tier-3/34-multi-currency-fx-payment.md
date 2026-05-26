# Tier 3: Multi-currency — EUR quote, USD payment

**ID:** `payment_fx_eur_usd`  
**Prerequisites:** [01-booking-commercial-profiles](../../01-booking-commercial-profiles-and-fi-emission.md)

## Summary

Cruise quoted **€6,000**; client pays **$6,500 USD** at day's rate. FIs carry `currency_code`; payment may differ from FI currency with **FX policy**.

## Entities

- Booking FI: `currency_code` EUR, amount €6,000 CR
- Payment: USD $6,500, `exchange_rate` snapshot optional

## Policy forks

| Policy | Application |
|--------|-------------|
| **FI currency authoritative** | Apply USD converted to EUR equivalent at payment date |
| **Payment currency matches trip** | Force USD FIs at quote time |
| **FX gain/loss** | Separate adjustment FI (Phase 14) |

## MVP deferral

Schema: `currency_code` everywhere. Workflow: single operating currency + manual adjustment OK for MVP.

## Invariants

- Do not sum EUR + USD in one balance without conversion.
- Open amount logic uses FI currency or normalized base—pick one.

## Related

- [33-accounting-gl-export.md](33-accounting-gl-export.md)
