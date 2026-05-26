# TravelCORE Concept and Architecture Plan

## Document Status

**Status:** Draft planning document **Purpose:** Establish the product concept, domain model, financial architecture, MVP scope, phased roadmap, initial data model, and open decisions for TravelCORE. **Companion documents:** TravelCORE Canonical Vocabulary and Domain Language (planned); [02-domain-model-summary.md](./02-domain-model-summary.md); [03-implementation-conventions.md](./03-implementation-conventions.md); [01-booking-commercial-profiles-and-fi-emission.md](./01-booking-commercial-profiles-and-fi-emission.md); [scenarios/README.md](./scenarios/README.md) (worked examples)

---

# 1\. Product Purpose

## 1.1 Product Summary

TravelCORE is a travel-agency operations and financial workflow system designed to manage the full lifecycle of client trips, bookings, travel services, documents, payments, settlements, credits, cancellations, exchanges, and agency income.

TravelCORE is not merely a trip planner, booking tracker, CRM, or accounting ledger. It is a domain-specific operational system for travel agencies that need to understand both:

1. **What was arranged for the traveler**, and  
2. **How money, value, documents, commissions, credits, refunds, and obligations flow through the agency.**

The system must support common travel-agency scenarios such as:

* agency-collected supplier bookings,  
* supplier-direct bookings,  
* commission-only hotel/car bookings,  
* partial deposit and pay-at-travel bookings,  
* ARC/BSP air ticketing,  
* agency service fees,  
* planning or plan-to-go fees,  
* supplier commission statements,  
* ARC/BSP settlements,  
* client payments and refunds,  
* stored value and future travel credits,  
* cancellations,  
* exchanges,  
* rebookings,  
* adjustments,  
* commission reversals,  
* agency-card reimbursement cases,  
* markups and net-rate resale,  
* group and traveler-level allocations.

## 1.2 Core Product Problem

Travel agencies do not only need to know the total price of a trip. They need to know:

* what the client owes the agency,  
* what the client owes directly to suppliers,  
* what the agency owes suppliers,  
* what the agency owes ARC/BSP,  
* what suppliers, carriers, ARC/BSP, or consolidators owe the agency,  
* what the agency earned,  
* what has actually been paid,  
* how payments were applied,  
* what remains unapplied,  
* what credits or stored value exist,  
* what refunds are due,  
* what value was forfeited, retained, credited, or rebooked,  
* and how external settlements reconcile underlying financial items.

Most generic booking systems, CRMs, and accounting systems do not model this domain well because they tend to collapse these into one or two concepts: reservation, payment, and balance.

TravelCORE should explicitly separate these concerns.

## 1.3 Product Mission

TravelCORE’s mission is to give travel agencies a clear, auditable, operational view of:

```
What was booked,
who is traveling,
who owes whom,
who paid whom,
how money was applied,
what remains open,
what value exists for future use,
and how bookings changed over time.
```

## 1.4 Design Philosophy

TravelCORE should be built around these principles:

1. **Trips organize travel.** Trips are customer-facing containers for travelers, bookings, itinerary, documents, payments, credits, balances, and lifecycle events.  
     
2. **Bookings define commercial behavior.** A booking is the system’s commercial unit. It describes what was sold or arranged and how the money should flow.  
     
3. **Reservations are supplier-facing.** A supplier reservation, confirmation, or PNR is not the same as the system booking.  
     
4. **Financial Items represent money obligations and value.** Charges, receivables, payables, fees, commissions, penalties, refunds, credits, and adjustments are modeled as Financial Items.  
     
5. **Payments are money movement only.** A payment records that money moved. It does not, by itself, explain what was paid.  
     
6. **Payment Applications explain use of money.** Applications allocate payments to Financial Items.  
     
7. **Balances are calculated views.** Balances should be derived from Financial Items, Payment Applications, Stored Value Applications, Adjustments, Reversals, and Value Dispositions.  
     
8. **Settlements reconcile groups of items.** ARC/BSP settlements, supplier statements, processor deposits, and card batches group many underlying financial items.  
     
9. **Stored Value is first-class.** Future travel credits, residual EMDs/MCOs, agency-held credits, gift certificates, and plan-to-go value must be tracked as reusable value, not loose notes.  
     
10. **Cancellations and exchanges are financial events.** They should create value dispositions, refunds, penalties, fees, credits, and document relationships rather than simply changing a booking status.

---

# 2\. Core Domain Language

TravelCORE uses a controlled vocabulary to avoid ambiguity.

## 2.1 Canonical Grammar

```
Trips contain Bookings.
Bookings describe commercial travel arrangements.
Bookings may include Travel Services, Itinerary Items, Segments, Travel Documents, and Financial Items.
Financial Items represent charges, receivables, payables, commissions, fees, refunds, penalties, credits, adjustments, or stored value.
Payments record actual money movement.
Payment Applications allocate Payments to Financial Items.
Settlements reconcile groups of Financial Items.
Cancellations, Exchanges, Refunds, and Rebookings create Events.
Events may create Value Dispositions.
Stored Value may be applied to future Financial Items.
```

## 2.2 Core Terms

| Term | Meaning |
| :---- | :---- |
| **Trip** | Customer-facing container for travelers, bookings, itinerary, documents, financial items, payments, credits, balances, and lifecycle events. |
| **Traveler** | Person receiving travel services. |
| **Passenger** | Traveler in an air/rail/ticketing context. |
| **Booking** | TravelCORE’s commercial unit with operational and financial behavior. |
| **Reservation** | Supplier-facing reservation or confirmation associated with a booking. |
| **PNR / Booking File** | GDS/CRS record, especially for air/rail. |
| **Travel Service** | Booked service such as hotel, cruise, car, tour, insurance, transfer, or activity. |
| **Itinerary Item** | Customer-facing schedule item shown on an itinerary. |
| **Segment** | Transportation leg, especially air or rail. |
| **Travel Document** | Ticket, EMD, MCO, refund document, service fee document, or similar travel document. |
| **Accountable Document** | Settlement-bearing ARC/BSP or similar document. |
| **Financial Item** | Generic trackable monetary amount. |
| **Payment** | Actual money movement from one party to another. |
| **Payment Application** | Allocation of a payment to one or more financial items. |
| **Settlement** | Reconciliation of multiple financial items through ARC/BSP, supplier, processor, or similar channel. |
| **Stored Value** | Value retained for future use instead of refunded or recognized immediately. |
| **Value Disposition** | Explanation of how paid or credited value was refunded, retained, forfeited, converted to credit, or applied elsewhere. |

