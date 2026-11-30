# Low-Level Design — Modern Car Rental System

> Scope: backend LLD focusing on core flows (search → reserve → pick-up → modify/extend → return → settle), with RBAC, pricing, inventory, payments, notifications, and ops. Design targets web + mobile clients, multi-city operations, and future add-ons (EVs, telematics).

---

## 1) Functional Requirements (Condensed)
- Search vehicles by location/time, vehicle class, features; real‑time pricing and availability.
- Create/modify/cancel reservations; apply discounts/coupons; choose insurance and add‑ons.
- Pick-up (check-out), return (check‑in), extensions, early returns, no‑shows.
- Payments: pre‑auth at booking; capture at check‑out/return; refunds; invoices.
- User management: customers, agents, admins; KYC/driver’s license validation.
- Fleet operations: vehicle assignment, relocation, maintenance blocks, damage records.
- Notifications: email/SMS/app push; reminders and receipts.
- Audit trails and compliance logs.

Non‑functional: availability first, strong consistency for inventory writes, idempotent APIs, observability, PII protection.

---

## 2) Core Domain Model (UML‑like)

```
+-----------------+        +-------------------+        +-------------------+
|  UserAccount    |1------*|   Reservation     |*------1|    Vehicle        |
|  (id, role, ..) |        |(id, status, ...)  |        |(id, vin, state,..)|
+-----------------+        +-------------------+        +-------------------+
        |1                                        1|           |1
        |                                         |           |
        *                                         *           *
  +------------+                         +---------------+   +----------------+
  | Payment    |                         | RateQuote     |   | Location/Depot |
  | (txns..)   |                         | (price,..)    |   | (id, geo,..)   |
  +------------+                         +---------------+   +----------------+
         |
         *
  +------------------+     +------------------+     +-------------------+
  | Invoice          |     | InsuranceOption  |     | AddOn             |
  | (lines, taxes)   |     | (code, cover..)  |     | (gps, baby seat..) |
  +------------------+     +------------------+     +-------------------+

+-------------------+        +-------------------+        +-------------------+
| AvailabilitySlot  |*------1| VehicleInventory  |1------1| VehicleModel      |
| (date, qty, ..)   |        | (vehicle_id,..)   |        | (make, class,..)  |
+-------------------+        +-------------------+        +-------------------+

+-------------------+
| MaintenanceBlock  |
| (vehicle_id,..)   |
+-------------------+
```

### Key Enums
- `ReservationStatus`: DRAFT, PENDING_PAYMENT, CONFIRMED, CHECKED_OUT, IN_USE, EXTENSION_PENDING, RETURNED, CANCELLED, NO_SHOW.
- `VehicleState`: AVAILABLE, RESERVED, OUT_OF_SERVICE, IN_USE, IN_TRANSFER, CLEANING, MAINTENANCE.
- `PaymentStatus`: INITIATED, AUTHORIZED, CAPTURED, PARTIALLY_CAPTURED, REFUNDED, FAILED.
- `VehicleClass`: ECONOMY, COMPACT, INTERMEDIATE, SUV, LUXURY, VAN, EV.

---

## 3) Relational Schema (DDL‑ish)

