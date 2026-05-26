# TravelCORE Domain Model Summary

**Status:** Reference summary  
**Purpose:** Single overview of the domain model, financial spine, commercial profiles, and scenario validation layers.  
**Detail lives in:** [00-travelcore-concept-and-architecture-plan.md](./00-travelcore-concept-and-architecture-plan.md), [01-booking-commercial-profiles-and-fi-emission.md](./01-booking-commercial-profiles-and-fi-emission.md), [scenarios/README.md](./scenarios/README.md).

---

## 1. Product thesis

TravelCORE is an **agency operations and money** system—not a generic CRM, trip planner, or single “trip balance.”

It must answer, at once:

- What was booked and who travels  
- Who owes whom (client, agency, supplier, ARC)  
- Who paid whom and what that payment applied to  
- What remains open, credited, forfeited, or settled  

**Core decision:** Do **not** model a trip as one reservation with payments attached. Model **obligations (Financial Items)**, **cash movement (Payments)**, and **allocation (Applications)** separately.

---

## 2. Three layers (mental model)

```mermaid
flowchart TB
  subgraph structure [Travel structure]
    Trip --> Booking
    Booking --> TravelService
    Booking --> Segment
    Booking --> TravelDocument
    Booking --> SupplierReservation
    PnrRecord --> Booking
  end

  subgraph commercial [Commercial]
    Booking --> Profile[commercial_profile_code]
    Profile --> Emit[FI emission rules]
  end

  subgraph money [Money]
    Emit --> FI[Financial Items]
    FI --> PA[Payment / Stored Value Applications]
    Payment --> PA
    SV[Stored Value] --> SVA[Stored Value Applications]
    PA --> Balances[Calculated balances]
  end

  subgraph recon [Reconciliation]
    SettlementBatch --> SettlementLine
    SettlementLine --> FI
  end

  subgraph lifecycle [Lifecycle]
    Events[Cancellation / Exchange / Manifest change] --> FI
    Events --> VD[Value Disposition]
  end
```

| Layer | Question it answers |
|--------|---------------------|
| **Structure** | What is the trip? What was arranged? |
| **Commercial** | For this sale, how should money flow? |
| **Money** | What is owed, paid, applied, open? |
| **Lifecycle** | What happened on cancel, exchange, or change? |
| **Reconciliation** | How do ARC, Stripe, and supplier files match our records? |

---

## 3. Travel structure entities

| Entity | Role | Not responsible for |
|--------|------|---------------------|
| **Trip** | Customer-facing container: travelers, bookings, payment pool, rollups | Per-supplier commercial contract |
| **TripTraveler** | Who travels | Who pays (that is on Payment) |
| **Booking** | **Commercial unit** — profile, status, supplier, FIs | Being the GDS PNR or hotel confirmation alone |
| **SupplierReservation** | Supplier confirmation number | Money rules |
| **PnrRecord** | GDS/CRS file (locator, snapshot) | Replacing Booking; may link to **many** bookings |
| **TravelService** | What is booked (sailing, stay, rental) | Financial source of truth |
| **Segment** | Transportation leg (air/rail) | Ticket settlement by itself |
| **TravelDocument** | Ticket, EMD, MCO, ADM, ACM, TASF, refund doc | Itinerary display |
| **ItineraryItem** | Customer schedule (derived) | Posting money |

### Two structural patterns

| Pattern | When | Example |
|---------|------|---------|
| **1 PNR → many bookings** | Different money rules per product | Corporate: air + hotel + car + fee |
| **1 confirmation → one booking** | One supplier contract, many travelers | Cruise cabin, per-traveler pricing |

**Rule:** Same money-flow rules → same **Booking**. Different rules → different bookings, even under one PNR.

---

## 4. Parties (simplified MVP)