## 2.3 Vocabulary Rules

### Rule 1: Use Booking as the system commercial unit

Use **Booking** for TravelCORE’s internal commercial object.

Do not use **Reservation** as the primary internal booking object.

### Rule 2: Use Reservation for supplier-facing records

Use **Reservation** for supplier confirmations, supplier booking references, and supplier reservation records.

### Rule 3: Use PNR / Booking File for GDS records

Use **PNR** or **Booking File** for records in systems such as Amadeus, Sabre, Travelport/Galileo, or other CRS/GDS systems.

### Rule 4: Avoid Component as a primary domain term

Use more precise terms:

* Travel Service,  
* Itinerary Item,  
* Segment,  
* Travel Document,  
* Financial Item,  
* Settlement Line.

### Rule 5: Use Financial Item for money objects

Financial Item is the canonical abstraction for monetary obligations, income, credits, refunds, penalties, and adjustments.

### Rule 6: Use Balance only as a calculated view

Balance should not be the primary financial source record.

### Rule 7: Use directional financial language

Prefer:

* Client Receivable,  
* Supplier Payable,  
* Supplier Receivable,  
* ARC Payable,  
* ARC Receivable,  
* Refund Payable,  
* Commission Receivable.

Avoid vague terms like supplier balance, ARC balance, or trip credit without context.

---

# 3\. Travel Structure Model

## 3.1 Conceptual Structure

```
Trip
├── Travelers
├── Bookings
│   ├── Supplier Reservations / Confirmations
│   ├── PNRs / Booking Files
│   ├── Travel Services
│   ├── Itinerary Items
│   ├── Segments
│   ├── Travel Documents
│   └── Financial Items
├── Payments
├── Payment Applications
├── Stored Value
├── Settlement References
├── Lifecycle Events
└── Calculated Balances
```

## 3.2 Trip

A Trip is the customer-facing container.

It should aggregate:

* client and traveler information,  
* bookings,  
* travel services,  
* itinerary items,  
* segments,  
* supplier reservations,  
* PNRs or booking files,  
* travel documents,  
* financial items,  
* payments,  
* payment applications,  
* credits and stored value,  
* settlements,  
* cancellations,  
* exchanges,  
* refunds,  
* rebookings,  
* adjustments,  
* balances.

A trip should not be reduced to a single total, balance, or reservation list. It is the operational summary of all travel and financial activity.

## 3.3 Booking

A Booking is the minimum commercial and financial unit.

A booking should define:

* booking category,  
* booking channel,  
* supplier or carrier,  
* client collection party,  
* remittance responsibility,  
* commission handling,  
* payment instrument owner,  
* merchant of record,  
* settlement channel,  
* allocation basis,  
* lifecycle status.

Examples of booking categories:

* supplier booking,  
* ARC/BSP air booking,  
* rail booking,  
* cruise booking,  
* hotel booking,  
* car booking,  
* tour booking,  
* insurance booking,  
* transfer booking,  
* service-fee booking,  
* plan-to-go fee booking,  
* commission-only booking,  
* net-rate resale booking,  
* adjustment booking.

## 3.4 Supplier Reservation / Confirmation

A supplier reservation is an external supplier record associated with a booking.

Examples:

* cruise line confirmation number,  
* hotel confirmation number,  
* car rental confirmation,  
* supplier portal reference,  
* insurance policy number,  
* tour operator booking number.

A booking may have one or more supplier confirmations.

## 3.5 PNR / Booking File

A PNR or Booking File is a GDS/CRS record.

It may contain:

* passengers,  
* segments,  
* ticketing information,  
* service information,  
* remarks,  
* form of payment,  
* ticketing deadlines,  
* supplier/carrier references.

A PNR is not the same as a TravelCORE booking. It is an external system record that may support one or more bookings.

## 3.6 Travel Services

Travel Services describe what is booked or arranged.

Examples:

* hotel stay,  
* cruise sailing,  
* car rental,  
* tour,  
* transfer,  
* travel insurance,  
* visa/passport assistance,  
* dining reservation,  
* theme park ticket,  
* excursion,  
* concierge service.

Travel services may or may not carry their own pricing. Some travel services are descriptive only, especially when a supplier provides package-level pricing.

## 3.7 Itinerary Items

Itinerary Items are customer-facing schedule entries.

They may be generated from:

* travel services,  
* segments,  
* supplier reservations,  
* travel documents,  
* manual itinerary notes,  
* booking milestones.

The itinerary should not be the financial source of truth.

## 3.8 Segments

Segments describe transportation legs.

For air and rail, segments may also connect to ticket coupons.

Canonical rule:

```
Segments describe transportation.
Documents describe commercial entitlement and settlement.
Coupons link documents to segments.
```

Example:

```
Booking: Air Booking
├── Segments
│   ├── DTW → ORD
│   └── ORD → LHR
└── Travel Document: Ticket
    ├── Coupon 1 → DTW → ORD
    └── Coupon 2 → ORD → LHR
```

## 3.9 Travel Documents

Travel Documents represent ticketing, service entitlement, refund, adjustment, or settlement-bearing records.

Examples:

* ticket,  
* EMD,  
* MCO,  
* refund document,  
* TASF / ARC Pay document,  
* ADM,  
* ACM,  
* supplier document,  
* agency service document.

ARC/BSP documents may require special tracking as Accountable Documents.

---

# 4\. Financial Model