```sql
-- Users and Auth
CREATE TABLE user_account (
  id BIGINT PRIMARY KEY,
  email VARCHAR(255) UNIQUE NOT NULL,
  phone VARCHAR(32),
  password_hash VARCHAR(255),
  role VARCHAR(32) NOT NULL, -- CUSTOMER, AGENT, ADMIN
  kyc_status VARCHAR(32) DEFAULT 'PENDING',
  driver_license_no VARCHAR(64),
  created_at TIMESTAMP, updated_at TIMESTAMP
);

-- Vehicle and Fleet
CREATE TABLE vehicle_model (
  id BIGINT PRIMARY KEY,
  make VARCHAR(64), model VARCHAR(64), year INT,
  vehicle_class VARCHAR(32), seats INT, transmission VARCHAR(16), fuel VARCHAR(16)
);

CREATE TABLE location (
  id BIGINT PRIMARY KEY,
  code VARCHAR(16) UNIQUE, name VARCHAR(128),
  latitude DECIMAL(9,6), longitude DECIMAL(9,6), timezone VARCHAR(64)
);

CREATE TABLE vehicle (
  id BIGINT PRIMARY KEY,
  vin VARCHAR(32) UNIQUE, reg_number VARCHAR(32) UNIQUE,
  model_id BIGINT REFERENCES vehicle_model(id),
  current_location_id BIGINT REFERENCES location(id),
  state VARCHAR(32) NOT NULL,
  odometer_km INT, last_service_at TIMESTAMP
);

CREATE TABLE maintenance_block (
  id BIGINT PRIMARY KEY,
  vehicle_id BIGINT REFERENCES vehicle(id),
  reason VARCHAR(128),
  start_ts TIMESTAMP, end_ts TIMESTAMP,
  created_by BIGINT REFERENCES user_account(id)
);

-- Pricing
CREATE TABLE rate_plan (
  id BIGINT PRIMARY KEY,
  name VARCHAR(64), vehicle_class VARCHAR(32),
  base_daily NUMERIC(10,2), base_hourly NUMERIC(10,2),
  mileage_included_km INT, overage_per_km NUMERIC(10,2),
  location_id BIGINT REFERENCES location(id),
  dynamic_pricing JSONB, -- rules/coefficients
  active BOOLEAN DEFAULT TRUE
);

CREATE TABLE coupon (
  code VARCHAR(32) PRIMARY KEY,
  discount_type VARCHAR(16), -- PERCENT, FLAT
  value NUMERIC(10,2), max_discount NUMERIC(10,2),
  valid_from DATE, valid_to DATE,
  min_rental_amount NUMERIC(10,2),
  usage_limit INT, per_user_limit INT
);

-- Inventory/Availability (calendarized)
CREATE TABLE availability_slot (
  id BIGINT PRIMARY KEY,
  vehicle_id BIGINT REFERENCES vehicle(id),
  start_ts TIMESTAMP, end_ts TIMESTAMP,
  status VARCHAR(16) -- FREE, HELD, BOOKED, OOS
);
CREATE INDEX idx_avail_vehicle_time ON availability_slot(vehicle_id, start_ts, end_ts);

-- Reservation & Rental
CREATE TABLE reservation (
  id BIGSERIAL PRIMARY KEY,
  user_id BIGINT REFERENCES user_account(id),
  pickup_location_id BIGINT REFERENCES location(id),
  dropoff_location_id BIGINT REFERENCES location(id),
  start_ts TIMESTAMP, end_ts TIMESTAMP,
  vehicle_class VARCHAR(32), vehicle_id BIGINT REFERENCES vehicle(id),
  status VARCHAR(32),
  coupon_code VARCHAR(32) REFERENCES coupon(code),
  insurance_code VARCHAR(32),
  rate_quote_id BIGINT,
  hold_expires_at TIMESTAMP, -- for soft holds
  created_at TIMESTAMP, updated_at TIMESTAMP
);

CREATE TABLE rate_quote (
  id BIGSERIAL PRIMARY KEY,
  reservation_id BIGINT UNIQUE REFERENCES reservation(id),
  currency CHAR(3),
  base_amount NUMERIC(10,2), taxes NUMERIC(10,2), fees NUMERIC(10,2),
  addons_amount NUMERIC(10,2), insurance_amount NUMERIC(10,2),
  discount_amount NUMERIC(10,2), total_amount NUMERIC(10,2),
  computed_at TIMESTAMP
);

CREATE TABLE rental_contract (
  id BIGSERIAL PRIMARY KEY,
  reservation_id BIGINT UNIQUE REFERENCES reservation(id),
  vehicle_id BIGINT REFERENCES vehicle(id),
  odometer_out INT, fuel_out_percent INT,
  odometer_in INT, fuel_in_percent INT,
  checked_out_at TIMESTAMP, returned_at TIMESTAMP,
  final_amount NUMERIC(10,2), invoice_id BIGINT
);

-- Payments
CREATE TABLE payment_transaction (
  id BIGSERIAL PRIMARY KEY,
  reservation_id BIGINT REFERENCES reservation(id),
  provider VARCHAR(32), intent VARCHAR(16), -- AUTH, CAPTURE, REFUND, VOID
  amount NUMERIC(10,2), currency CHAR(3),
  status VARCHAR(32), provider_ref VARCHAR(128),
  idempotency_key VARCHAR(64), created_at TIMESTAMP
);
CREATE UNIQUE INDEX uq_payment_idempotency ON payment_transaction(idempotency_key);

CREATE TABLE invoice (
  id BIGSERIAL PRIMARY KEY,
  reservation_id BIGINT REFERENCES reservation(id),
  issued_at TIMESTAMP, currency CHAR(3), total NUMERIC(10,2),
  tax_breakdown JSONB, lines JSONB
);

-- Audit/Logs
CREATE TABLE audit_log (
  id BIGSERIAL PRIMARY KEY,
  actor_id BIGINT, entity VARCHAR(64), entity_id BIGINT,
  action VARCHAR(64), payload JSONB, created_at TIMESTAMP
);
```

