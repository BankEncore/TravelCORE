# Booking Commercial Profiles and Financial Item Emission

## Document Status

**Status:** Draft — companion to [00-travelcore-concept-and-architecture-plan.md](./00-travelcore-concept-and-architecture-plan.md)  
**Purpose:** Define `commercial_profile_code` values and which Financial Items (FIs) each profile emits, including owing and owed parties.  
**Scope:** MVP-oriented; ARC exchanges, residuals, and import automation are out of scope unless noted.

---

## 1. How to Read This Document

### 1.1 Commercial profile vs party

| Concept | Answers |
| :---- | :---- |
| **Party** (`Party`, trip/booking/payment links) | *Who* — client org, traveler, supplier, agency, ARC counterparty |
| **Commercial profile** (`Booking.commercial_profile_code`) | *How money flows* for this booking — not a person |

Financial Items always use **two party FKs** plus `item_type`:

```
FinancialItem
  owing_party_id   → who owes
  owed_party_id    → who is owed
  item_type        → business meaning (client_receivable, supplier_payable, …)
```

### 1.2 Emission notation

| Symbol | Meaning |
| :---- | :---- |
| **●** | FI is created when the emission trigger fires |
| **○** | FI is optional — depends on profile variant or pricing line |
| **—** | FI is not used for this profile |
| **info** | Shown on trip as informational cost only — no agency receivable |

**Party shorthand**

| Shorthand | Resolved to |
| :---- | :---- |
| `client` | `Trip.client_party_id` (person or organization) |
| `agency` | Tenant agency party |
| `supplier` | `Booking.supplier_party_id` |
| `arc` | Agency’s ARC/BSP counterparty party |
| `traveler` | `TripTraveler.traveler_party_id` when allocation applies |

**Amount shorthand**

| Variable | Meaning |
| :---- | :---- |
| `client_price` | Total amount collected from or charged to the client for this booking |
| `supplier_net` | Amount agency remits to supplier (net of commission) |
| `supplier_gross` | Gross amount remitted to supplier before commission retention |
| `commission` | Commission amount agency expects from supplier or ARC |
| `markup` | `client_price − supplier_net` when resale/markup applies |
| `fee` | Standalone agency fee amount |
| `document_amount` | Ticket/EMD/document face value (ARC profiles) |

### 1.3 Standard emission triggers

| Trigger | Typical use |
| :---- | :---- |
| `on_confirm` | Cruise, tour, hotel, car — booking confirmed |
| `on_schedule` | Deposit and final due dates (may emit multiple client receivables) |
| `on_document_issue` | ARC air — ticket or EMD issued |
| `on_fee_issue` | Service fee or plan-to-go fee taken |
| `on_cancel` | Cancellation event — penalties, refunds, reversals (see Section 4) |

---

## 2. Commercial Profile Codes (Summary)

| Code | Label | Primary segment |
| :---- | :---- | :---- |
| `agency_fee_only` | Agency service fee | All |
| `agency_collect_net` | Agency collects; remits net to supplier | Leisure packages, many hotels/tours |
| `agency_collect_gross` | Agency collects gross; remits gross to supplier | Gross hotel/tour remittance |
| `markup_resale` | Agency collects retail; remits net (markup = spread) | Net-rate resale |
| `supplier_collect_commission` | Supplier collects from client; agency earns commission | Hotel/car direct pay |
| `commission_only` | Pay-at-travel / post-stay commission | Car, some hotel |
| `deposit_agency_balance_supplier` | Agency deposit; client pays supplier for balance | Packages |
| `plan_to_go` | Planning fee with disposition rules | Leisure sales |
| `arc_agency_collect` | ARC ticket; agency merchant of record / collects | Corporate air |
| `arc_client_card` | Client card to ARC; agency tracks commission | Corporate air (direct card) |

---

## 3. Profile → Financial Item Emission Matrix

### 3.1 `agency_fee_only`

**When:** Standalone service fee (no supplier remittance).

| Trigger | item_type | Owing | Owed | Amount | Notes |
| :---- | :---- | :---- | :---- | :---- | :---- |
| `on_fee_issue` | `client_receivable` | `client` | `agency` | `fee` | Only obligation |
| — | — | — | — | — | No supplier payable or commission |