## 4.1 Core Financial Principle

TravelCORE should not model travel money as a single booking balance.

Instead, it should model:

```
Financial Items
minus Payment Applications
minus Stored Value Applications
plus/minus Adjustments
plus/minus Reversals
plus/minus Value Dispositions
= Calculated Balances
```

## 4.2 Financial Item

A Financial Item is the central money abstraction.

It represents any trackable amount, including:

* client charge,  
* client receivable,  
* supplier payable,  
* supplier receivable,  
* ARC payable,  
* ARC receivable,  
* commission receivable,  
* agency income,  
* markup,  
* service fee,  
* supplier penalty,  
* refund payable,  
* stored value,  
* adjustment,  
* write-off,  
* waiver,  
* commission reversal,  
* agency-card reimbursement.

## 4.3 Financial Item Dimensions

Each Financial Item should answer:

| Question | Example |
| :---- | :---- |
| Who owes? | Client, agency, supplier, ARC, carrier, processor |
| Who is owed? | Agency, supplier, client, ARC, carrier |
| How much? | Amount and currency |
| Why? | Booking, document, service fee, cancellation, exchange, settlement, adjustment |
| When due? | Deposit date, final payment date, after travel, settlement date |
| What source created it? | Booking, travel document, cancellation event, exchange event, settlement line |
| What remains open? | Original amount less applications, credits, reversals, dispositions |
| What status? | Open, partially applied, paid, settled, reversed, voided, adjusted |

## 4.4 Financial Item Types

| Type | Description |
| :---- | :---- |
| Client Receivable | Amount client owes agency. |
| Traveler Receivable | Amount allocated to a specific traveler. |
| Supplier Payable | Amount agency owes supplier. |
| Supplier Receivable | Amount supplier owes agency. |
| ARC Payable | Amount agency owes ARC/BSP. |
| ARC Receivable | Amount ARC/BSP/carrier owes agency. |
| Commission Receivable | Commission owed to agency. |
| Agency Income | Commission, markup, fee, retained income. |
| Refund Payable | Amount owed back to client/payer. |
| Stored Value | Future usable value. |
| Penalty | Supplier/carrier-imposed penalty. |
| Adjustment | Correction, waiver, write-off, ADM, ACM, recall. |

## 4.5 Client Balance

Client Balance answers:

```
What does the client owe the agency?
```

It should include agency-collected items only, such as:

* deposits collected by agency,  
* final payments collected by agency,  
* service fees,  
* planning fees,  
* agency-card reimbursement,  
* cancellation fees,  
* client-paid markups,  
* agency-collected supplier payments.

It should not include amounts the client pays directly to a supplier unless shown separately as informational trip cost.

## 4.6 Traveler Allocation Balance

Traveler Allocation Balance answers:

```
How much of the trip belongs to each traveler?
```

This is useful when:

* travelers pay separately,  
* fares differ by traveler,  
* group members have individual deposits,  
* one traveler has unique ticket costs,  
* payment responsibility differs from travel participation,  
* a family or group wants individual balance views.

Allocation methods may include:

* supplier-provided traveler pricing,  
* even split,  
* percentage split,  
* fixed amount,  
* manual allocation,  
* document-level allocation,  
* service-level allocation.

## 4.7 Supplier / ARC Balance

Supplier and ARC/BSP balances should be directional.

Use:

* Supplier Payable,  
* Supplier Receivable,  
* ARC Payable,  
* ARC Receivable.

Examples:

```
Agency owes supplier net cruise remit.
Agency owes supplier gross tour remit.
Supplier owes agency commission.
Supplier owes agency refund.
Agency owes ARC cash-ticket settlement.
ARC owes agency commission or ACM.
```

## 4.8 Agency Income

Agency Income answers:

```
What did the agency earn or expect to earn?
```

Examples:

* retained commission,  
* commission receivable,  
* service fee,  
* plan-to-go retained fee,  
* cancellation fee,  
* markup,  
* override commission,  
* ticketing fee,  
* change fee,  
* adjustment income.

Agency income should not be confused with client payments. A client payment may include supplier pass-through money, taxes, fees, deposits, and agency income in the same transaction.

---

# 5\. Payment / Application Model

## 5.1 Core Principle

A payment records that money moved.

A payment application records what that money was applied to.

This separation is mandatory because one payment may apply to multiple bookings, documents, fees, credits, travelers, or settlement items.

## 5.2 Payment

A Payment should record:

* payer,  
* payee,  
* amount,  
* currency,  
* payment method,  
* payment date,  
* status,  
* reference number,  
* merchant of record,  
* payment instrument owner,  
* processor or bank reference,  
* memo/source notes.

Examples:

* client pays agency,  
* agency pays supplier,  
* supplier pays commission to agency,  
* agency refunds client,  
* ARC drafts agency bank account,  
* ARC remits net credit to agency,  
* processor deposits net funds,  
* agency pays corporate card issuer.

## 5.3 Payment Application

A Payment Application links a payment to one or more Financial Items.

Example:

```
Payment: Client pays agency $2,000
Applications:
- $800 to Cruise Booking deposit
- $950 to ARC Ticket reimbursement
- $150 to Agency Service Fee
- $100 to Unapplied Client Credit
```

Payment applications should support:

* full application,  
* partial application,  
* unapplied amount,  
* reallocation,  
* reversal,  
* voiding,  
* settlement application,  
* traveler-specific application,  
* document-specific application.

## 5.4 Unapplied Payments

TravelCORE must support unapplied and partially applied payments.

Examples:

* client pays deposit before bookings are finalized,  
* overpayment,  
* payment received before allocation is known,  
* group organizer pays bulk amount before traveler allocation,  
* supplier pays bulk commission statement before line reconciliation.

Unapplied value should become an Unapplied Client Credit or similar stored/application-ready value, depending on workflow.

## 5.5 Split Tender and Third-Party Payers

The payment model should support:

