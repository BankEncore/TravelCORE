# TravelCORE Implementation Conventions

**Status:** Active — apply to migrations, models, and services from the first commit.  
**Related:** [02-domain-model-summary.md](./02-domain-model-summary.md), [01-booking-commercial-profiles-and-fi-emission.md](./01-booking-commercial-profiles-and-fi-emission.md)

Short rules for Rails 8 + PostgreSQL. Domain names follow the planning docs; this file fixes **how** they appear in code and the database.

---

## 1. Naming

### 1.1 Tables and models

| Rule | Example |
|------|---------|
| Table names | `snake_case`, plural (`financial_items`, `trip_travelers`) |
| Model names | `CamelCase`, singular (`FinancialItem`, `TripTraveler`) |
| Join tables | Alphabetical (`booking_travelers` only if needed; prefer explicit models) |
| Avoid `reservations` as the commercial booking table | Use `bookings` for the commercial unit |
| Supplier-facing conf | `supplier_reservations` |
| GDS records | `pnr_records` |

### 1.2 Columns

| Rule | Example |
|------|---------|
| Foreign keys | `{association}_id` (`trip_id`, `owing_party_id`) |
| Enums in DB | `string` columns, not integers (readable, easy to extend) |
| Codes | `snake_case` matching docs (`commercial_profile_code`, `item_type`) |
| Booleans | `is_` or positive name (`refundable`, not `not_refundable`) |
| Timestamps | Rails defaults `created_at`, `updated_at` on all tenant data |

### 1.3 Ruby

| Rule | Example |
|------|---------|
| Services | `Namespace::VerbNoun` (`CommercialProfiles::EmitFinancialItems`, `Payments::ApplyToItems`) |
| Emitters per profile | `CommercialProfiles::AgencyCollectNet` |
| Query objects | `Trips::ClientBalance`, `FinancialItems::OpenAmount` |
| Avoid `Component` in class names | Use `TravelService`, `ItineraryItem` |

### 1.4 Domain terms (do not rename in code)

| Use | Do not use for the same concept |
|-----|----------------------------------|
| `Booking` | `Reservation` (reserved for supplier conf) |
| `SupplierReservation` | `Booking` |
| `PnrRecord` | `Booking` |
| `FinancialItem` | `Charge`, `LineItem`, `Balance` (as a stored ledger row) |
| `PaymentApplication` | Allocations buried on `Payment` |

---

## 2. Multi-tenancy (`agency_id`)

### 2.1 Rule

Every **tenant-owned** row includes `agency_id NOT NULL`, indexed.

Tenant root: **`agencies`** table. The logged-in workspace resolves `Current.agency` (or equivalent) and scopes queries.

### 2.2 Models that carry `agency_id`

At minimum (grow this list as features land):

- `parties`, `trips`, `trip_travelers`, `bookings`
- `financial_items`, `payments`, `payment_applications`
- `stored_values`, `stored_value_applications` (when added)
- `supplier_reservations`, `travel_services`, `pnr_records`, `travel_documents` (when added)

`parties` may be shared in theory; **MVP: scope parties to `agency_id`** for simplicity.

### 2.3 Models that inherit tenant via association

Child rows may omit redundant `agency_id` only if **always** loaded through a scoped parent and never queried standalone—prefer duplicating `agency_id` on high-volume tables (`financial_items`, `payments`) for integrity checks and indexing.

### 2.4 Cross-agency

No cross-`agency_id` FKs. ARC counterparty and suppliers are parties within the same agency.

---

## 3. Money

### 3.1 Storage

| Field | Type | Notes |
|-------|------|--------|
| Amount | `decimal(15, 2)` (adjust scale if needed) | Never `float` |
| Currency | `string`, ISO 4217, limit 3 | e.g. `USD`, `EUR` |
| Default MVP | Single operating currency per agency optional; still store `currency_code` on every FI and payment |

### 3.2 Rules

- **Financial item** `amount` is the original obligation amount; open amount is **derived** (see §5).
- **Payment** `amount` is gross cash moved; processor fees are **separate** FIs or settlement lines, not netted into `payments.amount`.
- Do not store trip or booking **balance** columns; compute in query objects.
- Rounding: apply per agency policy later; MVP documents amounts to 2 decimal places in USD.

### 3.3 Rails

```ruby
# migration
t.decimal :amount, precision: 15, scale: 2, null: false
t.string :currency_code, limit: 3, null: false, default: "USD"

# model — optional helper
validates :currency_code, inclusion: { in: ->(_) { Money::Currency.all.map(&:iso_code) } } # when using money gem
```

A money gem is optional for MVP; `decimal` + `currency_code` is sufficient if conventions are enforced.

---

## 4. Status and type enums (strings)