Indexes: add composite indexes on `(pickup_location_id, start_ts)`, `(vehicle_class, start_ts, end_ts)`, and partial indexes on `availability_slot(status='FREE')` for fast search.

---

## 4) Service Decomposition
- **API Gateway**: routing, authN, rate limiting, API versioning.
- **Auth Service**: JWT/OAuth2, KYC/license verification hooks.
- **Search & Availability Service**: location+time search, calendar resolution; caches hot ranges.
- **Pricing Service**: base + dynamic pricing, coupons, taxes/fees; returns signed `RateQuote` with TTL.
- **Reservation Service**: creates/updates reservations; manages soft holds; enforces idempotency; Sagas.
- **Inventory Service**: vehicle state machine, availability slots, maintenance.
- **Payment Service**: PSP adapters (Stripe/Razorpay/etc.), pre‑auth, capture, refunds; webhook consumer.
- **Rental Ops Service**: check‑out/check‑in flows, condition photos, fuel/odometer capture.
- **Notification Service**: templated emails/SMS/push; retries + DLQ.
- **Reporting/BI**: invoices, utilization, revenue.

Async backbone: Kafka (or Pulsar) topics — `reservation.events`, `payment.events`, `inventory.events`, `notification.events`, `audit.events`. Use Outbox pattern in services.

---

## 5) Key Flows (Sequence Sketches)

### 5.1 Search → Quote → Reserve (Happy Path)
```
Client -> API GW -> SearchSvc: search(location, start_ts, end_ts, class)
SearchSvc -> InventorySvc: availability(candidate vehicles)
InventorySvc -> SearchSvc: free slots
SearchSvc -> PricingSvc: price(request)
PricingSvc -> SearchSvc: RateQuote(TTL=15m, signature)
Client confirms -> API GW -> ReservationSvc: create(reservation, quote_id)
ReservationSvc -> InventorySvc: hold(vehicle_id, window)
InventorySvc -> ReservationSvc: hold_token(expires)
ReservationSvc -> PaymentSvc: auth(amount)
PaymentSvc -> ReservationSvc: status(AUTHORIZED)
ReservationSvc: status=CONFIRMED, emit reservation.created
```

### 5.2 Check‑out (Pick‑up)
```
Agent app -> RentalOps: checkout(reservation_id, photos, odometer_out)
RentalOps -> InventorySvc: set vehicle IN_USE, allocate
RentalOps -> PaymentSvc: capture(partial or security_deposit)
RentalOps -> ReservationSvc: status=CHECKED_OUT
```

### 5.3 Return (Check‑in) & Settlement
```
Agent app -> RentalOps: checkin(res_id, odometer_in, fuel_in)
RentalOps -> PricingSvc: recompute(additional hours/km, damages, late fees)
RentalOps -> PaymentSvc: capture(remaining) / refund(unused)
RentalOps -> InventorySvc: set CLEANING -> AVAILABLE; create maintenance if needed
RentalOps -> InvoiceSvc: issue invoice
```

### 5.4 Cancellation / No‑show
- Before hold expiry: release immediately.
- After confirm: apply policy (free window, partial fee), reverse auth.

---