* multiple payment methods for one booking,  
* one payment across multiple bookings,  
* multiple travelers paying separately,  
* parent/employer/group host as payer,  
* agency corporate card funding,  
* gift certificate application,  
* stored value application,  
* supplier direct payment information.

The system should not assume payer equals traveler or client.

## 5.6 Payment Lifecycle Statuses

Suggested payment statuses:

* draft,  
* pending,  
* authorized,  
* captured,  
* posted,  
* settled,  
* failed,  
* voided,  
* reversed,  
* disputed,  
* chargeback\_open,  
* chargeback\_won,  
* chargeback\_lost.

MVP does not need all statuses, but the model should not prevent them.

---

# 6\. Settlement Model

## 6.1 Core Principle

A settlement reconciles multiple financial items together.

Settlement is not always the same as payment. A settlement may create a net payment, a net receivable, a net payable, an adjustment, or no immediate money movement.

## 6.2 Settlement Batch

A Settlement Batch groups related settlement lines.

Examples:

* weekly ARC settlement,  
* BSP settlement period,  
* supplier commission statement,  
* supplier invoice/remittance statement,  
* card processor deposit batch,  
* ACH processor batch,  
* agency corporate card statement,  
* consolidator statement.

## 6.3 Settlement Line

A Settlement Line is an item inside a settlement batch.

A settlement line may link to:

* Financial Item,  
* Booking,  
* Travel Document,  
* Accountable Document,  
* Payment,  
* Payment Application,  
* Adjustment,  
* Commission Receivable,  
* Refund Payable,  
* Stored Value,  
* Processor Fee.

## 6.4 ARC/BSP Settlement

ARC/BSP settlement should be treated as an aggregation layer over accountable documents.

ARC/BSP settlement may include:

* cash tickets,  
* credit card tickets,  
* agency-card tickets,  
* client-card tickets,  
* EMDs,  
* MCOs,  
* refund documents,  
* partial refunds,  
* TASF / ARC Pay items,  
* ADMs,  
* ACMs,  
* recall commission statements,  
* debit adjustments,  
* credit adjustments.

A weekly settlement may result in:

* agency payable to ARC/BSP,  
* ARC/BSP receivable to agency,  
* net zero settlement,  
* commission receivable,  
* adjustment,  
* reversal,  
* refund workflow.

## 6.5 Supplier Statement Settlement

Supplier statements may cover many bookings and commissions.

A supplier statement may include:

* commission due,  
* commission paid,  
* commission short-paid,  
* commission overpaid,  
* commission reversal,  
* protected commission,  
* supplier refund,  
* supplier adjustment,  
* supplier penalty,  
* bulk payment.

Supplier commission payments should apply to commission receivable financial items through payment applications.

## 6.6 Processor Deposits

Processor deposits reconcile gross client payments, refunds, processor fees, reserves, chargebacks, and net bank deposits.

The system should preserve:

* gross payment amount,  
* processor fee,  
* refund amount,  
* chargeback amount,  
* net deposit amount,  
* batch reference.

Processor fees should be tracked separately from client payments.

## 6.7 Agency Corporate Card Settlement

When the agency uses its own card to pay a supplier, carrier, ARC/card channel, or platform, TravelCORE must separately track:

* supplier/carrier/ARC paid by agency card,  
* client reimbursement owed to agency,  
* agency card liability,  
* commission receivable, if applicable,  
* card statement settlement,  
* reimbursement payment from client.

This is not the same as a client-card direct payment.

---

# 7\. Credits and Stored-Value Model

## 7.1 Core Principle

Stored Value is value retained for future use instead of being immediately refunded or recognized as final income.

Stored Value must be tracked as a first-class object because it may later be applied, partially used, expired, forfeited, refunded, exchanged, transferred, or restricted.

## 7.2 Stored Value Types

Examples:

* Future Travel Credit,  
* residual EMD,  
* residual MCO,  
* supplier voucher,  
* agency gift certificate,  
* agency-held credit,  
* plan-to-go applicable balance,  
* unapplied client credit,  
* promotional credit,  
* supplier goodwill credit.

## 7.3 Stored Value Attributes

Stored Value should track:

* owner party,  
* issuer party,  
* source event,  
* source booking,  
* source document,  
* original amount,  
* remaining amount,  
* currency,  
* issue date,  
* expiration date,  
* restrictions,  
* transferability,  
* refundable flag,  
* status,  
* applications,  
* notes/source reference.

## 7.4 Stored Value Applications

A Stored Value Application records the use of stored value against a Financial Item.

Examples:

* future travel credit applied to new booking,  
* residual EMD applied to new ticket,  
* agency-held credit applied to service fee,  
* gift certificate applied to trip deposit,  
* plan-to-go value applied to cruise booking.

Stored Value Application is similar to Payment Application, but it applies reusable value rather than new money movement.

## 7.5 Plan-to-Go Fee Handling

A Plan-to-Go Fee may behave as:

* immediate agency income,  
* refundable fee,  
* nonrefundable fee,  
* agency-held retainer,  
* conditional credit,  
* partially applicable value,  
* fully applicable value,  
* expired value,  
* retained value.

TravelCORE should not treat a plan-to-go fee as both agency income and booking payment at the same time.

It needs a value disposition.

Example:

```
Plan-to-go fee paid: $500
Disposition:
- $300 applied to cruise booking
- $200 retained as agency income
```

---

# 8\. Cancellation and Exchange Model

## 8.1 Core Principle

Cancellations and exchanges are financial lifecycle events.

They should not be treated as simple status changes.

A cancellation or exchange may create:

* supplier penalty,  
* carrier penalty,  
* agency cancellation fee,  
* refund payable,  
* stored value,  
* future travel credit,  
* residual EMD/MCO,  
* forfeiture,  
* add collect,  
* commission reversal,  
* protected commission,  
* new travel document,  
* new booking,  
* payment application reversal,  
* value disposition.

## 8.2 Cancellation Event

A Cancellation Event cancels a booking and explains what happened to existing paid, owed, or credited value.

Suggested fields:

