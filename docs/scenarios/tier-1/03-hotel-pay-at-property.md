# Tier 1: Hotel pay-at-property + commission after stay

**ID:** `hotel_pay_at_property`  
**Profile:** `supplier_collect_commission` or `commission_only`

## Setup

2 nights; client pays hotel $400 at checkout; agency commission $60 after departure.

## Entities

Booking + `SupplierReservation` + `TravelService`.

## On confirm

| FI | Amount |
|----|--------|
| Comm | $60 |
| info | Trip cost $400 |

## Payment

Hotel/wholesaler → agency $60 → apply to Comm.

## Not emitted

CR, SP for room (unless separate agency fee booking).