## 6) Concurrency & Consistency
- **Soft holds** with short TTL to prevent double‑booking during checkout.
- **Optimistic lock** on `availability_slot` and `reservation` (version column). Retry on conflict.
- **Idempotency** keys for `createReservation` and payment intents.
- **Sagas** for cross‑service transactions:
  - Reserve vehicle (hold) → Auth payment → Confirm reservation; compensate by releasing hold/voiding auth on failure.
- **Time‑zoning**: store all timestamps UTC; render in location TZ.

---

## 7) APIs (Representative)

### Public (Customer)
```
GET  /v1/locations?near=lat,lng
GET  /v1/search?pickup=LOC&drop=LOC&start=ISO&end=ISO&class=SUV
POST /v1/quotes   {pickup, drop, start, end, class, addons[], insurance, coupon}
POST /v1/reservations {quoteId, customerId, paymentMethodId}
GET  /v1/reservations/{id}
PATCH /v1/reservations/{id} {end, addons, insurance}
POST /v1/reservations/{id}/cancel
POST /v1/reservations/{id}/extend {newEnd}
```

### Agent/Admin
```
POST /v1/rentals/{reservationId}/checkout {photos[], odoOut, fuelOut}
POST /v1/rentals/{reservationId}/checkin  {photos[], odoIn, fuelIn, damages[]}
POST /v1/vehicles/{id}/maintenance-block {start,end,reason}
PATCH /v1/vehicles/{id}/state {state}
```

### Webhooks (PSP)
```
POST /v1/payments/webhook {event_type, provider_ref, status, amount}
```

Request/response envelopes include `requestId` and `idempotencyKey` headers. Errors: RFC7807 problem+json.

---

## 8) Pricing Logic (Sketch)
```
price = base_rate(days/hours) + location_fee + addons + insurance
      + taxes + surcharge(peak, one-way, young/underage driver)
      - discounts(coupons, loyalty)

Dynamic: multiplier = f(utilization_by_class, booking_window, season, demand_index)
```
Caching: memoize quotes per (class, location, start,end, addons) for TTL 60–120s.

---

## 9) Inventory/Availability Algorithm
1. Normalize window to 15‑min buckets.
2. Exclude vehicles with overlapping `BOOKED/HELD/OOS` slots.
3. Prefer vehicles at pickup location; if none, consider transfers with buffer time.
4. Score candidates (class match, mileage, time since last rental, relocation cost).
5. Atomically create `HELD` slots on chosen vehicle (compare‑and‑swap on version).

---

## 10) State Machines

### Vehicle
```
AVAILABLE -> HELD -> RESERVED -> IN_USE -> CLEANING -> AVAILABLE
AVAILABLE -> MAINTENANCE -> AVAILABLE
```
Guards: hold TTL, reservation.status, maintenance block ranges.

### Reservation
```
DRAFT -> PENDING_PAYMENT -> CONFIRMED -> CHECKED_OUT -> IN_USE -> RETURNED
        -> CANCELLED | NO_SHOW | EXPIRED
```

---

## 11) Sample Classes (Java‑like)

```java
class Reservation {
  Long id; Long userId; Long vehicleId; ReservationStatus status;
  Instant start; Instant end; String vehicleClass; Long pickupLoc; Long dropLoc;
  Money total; String couponCode; String insuranceCode; Instant holdExpiresAt;
  int version; // optimistic lock
}

class AvailabilitySlot {
  Long id; Long vehicleId; Instant start; Instant end; SlotStatus status; int version;
}

class PricingService {
  RateQuote quote(QuoteRequest req) {
    RatePlan plan = planRepo.find(req.vehicleClass, req.location);
    BigDecimal base = computeBase(plan, req.duration());
    BigDecimal dyn = applyDynamic(plan, req.window(), req.utilization());
    BigDecimal addons = sumAddons(req.addons);
    BigDecimal insurance = insuranceCost(req.insurance, req.duration());
    BigDecimal discount = coupons.apply(req.coupon, base);
    BigDecimal feesTaxes = tax.apply(location, base);
    BigDecimal total = base.add(dyn).add(addons).add(insurance).add(feesTaxes).subtract(discount);
    return new RateQuote(total, components, sign(total, ttl));
  }
}

class ReservationService {
  Reservation create(CreateReservationCmd cmd) {
    return saga.execute(() -> {
      HoldToken hold = inventory.hold(cmd.vehicleId, cmd.start, cmd.end);
      PaymentAuth auth = payments.authorize(cmd.quote.total, cmd.paymentMethod, cmd.idemKey);
      Reservation r = repo.save(new Reservation(...CONFIRMED, hold.expiresAt));
      events.publish(new ReservationCreated(r.id));
      return r;
    }, compensate -> {
      payments.voidAuth(compensate.authId);
      inventory.release(compensate.holdToken);
    });
  }
}
```