**Payments:** Client → agency applies to `client_receivable`.  
**Agency income view:** Satisfied receivable or fee recognized on full application (policy).

---

### 3.2 `agency_collect_net`

**When:** Agency collects client funds and remits **net** to supplier; commission billed separately or on statement.

| Trigger | item_type | Owing | Owed | Amount | Notes |
| :---- | :---- | :---- | :---- | :---- | :---- |
| `on_confirm` or `on_schedule` | `client_receivable` | `client` | `agency` | `client_price` | One line or deposit + final split |
| `on_confirm` | `supplier_payable` | `agency` | `supplier` | `supplier_net` | Agency remittance obligation |
| `on_confirm` | `commission_receivable` | `supplier` | `agency` | `commission` | ○ if commission expected |

**Variant — traveler allocation:** Emit `traveler_receivable` per traveler instead of (or in addition to) trip-level `client_receivable`; same supplier/commission rows at booking level.

**Payments:**

| Flow | Payment | Application target |
| :---- | :---- | :---- |
| Client pays agency | client → agency | `client_receivable` |
| Agency pays supplier | agency → supplier | `supplier_payable` |
| Supplier pays commission | supplier → agency | `commission_receivable` |

---

### 3.3 `agency_collect_gross`

**When:** Agency collects **gross** from client and remits **gross** to supplier; commission is receivable, not retained from remit.

| Trigger | item_type | Owing | Owed | Amount | Notes |
| :---- | :---- | :---- | :---- | :---- | :---- |
| `on_confirm` or `on_schedule` | `client_receivable` | `client` | `agency` | `client_price` (= gross) | Pass-through portion |
| `on_confirm` | `supplier_payable` | `agency` | `supplier` | `supplier_gross` | **Do not** net against client payment in one step |
| `on_confirm` | `commission_receivable` | `supplier` | `agency` | `commission` | Usually `client_price − supplier_net` or stated commission |

**Trip display:** Show **trip total cost** (client_price) separately from **agency client balance** (client_receivable open amount).

**Invariant:** Client payment applications target `client_receivable` only; agency remittance applications target `supplier_payable` only.

---

### 3.4 `markup_resale`

**When:** Agency sells at retail (`client_price`), buys at net (`supplier_net`); markup is spread.

| Trigger | item_type | Owing | Owed | Amount | Notes |
| :---- | :---- | :---- | :---- | :---- | :---- |
| `on_confirm` | `client_receivable` | `client` | `agency` | `client_price` | Retail |
| `on_confirm` | `supplier_payable` | `agency` | `supplier` | `supplier_net` | Net remit |
| ○ `on_confirm` | `markup` or derive | — | — | `markup` | Optional explicit FI; else report `client_price − supplier_net` |

**Optional explicit markup FI (policy):**

| Trigger | item_type | Owing | Owed | Amount |
| :---- | :---- | :---- | :---- | :---- |
| `on_confirm` | `agency_income` or internal `markup` | — | — | `markup` |

**Recommendation for MVP:** Do not emit separate markup FI; derive in reports from receivable − payable.

---

### 3.5 `supplier_collect_commission`

**When:** Client pays supplier directly; agency tracks commission only.

| Trigger | item_type | Owing | Owed | Amount | Notes |
| :---- | :---- | :---- | :---- | :---- | :---- |
| — | `client_receivable` | — | — | — | **Not emitted** |
| `on_confirm` | `commission_receivable` | `supplier` | `agency` | `commission` | Core agency obligation |
| info | — | — | — | `client_price` | Trip **informational** cost (not an FI) |

**Payments:** Supplier → agency → `commission_receivable`.

---

### 3.6 `commission_only`

**When:** Commission recognized after travel or on supplier statement; no agency client collection.

| Trigger | item_type | Owing | Owed | Amount | Notes |
| :---- | :---- | :---- | :---- | :---- | :---- |
| `on_confirm` | `commission_receivable` | `supplier` | `agency` | `commission` | Status may be `expected` until travel |
| info | — | — | — | `client_price` | Optional informational |

Same payment flow as `supplier_collect_commission`; differs in **timing/recognition** flags on commission FI, not in emission shape.

---