| Concept | Model |
|---------|--------|
| **Party** | `person`, `organization`, `agency`, `counterparty` (ARC, processor) |
| **Roles** | **Contextual FKs**, not a heavy global `PartyRole` table in MVP |
| Trip client | `Trip.client_party_id` |
| Traveler | `TripTraveler.traveler_party_id` |
| Payer | `Payment.payer_party_id` (may differ from client or traveler) |
| Obligation | `FinancialItem.owing_party_id` / `owed_party_id` |
| Bill-to (split pay) | Optional `bill_to_party_id` on receivables |

**Parties answer “who.”** Remittance and commission come from **commercial profile**.

---

## 5. Commercial profiles

`Booking.commercial_profile_code` + `pricing_lines[]` determine **which Financial Items to emit** and when (`on_confirm`, `on_schedule`, `on_document_issue`, `on_fee_issue`).

| Code | Plain English |
|------|----------------|
| `agency_fee_only` | Service or planning fee only |
| `agency_collect_net` | Agency collects; remits net; commission optional |
| `agency_collect_gross` | Agency collects gross; remits gross; commission separate |
| `markup_resale` | Retail minus net remit (markup often derived) |
| `supplier_collect_commission` | Client pays supplier; agency earns commission |
| `commission_only` | Commission after travel or on statement |
| `deposit_agency_balance_supplier` | Agency deposit; balance paid to supplier direct |
| `plan_to_go` | Fee with later disposition (credit, income, or refund) |
| `arc_agency_collect` | Ticket/EMD: client → agency; agency → ARC |
| `arc_client_card` | Ticket on card via ARC; agency tracks commission only |

**Tier 2+:** **Per-document commercial override** on one air booking (e.g. ticket `arc_client_card`, EMD `arc_agency_collect`).

Full emission tables: [01-booking-commercial-profiles-and-fi-emission.md](./01-booking-commercial-profiles-and-fi-emission.md).

---

## 6. Financial spine

### Financial Item (FI)

The central obligation or value record. Each FI answers:

- Who owes / who is owed  
- Amount and currency  
- Why (`item_type`, source booking, document, or event)  
- What remains open  

**Common types:** `client_receivable`, `traveler_receivable`, `supplier_payable`, `arc_payable`, `commission_receivable`, `refund_payable`, `adjustment`, penalties, and others.

### Payment

Records that money moved between parties. Does **not** change FI amounts by itself.

### PaymentApplication

Links a payment to one or more FIs (full or partial). May include `traveler_party_id`. Prefer **reverse/reapply** over mutating past applications.

### Stored Value and StoredValueApplication

Reusable value: unapplied client credit, future travel credit, residual EMD, plan-to-go credit. Applied to FIs like money but is **not** a Payment.

### Balances (derived only)

```
Open Financial Items
− Payment Applications
− Stored Value Applications
± Adjustments / Reversals
± Value Dispositions
= Client, supplier, ARC, and traveler views
```

- **Client balance (agency):** agency-collected receivables only.  
- **Trip total cost:** may include informational supplier-direct amounts.

### Standard operational flow

```
Booking + commercial profile → emit Financial Items
→ Payment(s)
→ Application(s) to Financial Items
→ (optional) Settlement batch marks items settled
```

### Multi-rail money (corporate air)

One sale may use several rails at once:

| Rail | Example |
|------|---------|
| Client → agency | Stripe (face + markup) |
| Agency → ARC | Corp card clears `arc_payable` |
| Supplier/ARC → agency | Commission |
| Processor | Fee as separate expense |
| Disputes | Chargeback lifecycle on Payment |

**Markup** is in client total, **not** on `arc_payable`.

---

## 7. Lifecycle and value

| Entity | Role |
|--------|------|
| **LifecycleEvent** | Cancel, exchange, manifest change, refund |
| **CancellationEvent / ExchangeEvent** | Typed detail and amounts |
| **ValueDisposition** | Where value went: refund, forfeit, stored value, agency income |
| **Refund** | `refund_payable` (obligation) then refund **payment** (cash) |

**Rules:**