* trip,  
* booking,  
* traveler, optional,  
* cancellation date,  
* cancelled by,  
* original booking value,  
* amount paid to date,  
* supplier penalty,  
* agency cancellation fee,  
* refund amount,  
* future credit amount,  
* forfeited amount,  
* commission impact,  
* supplier/ARC settlement impact,  
* payment applications affected,  
* source notes.

## 8.3 Value Disposition

Value Disposition explains where value went.

Example:

```
Client paid: $3,000
Value Dispositions:
- $750 retained by supplier as penalty
- $150 retained by agency as cancellation fee
- $1,500 converted to future travel credit
- $600 refund payable to client
```

Each value disposition should preserve auditability and avoid mutating or deleting the original payment history.

## 8.4 Refund Event

A Refund Event creates or processes value returned to the client, traveler, payer, cardholder, supplier, or original payment source.

Refund workflow should distinguish:

```
Refund Payable = obligation to return value.
Refund Payment = actual money movement.
```

Refunds may be paid by:

* agency,  
* supplier,  
* carrier,  
* ARC/BSP,  
* payment processor,  
* original merchant of record.

## 8.5 Exchange Event

An Exchange Event transfers value from one travel document, booking, or financial item to another.

Examples:

* even exchange,  
* add collect,  
* refund exchange,  
* residual EMD/MCO issuance,  
* exchange with penalty,  
* exchange with new ticket,  
* document replacement.

## 8.6 Document Exchange

Document Exchange should preserve relationships among:

* original document,  
* new document,  
* old value,  
* new value,  
* penalty/change fee,  
* add collect,  
* refund,  
* residual value,  
* settlement impact.

Example:

```
Original ARC Ticket
└── Exchange Event
    ├── New ARC Ticket
    ├── Add Collect, optional
    ├── Refund, optional
    ├── Residual EMD/MCO, optional
    ├── Penalty / Change Fee, optional
    └── ARC settlement impact
```

## 8.7 Rebooking Event

A Rebooking Event applies prior value to a new booking.

Examples:

* future travel credit applied to new cruise booking,  
* residual EMD applied to new ticket,  
* agency-held credit applied to new trip,  
* supplier credit applied to rebooked tour,  
* cancellation credit moved to replacement booking.

A rebooking event should preserve the link between old value and new booking.

---

# 9\. MVP Scope

## 9.1 MVP Objective

The MVP should prove the core TravelCORE architecture without implementing every edge case.

MVP goal:

```
Trips can contain Bookings.
Bookings can generate Financial Items.
Payments can be applied to Financial Items.
Trips can show accurate client, supplier, and agency income views.
Stored value and cancellations can be represented in basic form.
```

## 9.2 MVP In Scope

| Area | MVP Scope |
| :---- | :---- |
| Parties | Clients, travelers, suppliers, agency, payers/payees. |
| Trips | Create and manage trips. |
| Bookings | Create system-level bookings with financial behavior. |
| Supplier reservations | Store confirmation/reference data. |
| Travel services | Basic descriptive services. |
| Itinerary items | Basic customer-facing itinerary entries. |
| Financial items | Core receivables, payables, fees, commissions, refunds, stored value. |
| Payment applications | Apply payments to one or more financial items. |
| Client payments | Agency-collected payment tracking. |
| Supplier payables | Agency owes supplier net/gross/remittance. |
| Supplier commission receivables | Supplier owes agency commission. |
| Agency fees | Service fee and plan-to-go fee support. |
| Traveler allocations | Basic even/manual allocation. |
| Stored value | Basic agency-held credit / future credit tracking. |
| Cancellations | Basic cancellation event and value disposition. |
| Adjustments | Manual adjustment support. |
| Reports/views | Trip financial summary, client balance, supplier payable, commission receivable. |

## 9.3 MVP Out of Scope

| Area | Reason to Defer |
| :---- | :---- |
| Full ARC/BSP settlement automation | Complex and document-heavy. |
| ARC exchanges / residual EMD/MCO lifecycle | Requires document lifecycle maturity. |
| Full PNR parsing/import | Integration-heavy. |
| Payment processor integration | Can begin manually. |
| Chargebacks/disputes | Later payment lifecycle phase. |
| Multi-currency / FX gain-loss | Schema should prepare, but workflow can defer. |
| Advisor/IC commission splits | Internal settlement phase later. |
| Full group inventory/attrition | Later group-travel phase. |
| Supplier API integrations | Later automation phase. |
| Accounting GL integration | Later financial/accounting phase. |
| Automated commission matching | Later reconciliation phase. |

## 9.4 MVP Success Criteria

MVP is successful when TravelCORE can:

1. Create a trip with travelers.  
2. Add multiple bookings to a trip.  
3. Define whether each booking is agency-collected, supplier-collected, commission-only, pay-at-travel, or fee-based.  
4. Generate financial items from booking financial profiles.  
5. Receive a client payment.  
6. Apply one payment to multiple financial items.  
7. Show unapplied value.  
8. Show client balance due to agency.  
9. Show supplier payables.  
10. Show commission receivables.  
11. Show agency income.  
12. Track a plan-to-go fee disposition.  
13. Track a basic cancellation with refund, penalty, agency fee, or future credit.  
14. Preserve audit history of financial activity.

---

# 10\. Phased Roadmap

## Phase 1 — Foundation and Parties

### Scope

* Party model.  
* Client, traveler, supplier, agency roles.  
* Trip model.  
* Trip travelers.  
* Basic booking shell.  
* Basic supplier directory.  
* Basic user/workspace structure.

### Exit Criteria

Users can create a trip, add travelers, add suppliers, and create basic bookings.

---

## Phase 2 — Booking and Travel Structure

### Scope

* Booking categories.  
* Booking channels.  
* Supplier reservations/confirmations.  
* Travel services.  
* Itinerary items.  
* Segments, basic.  
* Booking status lifecycle.

### Exit Criteria

Users can represent the travel structure of a trip without full financial workflow.

---

