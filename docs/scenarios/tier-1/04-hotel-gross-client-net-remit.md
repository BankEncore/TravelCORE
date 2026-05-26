# Tier 1: Agency net remit, gross client presentation

**ID:** `hotel_gross_remit`  
**Profile:** `agency_collect_gross`

## Setup

Client billed $500; agency remits $420 net; commission $80.

## On confirm

| FI | Amount |
|----|--------|
| CR | $500 |
| SP | $420 |
| Comm | $80 ○ |

## Payments

1. Client → agency $500 → CR  
2. Agency → hotel $420 → SP  

## Invariant

Client payment applications target **CR only**; remittance targets **SP only**.

## Trip view

Total cost $500; agency collected $500; remit due $420.