---

## 12) Security & Compliance
- RBAC via roles + fine‑grained policies (agents restricted to home location).
- Encrypt PII at rest; tokenize card data (via PSP). Do not store raw PAN.
- Audit every state change; immutable append‑only logs.
- GDPR/DPDP: data retention windows; right‑to‑erasure workflows.

---

## 13) Observability & Ops
- Tracing across services (W3C traceparent). Context fields: reservationId, vehicleId.
- Metrics: search latency, quote hit ratio, hold contention, utilization, revenue per vehicle/day, no‑show rate.
- Alerts on availability contention > X%, PSP failure spikes, saga timeout rates.
- Feature flags for pricing rules and policies.

---

## 14) Edge Cases & Policies
- Overlapping holds (resolve by version & retry backoff).
- One‑way rentals: include relocation fees and time; block return location capacity.
- Early return refunds: pro‑rate with min charge; configurable.
- Extensions: require re‑pricing and conflict check; may switch vehicle if customer agrees.
- No‑shows: auto‑cancel after grace; release vehicle; charge fee per policy.
- EVs: battery % thresholds, charging fee, charger availability metadata.

---

## 15) Data Migration & Seeding
- Seed locations, vehicle models, base rate plans.
- Backfill availability slots for next N months; nightly rolling window job.

---

## 16) Scaling Notes
- Read‑heavy search behind Redis cache; write‑through for slot mutations.
- Shard by location/region for inventory and reservations to minimize cross‑region contention.
- Use CQRS: projection tables for fast customer views; event‑sourced audit stream.

---

## 17) Testing Strategy
- Property‑based tests for pricing components.
- Contract tests for PSP adapters and idempotency.
- Concurrency stress tests for availability CAS operations.
- Synthetic journeys across search→reserve→checkout→return with chaos faults.

---

## 18) Minimal ERD (ASCII)
```
USER_ACCOUNT 1---* RESERVATION *---1 VEHICLE 1---1 VEHICLE_MODEL
   |                           |                    |
   |                           *---1 RATE_QUOTE     *---1 LOCATION
   *---* PAYMENT_TRANSACTION

VEHICLE 1---* AVAILABILITY_SLOT
VEHICLE 1---* MAINTENANCE_BLOCK
RESERVATION 1---1 RENTAL_CONTRACT 1---1 INVOICE
```

---

## 19) API Idempotency & Retries (Practical)
- `Idempotency-Key` header required for POST/PATCH; store request hash + response snapshot for 24h.
- PSP webhooks retried with exponential backoff; signature verification; replay protection via event IDs.

---

## 20) Example Postman Payloads

### Create Quote
```json
{
  "pickup": "BLR-T1",
  "drop": "BLR-T1",
  "start": "2025-09-10T09:00:00Z",
  "end": "2025-09-12T18:00:00Z",
  "vehicleClass": "SUV",
  "addons": ["GPS", "BABY_SEAT"],
  "insurance": "FULL_COVER",
  "coupon": "WELCOME10"
}
```

### Create Reservation
```json
{
  "quoteId": 9823412,
  "customerId": 77,
  "paymentMethodId": "pm_1A2B3C",
  "idempotencyKey": "7f1e2b70-..."
}
```

---

## 21) Future Enhancements
- Telematics ingestion (GPS, fuel, battery) to automate check‑in values.
- Loyalty tiers and points.
- Marketplace supply: third‑party fleet onboarding with rev‑share.
- ML price optimization and demand forecasting.

---

**This LLD aims to be implementation‑ready while staying flexible for growth and regional policies.**