## Phase 3 — Financial Item Engine

### Scope

* Financial Item model.  
* Financial item types.  
* Owing party / owed party.  
* Currency and amount handling.  
* Due dates.  
* Source links.  
* Booking financial profile.  
* Financial item generation from booking patterns.

### Exit Criteria

A booking can create multiple financial items such as client receivable, supplier payable, commission receivable, agency fee, and refund payable.

---

## Phase 4 — Payments and Applications

### Scope

* Payment model.  
* Payment Application model.  
* Partial application.  
* Unapplied client credit.  
* Reallocation.  
* Payment reversal/void skeleton.  
* Trip payment ledger.

### Exit Criteria

A single payment can apply to multiple financial items and balances derive correctly.

---

## Phase 5 — Core Money-Flow Patterns

### Scope

Support core booking financial patterns:

* agency collects / remits net,  
* agency collects / remits gross,  
* supplier collects / commission later,  
* pay-at-travel / commission-only,  
* partial deposit plus supplier-collected balance,  
* service fee,  
* plan-to-go fee,  
* markup/net-rate resale.

### Exit Criteria

Most non-ARC travel-agency supplier bookings can be modeled operationally.

---

## Phase 6 — Traveler Allocations and Group Basics

### Scope

* Traveler allocation methods.  
* Per-traveler balance views.  
* Traveler-specific payment applications.  
* Multiple payers.  
* Group/family payment handling basics.

### Exit Criteria

The system can show what each traveler owes, paid, or has allocated.

---

## Phase 7 — Supplier and Commission Tracking

### Scope

* Supplier payable dashboard.  
* Supplier receivable dashboard.  
* Commission receivable lifecycle.  
* Supplier commission statement shell.  
* Supplier commission payment application.  
* Commission adjustment/reversal basics.

### Exit Criteria

The agency can track what it owes suppliers and what suppliers owe the agency.

---

## Phase 8 — Stored Value and Plan-to-Go Disposition

### Scope

* Stored Value model.  
* Stored Value Application model.  
* Future travel credit.  
* Agency-held credit.  
* Plan-to-go fee disposition.  
* Credit expiration/status.  
* Credit balance view.

### Exit Criteria

TravelCORE can track reusable client value and apply it to future financial items.

---

## Phase 9 — Cancellations, Refunds, and Value Dispositions

### Scope

* Cancellation Event.  
* Refund Event.  
* Value Disposition.  
* Supplier penalty.  
* Agency cancellation fee.  
* Refund payable.  
* Future credit from cancellation.  
* Forfeiture.  
* Basic commission reversal/protection handling.

### Exit Criteria

Cancellations can explain what happened to paid or owed value without destroying payment history.

---

## Phase 10 — Settlement Framework

### Scope

* Settlement Batch.  
* Settlement Line.  
* Supplier statements.  
* Processor deposit batches.  
* Manual ARC/BSP batch shell.  
* Payment/financial-item settlement reconciliation.

### Exit Criteria

The system can group and reconcile financial items through settlement batches.

---

## Phase 11 — ARC/BSP Document Foundation

### Scope

* Travel Document model.  
* Accountable Document model behavior.  
* Ticket.  
* Coupon.  
* EMD.  
* MCO.  
* ADM.  
* ACM.  
* TASF / ARC Pay.  
* Basic ARC settlement line references.

### Exit Criteria

ARC/BSP accountable documents can be represented and linked to bookings, segments, financial items, and settlement batches.

---

## Phase 12 — Exchanges, Residuals, and Advanced Document Lifecycle

### Scope

* Exchange Event.  
* Document Exchange.  
* Even exchange.  
* Add collect.  
* Refund exchange.  
* Residual EMD/MCO.  
* Conjunctive tickets.  
* Coupon lifecycle.  
* Document status lifecycle.

### Exit Criteria

TravelCORE can represent real-world ticket exchanges and residual value without losing document history.

---

## Phase 13 — Advanced Reconciliation and Integrations

### Scope

* Supplier commission statement import.  
* ARC/BSP settlement import.  
* Payment processor import.  
* PNR/GDS import.  
* Supplier API integrations.  
* Automated matching.  
* Exception queues.  
* Reconciliation dashboards.

### Exit Criteria

TravelCORE begins moving from manual operational tracking to integrated reconciliation workflows.

---

## Phase 14 — Accounting and Internal Settlement Expansion

### Scope

* Accounting export.  
* GL integration.  
* Revenue recognition rules.  
* Advisor/IC commission split.  
* Agency card reconciliation.  
* Multi-currency/FX handling.  
* Tax and fee reporting.

### Exit Criteria

TravelCORE can feed accounting systems and support internal agency settlement needs.

---

# 11\. Initial Data Model

This section is conceptual. It is not a final schema.

## 11.1 Party and Role Models

```
Party
├── id
├── party_type
├── display_name
├── legal_name
├── status
└── contact information

PartyRole
├── party_id
├── role_type
└── effective status
```

Suggested party types:

* individual,  
* household,  
* organization,  
* supplier,  
* carrier,  
* agency,  
* processor,  
* settlement authority,  
* consolidator.

Suggested roles:

* client,  
* traveler,  
* passenger,  
* payer,  
* payee,  
* supplier,  
* carrier,  
* advisor,  
* agency,  
* merchant\_of\_record,  
* payment\_processor.

## 11.2 Trip Models

```
Trip
├── id
├── client_party_id
├── trip_name
├── status
├── start_date
├── end_date
├── advisor_id
└── notes

TripTraveler
├── id
├── trip_id
├── traveler_party_id
├── traveler_role
├── status
└── notes
```

## 11.3 Booking Models

```
Booking
├── id
├── trip_id
├── supplier_party_id
├── booking_category
├── booking_channel
├── collection_party_type
├── remittance_method
├── commission_handling
├── payment_instrument_owner_type
├── merchant_of_record_type
├── settlement_channel
├── allocation_basis
├── status
├── booked_on
├── travel_start_date
├── travel_end_date
└── notes
```

