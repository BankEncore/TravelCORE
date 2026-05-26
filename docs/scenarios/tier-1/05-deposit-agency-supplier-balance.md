# Tier 1: Agency deposit + supplier-collected balance

**ID:** `package_deposit_supplier_balance`  
**Profile:** `deposit_agency_balance_supplier`  
**Variant:** `commission_on_full_fare` vs `commission_on_agency_portion`

## Setup

Package: $300 deposit to agency; $1,200 balance paid to operator at travel; 15% commission on full $1,500.

## On schedule

| FI | Amount |
|----|--------|
| CR (deposit) | $300 |
| info | Balance due operator $1,200 |
| Comm | $225 (15% × $1,500) |

## Payments

1. Client → agency $300 → CR  
2. After travel: operator → agency $225 → Comm  

## Not emitted

CR for $1,200 supplier balance.

## Policy fork

| Variant | Comm |
|---------|------|
| `commission_on_full_fare` | $225 |
| `commission_on_agency_portion` | $45 on $300 only |

Store on `commercial_profile_variant`.