### 3.7 `deposit_agency_balance_supplier`

**When:** Agency collects deposit; client pays supplier for remaining balance.

| Trigger | item_type | Owing | Owed | Amount | Notes |
| :---- | :---- | :---- | :---- | :---- |
| `on_schedule` | `client_receivable` | `client` | `agency` | `deposit_amount` | Agency portion only |
| — | `client_receivable` (full) | — | — | — | **Not** emitted for supplier balance |
| ○ `on_confirm` | `commission_receivable` | `supplier` | `agency` | `commission` | On full fare or agency portion — **policy** |
| info | — | — | — | `balance_due_supplier` | Supplier balance informational |

**Policy fork (document on booking):**

| Policy | Commission base |
| :---- | :---- |
| `commission_on_full_fare` | Full trip fare |
| `commission_on_agency_portion` | Deposit / agency-collected portion only |

---

### 3.8 `plan_to_go`

**When:** Planning or plan-to-go fee with later disposition to credit and/or agency income.

**Phase A — fee taken**

| Trigger | item_type | Owing | Owed | Amount |
| :---- | :---- | :---- | :---- | :---- |
| `on_fee_issue` | `client_receivable` | `client` | `agency` | `fee` |

**Phase B — disposition** (on book, expire, or cancel — `LifecycleEvent` / `ValueDisposition`, not a second receivable)

| Disposition | Creates | Notes |
| :---- | :---- | :---- |
| Applied to new booking | `StoredValue` + `stored_value_application` → new `client_receivable` | Do not double-count as paid income |
| Retained by agency | Close receivable via disposition; recognize **agency income** | No duplicate open receivable |
| Refunded | `refund_payable` → refund `payment` | Standard refund spine |

**Invariant:** Same dollars cannot be open `client_receivable`, `stored_value`, and recognized income simultaneously.

---

### 3.9 `arc_agency_collect`

**When:** ARC/BSP air (or EMD); agency collects from client and owes ARC; commission from carrier/ARC.

**Requires:** `TravelDocument` shell (ticket/EMD) for MVP-B; emission tied to `on_document_issue`.

| Trigger | item_type | Owing | Owed | Amount | Notes |
| :---- | :---- | :---- | :---- | :---- | :---- |
| `on_document_issue` | `client_receivable` | `client` | `agency` | `document_amount` | If agency collected |
| `on_document_issue` | `arc_payable` | `agency` | `arc` | `document_amount` | Agency owes ARC/BSP |
| `on_document_issue` | `commission_receivable` | `supplier` or `arc` | `agency` | `commission` | ○ per fare rules |

**Link:** `financial_item.travel_document_id` set for document-tied rows.

**Payments:**

| Flow | Payment | Application |
| :---- | :---- | :---- |
| Client pays agency | client → agency | `client_receivable` |
| Agency pays ARC | agency → arc | `arc_payable` |
| Commission in | supplier/arc → agency | `commission_receivable` |

**Settlement:** `SettlementBatch` (manual MVP) links `arc_payable` / document lines — does not replace payments.

---

### 3.10 `arc_client_card`

**When:** Client card charged through ARC; agency does not hold ticket cash; agency tracks commission (and optionally fee).

| Trigger | item_type | Owing | Owed | Amount | Notes |
| :---- | :---- | :---- | :---- | :---- |
| — | `client_receivable` | — | — | — | **Not emitted** for ticket face |
| `on_document_issue` | `commission_receivable` | `supplier` or `arc` | `agency` | `commission` | Primary agency FI |
| ○ `on_fee_issue` | `client_receivable` | `client` | `agency` | `fee` | Agency service fee only |
| info | — | — | — | `document_amount` | Ticket cost informational |

**Booking attributes:** `merchant_of_record` = `arc` or `client_direct`; `payment_instrument_owner` on payment = `client`.

---

## 4. Cancellation and Reversal Emissions (All Profiles)

Triggered by `CancellationEvent` (not a commercial profile). Offsets vary by active profile.