Use `string` columns + Rails `enum` (or frozen string constants) with values **exactly** as below unless this doc is updated.

### 4.1 `parties.party_type`

`person`, `organization`, `agency`, `counterparty`

### 4.2 `trips.status` (MVP subset)

`draft`, `active`, `completed`, `cancelled`

Add later: `quoted`, `archived`

### 4.3 `trip_travelers.status`

`active`, `removed`, `cancelled`

### 4.4 `bookings.status`

`draft`, `quoted`, `planned`, `confirmed`, `ticketed`, `active`, `completed`, `cancelled`, `exchanged`, `rebooked`, `voided`

MVP UI may only use: `draft`, `confirmed`, `cancelled`, `completed`

### 4.5 `bookings.commercial_profile_code`

Must match [01-booking-commercial-profiles-and-fi-emission.md](./01-booking-commercial-profiles-and-fi-emission.md):

`agency_fee_only`, `agency_collect_net`, `agency_collect_gross`, `markup_resale`, `supplier_collect_commission`, `commission_only`, `deposit_agency_balance_supplier`, `plan_to_go`, `arc_agency_collect`, `arc_client_card`

Optional: `commercial_profile_variant` string for policy forks (e.g. `commission_on_full_fare`).

### 4.6 `financial_items.item_type`

`client_receivable`, `traveler_receivable`, `supplier_payable`, `supplier_receivable`, `arc_payable`, `arc_receivable`, `commission_receivable`, `agency_income`, `service_fee`, `markup`, `refund_payable`, `stored_value`, `supplier_penalty`, `agency_cancellation_fee`, `adjustment`, `write_off`, `waiver`

MVP subset: `client_receivable`, `traveler_receivable`, `supplier_payable`, `commission_receivable`, `refund_payable`, `adjustment`

### 4.7 `financial_items.status`

`open`, `partially_applied`, `paid`, `settled`, `reversed`, `voided`, `adjusted`

### 4.8 `payments.status`

MVP: `draft`, `posted`, `voided`, `reversed`

Full (schema-ready): add `pending`, `authorized`, `captured`, `settled`, `failed`, `disputed`, `chargeback_open`, `chargeback_won`, `chargeback_lost`

### 4.9 `payment_applications.status`

`active`, `reversed`, `voided`

### 4.10 `stored_values.stored_value_type` (when added)

`unapplied_client_credit`, `future_travel_credit`, `residual_emd`, `agency_held_credit`, `plan_to_go_credit`, `promotional_credit`

### 4.11 `travel_documents.document_type` (when added)

`ticket`, `conjunctive_ticket`, `emd`, `mco`, `refund_document`, `tasf_arc_pay`, `adm`, `acm`, `supplier_document`

---

## 5. Financial integrity

| Rule | Implementation |
|------|----------------|
| No delete of posted `payments` or `payment_applications` | `void` / `reverse` + new rows |
| Applications sum ≤ payment amount | Validate in `Payments::ApplyToItems` |
| Applications sum ≤ FI open amount | Same |
| FI emission idempotency | Unique key on `(booking_id, emission_trigger, line_key)` or only emit on status transition `draft` → `confirmed` |
| Reallocation | Reverse applications, create new ones; do not update amounts in place |

---

## 6. Parties on financial rows

| Field | Meaning |
|-------|---------|
| `owing_party_id` | Who owes |
| `owed_party_id` | Who is owed |
| `financial_items.traveler_party_id` | Optional; who the charge is for (allocation) |
| `financial_items.bill_to_party_id` | Optional; who owes for statements (split pay) |
| `payments.payer_party_id` | Who sent funds |
| `payments.payee_party_id` | Who received funds |

Agency tenant party: one `parties` row with `party_type: agency` per `agencies` row, or `agency` record links to `party_id`.

---

## 7. IDs and audit

- Primary keys: `bigint` (`id`).
- External references: `external_reference`, `processor_reference`, `confirmation_number` (string, indexed where queried).
- `created_at` / `updated_at` required; consider `created_by_id` on money-moving actions in a follow-up migration.

---

## 8. Testing

- Name fixtures after [scenarios/README.md](./scenarios/README.md) (`agency_fee_only`, `cruise_family_per_traveler`, etc.).
- One integration test per commercial profile before adding the next emitter.
- Assert **open amounts** and balances, not only record counts.

---

## 9. Document map

| Doc | Use when |
|-----|----------|
| [03-implementation-conventions.md](./03-implementation-conventions.md) | Writing migrations and models |
| [02-domain-model-summary.md](./02-domain-model-summary.md) | What entities mean |
| [01-booking-commercial-profiles-and-fi-emission.md](./01-booking-commercial-profiles-and-fi-emission.md) | What to emit per profile |
| [scenarios/](./scenarios/) | Acceptance criteria |