- Do not delete payment or application history.  
- Use reversals, new FIs, and events.  
- Refunds follow **who paid** (application history), not traveler count alone.

---

## 8. Settlement and imports

| Entity | Role |
|--------|------|
| **SettlementBatch** | ARC weekly file, supplier commission import, Stripe payout, card statement |
| **SettlementLine** | One row matched to FI, document, or payment |
| **SettlementException** | Unmatched or amount mismatch → advisor resolution |

Imports **match** existing records; they do not silently overwrite applications. Unmatched lines go to an exception queue.

---

## 9. Internal settlement and accounting (later phases)

| Concern | Direction |
|---------|-----------|
| **Advisor / IC split** | Split **agency income**, not client pass-through |
| **GL export** | Journal lines derived from operational FIs (snapshot export) |
| **Multi-currency** | `currency_code` on FI and payment; explicit FX policy |
| **Tax / fee lines** | `pricing_lines` for reporting; ticket document face may drive ARC in MVP |

---

## 10. Global invariants

1. **Booking** groups one set of commercial money-flow rules only.  
2. **Payments are not obligations** — applications connect them.  
3. **Balances are calculated views**, not primary ledger rows.  
4. **PNR sync** updates structure; money changes on confirm, document issue, or lifecycle events.  
5. **Gross remit:** client payment and supplier remittance are separate application targets.  
6. **Unapplied credit** is **party-scoped** when multiple payers exist.  
7. **`arc_payable`** reflects accountable document face, not client retail total.  
8. **Plan-to-go / cancel:** the same dollars cannot be open receivable, stored value, and recognized income at once.  
9. **Exchange / chargeback:** new events and links; no deleted payments.

---

## 11. Scenario library (validation)

The [scenarios/](./scenarios/) folder exercises the model in **36 numbered cases** plus narrative walkthroughs.

| Layer | Location | Proves |
|-------|----------|--------|
| Walkthroughs | `corporate/`, `leisure/`, `arc-and-payments/` | End-to-end shapes (PNR multi-booking, cruise, ARC+Stripe) |
| Tier 1 (1–10) | [scenarios/tier-1/](./scenarios/tier-1/) | Core profiles and money spine |
| Tier 2 (11–22) | [scenarios/tier-2/](./scenarios/tier-2/) | ARC documents, exchanges, PNR edge cases |
| Tier 3 (23–36) | [scenarios/tier-3/](./scenarios/tier-3/) | Imports, reconciliation, group, GL/FX |

Index and fixture names: [scenarios/README.md](./scenarios/README.md).

---

## 12. Suggested implementation phasing

| Phase | Scope |
|-------|--------|
| **MVP-A** | Trip, party, booking, FI, payment, application; profiles for net, fee, commission hotel, deposits |
| **MVP-B** | ARC document shell, `arc_payable`, manual settlement; mixed MoR per document |
| **Tier 2–3** | Exchanges, ADM/ACM, import matching, exceptions, IC split, GL export |

**Repository:** Rails 8 + PostgreSQL (domain model is framework-agnostic in documentation).

---

## 13. Document map

| Document | Contents |
|----------|----------|
| [00-travelcore-concept-and-architecture-plan.md](./00-travelcore-concept-and-architecture-plan.md) | Full vision, roadmap, conceptual schema |
| [01-booking-commercial-profiles-and-fi-emission.md](./01-booking-commercial-profiles-and-fi-emission.md) | Profile → Financial Item matrix |
| **02-domain-model-summary.md** (this file) | Consolidated overview |
| [03-implementation-conventions.md](./03-implementation-conventions.md) | Rails/DB naming, `agency_id`, money, enums |
| [scenarios/README.md](./scenarios/README.md) | Scenario index and test fixtures |

---

## 14. One-sentence model

**Trips organize travel; bookings with commercial profiles create financial obligations; payments and stored value satisfy those obligations through applications; lifecycle events and settlements explain change and external reconciliation—without collapsing everything into a single trip balance.**