Suggested booking statuses:

* draft,  
* quoted,  
* planned,  
* confirmed,  
* ticketed,  
* active,  
* completed,  
* cancelled,  
* exchanged,  
* rebooked,  
* voided.

## 11.4 Supplier Reservation / PNR Models

```
SupplierReservation
├── id
├── booking_id
├── supplier_party_id
├── confirmation_number
├── reservation_status
├── booked_at
└── source_reference

PnrRecord
├── id
├── booking_id
├── system_code
├── record_locator
├── booking_file_reference
├── status
└── source_data_reference
```

## 11.5 Travel Service and Itinerary Models

```
TravelService
├── id
├── booking_id
├── service_type
├── supplier_party_id
├── start_date
├── end_date
├── description
├── status
└── supplier_reference

ItineraryItem
├── id
├── trip_id
├── booking_id
├── travel_service_id
├── segment_id
├── item_type
├── starts_at
├── ends_at
├── title
├── description
├── display_order
└── visibility
```

## 11.6 Segment Models

```
Segment
├── id
├── booking_id
├── segment_type
├── carrier_party_id
├── origin_code
├── destination_code
├── departure_at
├── arrival_at
├── service_number
├── status
└── notes
```

## 11.7 Travel Document Models

```
TravelDocument
├── id
├── booking_id
├── traveler_party_id
├── document_type
├── document_number
├── issuing_party_id
├── settlement_channel
├── issue_date
├── status
├── primary_document_id
├── original_document_id
└── notes

DocumentCoupon
├── id
├── travel_document_id
├── segment_id
├── coupon_number
├── status
└── value_amount
```

Suggested document types:

* ticket,  
* conjunctive\_ticket,  
* emd,  
* mco,  
* refund\_document,  
* tasf\_arc\_pay,  
* adm,  
* acm,  
* supplier\_document.

## 11.8 Financial Item Models

```
FinancialItem
├── id
├── trip_id
├── booking_id
├── traveler_party_id nullable
├── travel_service_id nullable
├── travel_document_id nullable
├── source_type
├── source_id
├── item_type
├── owing_party_id
├── owed_party_id
├── amount
├── currency_code
├── due_date
├── status
├── recognition_status
├── settlement_status
└── memo
```

Suggested item types:

* client\_receivable,  
* traveler\_receivable,  
* supplier\_payable,  
* supplier\_receivable,  
* arc\_payable,  
* arc\_receivable,  
* commission\_receivable,  
* agency\_income,  
* service\_fee,  
* markup,  
* refund\_payable,  
* stored\_value,  
* supplier\_penalty,  
* agency\_cancellation\_fee,  
* adjustment,  
* write\_off,  
* waiver.

## 11.9 Payment Models

```
Payment
├── id
├── payer_party_id
├── payee_party_id
├── amount
├── currency_code
├── payment_method
├── payment_date
├── status
├── merchant_of_record_party_id nullable
├── payment_instrument_owner_party_id nullable
├── processor_reference
├── external_reference
└── memo

PaymentApplication
├── id
├── payment_id
├── financial_item_id
├── amount
├── currency_code
├── status
├── applied_at
├── allocation_basis
└── memo
```

## 11.10 Stored Value Models

```
StoredValue
├── id
├── owner_party_id
├── issuer_party_id
├── trip_id nullable
├── booking_id nullable
├── travel_document_id nullable
├── source_type
├── source_id
├── stored_value_type
├── original_amount
├── remaining_amount
├── currency_code
├── issue_date
├── expiration_date
├── status
├── restrictions
└── memo

StoredValueApplication
├── id
├── stored_value_id
├── financial_item_id
├── amount
├── currency_code
├── status
├── applied_at
└── memo
```

## 11.11 Settlement Models

```
SettlementBatch
├── id
├── settlement_type
├── counterparty_id
├── settlement_period_start
├── settlement_period_end
├── settlement_date
├── status
├── external_reference
└── memo

SettlementLine
├── id
├── settlement_batch_id
├── financial_item_id nullable
├── travel_document_id nullable
├── booking_id nullable
├── line_type
├── amount
├── currency_code
├── status
├── external_reference
└── memo
```

## 11.12 Lifecycle Event Models

```
LifecycleEvent
├── id
├── trip_id
├── booking_id nullable
├── event_type
├── event_date
├── actor_id nullable
├── source_reference
└── memo

CancellationEvent
├── id
├── lifecycle_event_id
├── booking_id
├── cancelled_by_type
├── original_value
├── paid_to_date
├── supplier_penalty_amount
├── agency_fee_amount
├── refund_amount
├── future_credit_amount
├── forfeited_amount
└── commission_impact

ExchangeEvent
├── id
├── lifecycle_event_id
├── original_document_id nullable
├── new_document_id nullable
├── exchange_type
├── old_value
├── new_value
├── penalty_amount
├── add_collect_amount
├── refund_amount
├── residual_amount
└── settlement_impact

ValueDisposition
├── id
├── lifecycle_event_id
├── source_type
├── source_id
├── disposition_type
├── amount
├── currency_code
├── target_type nullable
├── target_id nullable
└── memo
```

---

# 12\. Open Decisions

## 12.1 Product and Scope Decisions

| Decision | Options | Recommendation / Note |
| :---- | :---- | :---- |
| Initial target agency type | Leisure, corporate, host agency, IC network, full-service | Start with leisure/full-service agency workflows; leave room for host/IC later. |
| MVP ARC/BSP depth | None, skeleton, manual documents, settlement import | Include document skeleton; defer advanced settlement/exchange. |
| MVP accounting depth | Operational finance only vs GL-ready | Start operational; design for accounting export later. |
| MVP payment processing | Manual entry vs integrated processor | Manual entry first. |
| MVP supplier integrations | Manual only vs supplier APIs | Manual only first. |

## 12.2 Domain Model Decisions