| Emission | item_type | Owing | Owed | When |
| :---- | :---- | :---- | :---- | :---- |
| Supplier penalty | `supplier_penalty` or `supplier_payable` | `agency` or `client` | `supplier` | Policy: who bears penalty |
| Agency cancel fee | `client_receivable` or `agency_income` | `client` | `agency` | Agency fee charged |
| Refund obligation | `refund_payable` | `agency` | `client` or `payer` | Cash refund due |
| Future credit | `StoredValue` record | — | — | Not a duplicate `client_receivable` |
| Commission reversal | `commission_receivable` (negative) or `adjustment` | `supplier` | `agency` | Reverses open commission |
| ARC impact | `arc_payable` / `adjustment` | varies | varies | Document void/refund — Phase 9+ |

**Rules:** Do not delete prior `PaymentApplication` rows; use reversals and new FIs. Link all rows to `lifecycle_event_id`.

---

## 5. Quick Reference Matrix

Legend: **●** = emit, **○** = optional, **—** = no, **info** = informational only

| Profile code | client_receivable | supplier_payable | arc_payable | commission_receivable | refund_payable (cancel) |
| :---- | :----: | :----: | :----: | :----: | :----: |
| `agency_fee_only` | ● | — | — | — | ○ |
| `agency_collect_net` | ● | ● | — | ○ | ○ |
| `agency_collect_gross` | ● | ● | — | ○ | ○ |
| `markup_resale` | ● | ● | — | ○ | ○ |
| `supplier_collect_commission` | — | — | — | ● | — |
| `commission_only` | — | — | — | ● | — |
| `deposit_agency_balance_supplier` | ● (deposit) | — | — | ○ | ○ |
| `plan_to_go` | ● (fee) | — | — | — | ○ |
| `arc_agency_collect` | ● | — | ● | ○ | ○ |
| `arc_client_card` | ○ (fee only) | — | — | ● | — |

---

## 6. Implementation Notes

### 6.1 Profile selection on booking

```
Booking
  commercial_profile_code    # required once booking is financial
  commercial_profile_variant # optional: e.g. commission_on_full_fare
  pricing_lines[]            # amounts fed into emission
```

### 6.2 Idempotency

Re-running emission for the same trigger must not duplicate FIs. Use `source_type` + `source_id` (booking + trigger + line key) or emit only from `draft` → `confirmed` transition.

### 6.3 MVP build order

1. `agency_fee_only`  
2. `agency_collect_net`  
3. `supplier_collect_commission`  
4. `agency_collect_gross`  
5. `arc_agency_collect` (with document shell)  
6. `plan_to_go`  
7. `deposit_agency_balance_supplier`  
8. `markup_resale`  
9. `commission_only`  
10. `arc_client_card`  

### 6.4 Related documents

- [02-domain-model-summary.md](./02-domain-model-summary.md) — Consolidated domain overview  
- [00-travelcore-concept-and-architecture-plan.md](./00-travelcore-concept-and-architecture-plan.md) — Sections 4–5, 9, 11, 13.2  
- [scenarios/README.md](./scenarios/README.md) — Worked examples that apply these profiles  
- Canonical vocabulary (planned) — Trip, Booking, Financial Item, Payment Application  

---

## 7. Worked Example — `agency_collect_net` (cruise)

| Field | Value |
| :---- | :---- |
| `client_price` | $5,000 |
| `supplier_net` | $4,200 |
| `commission` | $800 |

**On confirm — emitted FIs:**

| item_type | Owing | Owed | Amount |
| :---- | :---- | :---- | :---- |
| `client_receivable` | client | agency | $5,000 |
| `supplier_payable` | agency | supplier | $4,200 |
| `commission_receivable` | supplier | agency | $800 |

**After client pays $5,000 and agency remits $4,200:** client receivable and supplier payable closed; commission receivable open until supplier pays $800.

---

## 8. Worked Example — `arc_agency_collect` (corporate ticket)

| Field | Value |
| :---- | :---- |
| `document_amount` | $1,200 |
| `commission` | $120 |

**On document issue:**

| item_type | Owing | Owed | Amount |
| :---- | :---- | :---- | :---- |
| `client_receivable` | client (org) | agency | $1,200 |
| `arc_payable` | agency | arc | $1,200 |
| `commission_receivable` | supplier/carrier | agency | $120 |

**After client pays $1,200:** apply to `client_receivable`. **After ARC remittance:** apply to `arc_payable`. Commission remains open until received.