| Decision | Options | Recommendation / Note |
| :---- | :---- | :---- |
| Party model depth | Simple parties vs robust party/role model | Use party/role model early. |
| Booking status vocabulary | Simple vs granular lifecycle | Start simple but lifecycle-ready. |
| Travel Service vs Itinerary Item | One model vs separate models | Keep conceptually separate; implementation can decide later. |
| Segment support in MVP | Air/rail only vs generalized transportation | Start air/rail-friendly, general enough for other transport. |
| Travel Document support | Deferred vs skeleton | Include skeleton early to avoid redesign. |

## 12.3 Financial Decisions

| Decision | Options | Recommendation / Note |
| :---- | :---- | :---- |
| Money storage | Integer cents vs decimal numeric | Prefer decimal numeric with currency for travel precision and FX readiness. |
| Balance storage | Stored mutable balances vs derived | Derive initially; cache/materialize later if needed. |
| Financial Item source | Specific FKs vs polymorphic source | Use source flexibility; keep core direct FKs for trip/booking/document where useful. |
| Agency income timing | Expected, earned, received, recognized | Track lifecycle states; accounting recognition can come later. |
| Processor fees | Net against payment vs separate item | Separate financial item/expense line. |
| Stored value accounting | Liability vs operational credit only | Track operationally first; accounting later. |

## 12.4 Payment and Settlement Decisions

| Decision | Options | Recommendation / Note |
| :---- | :---- | :---- |
| Unapplied payment handling | Payment remainder vs stored value | Represent as unapplied client credit or application-ready value. |
| Reallocation audit | Mutate applications vs reverse/reapply | Prefer reverse/reapply audit trail. |
| Settlement matching | Manual, assisted, automated | Manual first; assisted matching later. |
| Supplier statements | Model in MVP vs defer | Include shell after financial item/payment foundation. |
| ARC/BSP settlement | Manual shell vs import | Manual shell first. |

## 12.5 Cancellation / Credit Decisions

| Decision | Options | Recommendation / Note |
| :---- | :---- | :---- |
| Cancellation modeling | Status only vs event \+ disposition | Event \+ disposition. |
| Stored value ownership | Client, traveler, household, booking | Support owner party and source links. |
| Future credit transferability | Strict supplier rules vs manual | Store restrictions; enforce later. |
| Plan-to-go behavior | Income immediately vs conditional credit | Support policy-driven disposition. |
| Refund payer | Agency vs supplier vs original merchant | Track refund payer/payee separately. |

## 12.6 Technical Architecture Decisions

| Decision | Options | Recommendation / Note |
| :---- | :---- | :---- |
| Framework | Rails, Laravel, Django, other | Open; model is framework-independent. |
| Database | PostgreSQL vs MySQL/MariaDB | PostgreSQL is likely better for financial/domain complexity; decision still open. |
| Multi-tenancy | Single agency vs multi-agency SaaS | Decide early; affects every model. |
| Audit logging | Generic event log vs per-domain events | Use lifecycle/domain events plus audit metadata. |
| Import architecture | Batch imports vs live integrations | Start batch/manual; move to integrations later. |

---

# 13\. Immediate Next Steps

## 13.1 Finalize Vocabulary

Confirm the canonical vocabulary document before schema or UI planning proceeds.

Key terms to lock:

* Trip,  
* Booking,  
* Reservation,  
* PNR / Booking File,  
* Travel Service,  
* Itinerary Item,  
* Segment,  
* Travel Document,  
* Accountable Document,  
* Financial Item,  
* Payment,  
* Payment Application,  
* Settlement,  
* Stored Value,  
* Value Disposition.

## 13.2 Define MVP Booking Patterns

See [01-booking-commercial-profiles-and-fi-emission.md](./01-booking-commercial-profiles-and-fi-emission.md) for `commercial_profile_code` values and Financial Item emission rules.

Select the first booking patterns to implement:

1. Agency collects / remits net.  
2. Agency collects / remits gross.  
3. Supplier collects / commission later.  
4. Pay-at-travel / commission-only.  
5. Partial deposit plus supplier-collected final balance.  
6. Agency service fee.  
7. Plan-to-go fee.  
8. Basic markup/net-rate resale.

## 13.3 Draft MVP Workflow Maps

Worked examples for many flows live in [scenarios/README.md](./scenarios/README.md) (corporate PNR, leisure cruise, ARC/Stripe, tier-1 regression cases).

Create workflow maps for:

* create trip,  
* add booking,  
* generate financial items,  
* receive client payment,  
* apply payment,  
* record supplier remittance,  
* record commission receipt,  
* issue plan-to-go fee,  
* cancel booking and dispose value.

## 13.4 Convert Conceptual Model to Initial Schema

After workflow maps are agreed, convert the conceptual data model into an implementation-ready schema.

## 13.5 Create UI Workspace Plan

Define initial workspaces:

* Trip Workspace,  
* Booking Detail,  
* Financial Summary,  
* Payment Ledger,  
* Supplier/Commission Dashboard,  
* Stored Value View,  
* Cancellation/Disposition Workflow.

---

# 14\. Summary

TravelCORE should be built around a clean separation of travel structure, commercial bookings, financial items, payments, applications, settlements, stored value, and lifecycle events.

The most important architectural decision is to avoid treating a booking as a single balance with attached payments. Instead, TravelCORE should model financial reality through Financial Items, Payment Applications, Stored Value Applications, Settlement Lines, Adjustments, Reversals, and Value Dispositions.

This approach allows the same core model to support supplier bookings, commission-only bookings, pay-at-travel bookings, ARC/BSP documents, agency-card reimbursements, service fees, plan-to-go fees, cancellations, refunds, exchanges, future travel credits, residual documents, supplier statements, and processor deposits without forcing every scenario into a rigid reservation/payment structure.

The recommended MVP should prove the core architecture first:

```
Trip → Booking → Financial Item → Payment → Payment Application → Balance View
```

Once that spine works, TravelCORE can safely expand into stored value, cancellations, settlements, ARC/BSP documents, exchanges, reconciliations, integrations, and accounting support.