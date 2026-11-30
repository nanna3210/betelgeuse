---
notion_page_id: 3f5db6aa-17a8-81a6-9754-f97aa5ab0e02
---

Nice — you want the whole picture: what a **transaction** is, **ACID**, what **distributed transactions** are, types (sync/async, 2PC, Saga, TCC, XA), then a concrete **2PC example** with a **Coordinator**, **Order Service**, **Payment Service**, exception handling and how rollback happens. I’ll explain concepts first, then give a practical Spring-style 2PC example (REST-based coordinator calling participants). I’ll also call out real-world caveats and alternatives (Saga) so you know when **not** to use 2PC.

---

## 1) What is a **transaction**?

A **transaction** is a unit of work that must be executed **completely** or **not at all**. It groups multiple operations so that they behave as a single logical action.

### ACID properties

- **Atomicity** — all operations succeed or none do.
    
- **Consistency** — the system moves from one valid state to another (business rules preserved).
    
- **Isolation** — concurrent transactions don’t interfere; intermediate state shouldn’t be visible.
    
- **Durability** — once committed, changes survive crashes.
    

---

## 2) What is a **distributed transaction**?

A **distributed transaction** spans multiple, independent resources (databases, services) possibly on different machines. Example: creating an order in Order DB **and** deducting money in Payment DB. You want both to commit or both to roll back.

Challenges:

- Network failures
    
- Partial failures (one service OK, another fails)
    
- Coordinating commit/rollback across resource managers
    

---

## 3) Types / Patterns for distributed transactions

Short list with purpose:

1. **2PC (Two-Phase Commit)** — synchronous blocking protocol coordinated by a transaction manager. Strong consistency (atomic commit) but can block and has coordinator single-point issues. Works with XA resource managers or custom implementations.
    
2. **3PC (Three-Phase Commit)** — tries to reduce blocking but more complex.
    
3. **XA (X/Open XA)** — standard protocol for coordinating transactions among multiple resource managers (databases) via a transaction manager. Often used in monoliths/app servers.
    
4. **Saga Pattern** — asynchronous, eventual-consistency, uses **local transactions** + **compensating actions** to undo work if later steps fail. Good for microservices.
    
5. **TCC (Try-Confirm-Cancel)** — each participant implements `try`, `confirm`, `cancel` steps; coordinator triggers them. Provides more control than Saga but more code.
    
6. **Eventual-consistency / Event sourcing** — use events and reconciliation.
    

---

## 4) Asynchronous transactions

- Asynchronous patterns (Saga, event-driven) do **not** block waiting for global commit.
    
- They accept temporary inconsistency, and use compensating actions or compensating transactions to rollback later if needed.
    
- They are usually preferred in distributed microservice environments for resilience & scalability.
    

---

## 5) Two-Phase Commit (2PC) — overview and phases

**Actors**

- **Coordinator** (aka transaction manager)
    
- **Participants** (resource managers: OrderService DB, PaymentService DB)
    

**Phase 1 — Prepare (voting)**:

- Coordinator asks participants: “Can you commit this transaction?” (send `PREPARE` or call `/prepare`).
    
- Each participant tries to perform the local work **but does not finalize commit**. It ensures it can commit (e.g., acquires locks, writes to a durable "prepared" state, writes WAL). Then replies:
    
    - `VOTE_COMMIT` (Yes) or
        
    - `VOTE_ABORT` (No)
        
- If a participant crashes, it may not reply (timeout => treat as abort).
    

**Phase 2 — Commit (decision)**:

- If **all** participants returned `VOTE_COMMIT`, coordinator sends `GLOBAL_COMMIT` to all participants → they commit and release resources.
    
- If **any** participant voted abort (or timed out), coordinator sends `GLOBAL_ABORT` → participants rollback.
    

**Important**: participants must record the prepare decision durably (so after crashes they can complete commit/abort on coordinator’s later instruction). Implementation usually relies on resource managers supporting prepare/commit semantics (XA) or keeping a prepared state.

---

## 6) Practical 2PC Example (Spring-style, simplified)

> **Important**: true 2PC across independent RDBMS requires XA or a transaction manager that supports XA (JTA). The example below is a **learning/demo implementation** that shows the flow using REST calls & DB states. It _simulates_ 2PC semantics by using a `status` column and local DB transactions and assumes participants can hold the “prepared” state. In production use XA or a productized transaction manager.

### Domain model for each participant (OrderService & PaymentService)

Use JPA entities with a `status` for the record being created.

```java
// Shared idea: simple enum
public enum TxStatus { INIT, PREPARED, COMMITTED, ABORTED }
```

#### Order entity (OrderService)

```java
@Entity
public class OrderEntity {
    @Id @GeneratedValue private Long id;
    private Long userId;
    private BigDecimal amount;
    private String product;
    @Enumerated(EnumType.STRING)
    private TxStatus status; // INIT, PREPARED, COMMITTED, ABORTED
    private String txId; // global transaction id
    // getters/setters
}
```

#### Payment record (PaymentService)

```java
@Entity
public class PaymentEntity {
    @Id @GeneratedValue private Long id;
    private Long userId;
    private BigDecimal amount;
    @Enumerated(EnumType.STRING)
    private TxStatus status;
    private String txId;
    // getters/setters
}
```

### Participant API contract

Each participant (OrderService & PaymentService) exposes 3 REST endpoints the Coordinator calls:

- `POST /prepare` — try to make local changes and persist them with `status=PREPARED` but do not commit as final. (In practice you do a local transaction that writes a row with PREPARED, or use XA prepare.)
    
- `POST /commit` — make the prepared changes permanent (`status=COMMITTED`). Release locks if any.
    
- `POST /abort` — rollback or mark prepared changes as aborted (`status=ABORTED`), undo side effects.
    

#### Example controller for OrderService (simplified)

```java
@RestController
@RequestMapping("/order")
public class OrderController {
    @Autowired OrderRepository repo;

    // Prepare: create order in DB with status PREPARED
    @PostMapping("/prepare")
    @Transactional
    public ResponseEntity<?> prepare(@RequestBody PrepareRequest req) {
        // Validate business rules (inventory, etc.)
        OrderEntity o = new OrderEntity();
        o.setUserId(req.getUserId());
        o.setProduct(req.getProduct());
        o.setAmount(req.getAmount());
        o.setTxId(req.getTxId());
        o.setStatus(TxStatus.PREPARED); // durable write — participant promises can commit later
        repo.save(o);
        // persist is committed (local DB commit) — but participant must be able to commit/abort later
        return ResponseEntity.ok(Map.of("vote","commit"));
    }

    @PostMapping("/commit")
    @Transactional
    public ResponseEntity<?> commit(@RequestBody TxIdRequest req) {
        OrderEntity o = repo.findByTxId(req.getTxId()).orElseThrow(...);
        o.setStatus(TxStatus.COMMITTED);
        repo.save(o);
        // do any finalization (notify, reconcile)
        return ResponseEntity.ok("committed");
    }

    @PostMapping("/abort")
    @Transactional
    public ResponseEntity<?> abort(@RequestBody TxIdRequest req) {
        OrderEntity o = repo.findByTxId(req.getTxId()).orElse(null);
        if (o != null) {
            o.setStatus(TxStatus.ABORTED);
            repo.save(o);
        }
        return ResponseEntity.ok("aborted");
    }
}
```

PaymentService has analogous endpoints and logic (reserve/prepare charge, confirm commit to capture money, or abort to release hold).

> Note: In a real payment gateway, prepare might place an authorization hold; commit captures the funds; abort releases the authorization.

### Coordinator Service (2PC controller)

Coordinator orchestrates:

1. Create a global `txId` (UUID).
    
2. Call `/order/prepare` and `/payment/prepare` with `txId`.
    
3. Wait for votes; if all vote commit → call `/commit` on both.
    
4. If any votes abort or timeout → call `/abort` on those that prepared.
    

Simplified Coordinator pseudo-code (Spring RestTemplate or WebClient):

```java
@Service
public class TwoPcCoordinator {
    private WebClient web; // or RestTemplate

    public boolean processOrder(OrderRequest req) {
        String txId = UUID.randomUUID().toString();
        PrepareRequest p = new PrepareRequest(txId, req.getUserId(), req.getAmount(), req.getProduct());

        // 1. PREPARE phase
        Mono<ResponseEntity<Map>> voteOrder = web.post().uri("http://order-service/order/prepare").bodyValue(p).retrieve().toEntity(Map.class);
        Mono<ResponseEntity<Map>> votePayment = web.post().uri("http://payment-service/payment/prepare").bodyValue(p).retrieve().toEntity(Map.class);

        // run both prepares in parallel with timeout
        ResponseEntity<Map> r1 = voteOrder.block(Duration.ofSeconds(5));
        ResponseEntity<Map> r2 = votePayment.block(Duration.ofSeconds(5));

        boolean orderYes = r1 != null && "commit".equals(((Map)r1.getBody()).get("vote"));
        boolean paymentYes = r2 != null && "commit".equals(((Map)r2.getBody()).get("vote"));

        if (orderYes && paymentYes) {
            // 2. COMMIT phase
            web.post().uri("http://order-service/order/commit").bodyValue(new TxIdRequest(txId)).retrieve().bodyToMono(String.class).block();
            web.post().uri("http://payment-service/payment/commit").bodyValue(new TxIdRequest(txId)).retrieve().bodyToMono(String.class).block();
            return true;
        } else {
            // ABORT: tell any prepared participant to abort
            web.post().uri("http://order-service/order/abort").bodyValue(new TxIdRequest(txId)).retrieve().bodyToMono(String.class).block();
            web.post().uri("http://payment-service/payment/abort").bodyValue(new TxIdRequest(txId)).retrieve().bodyToMono(String.class).block();
            return false;
        }
    }
}
```

### Exception handling and rollback flow

- **Prepare failure**: participant returns `VOTE_ABORT` or times out → Coordinator sends `abort` to all participants that had prepared (or to all).
    
- **Commit failure for a participant**: If commit call fails for one participant, Coordinator should retry (participants recorded PREPARED state so they can be committed later). If participant is permanently unavailable, manual reconciliation / recovery required. Because participants wrote durable PREPARED, they can finish later.
    
- **Coordinator crash**: participants in PREPARED wait until coordinator recovers or an administrator decides. This is the blocking problem of 2PC.
    

Example failure scenario:

1. Coordinator issues PREPARE to Order (OK) and Payment (OK).
    
2. Coordinator receives both VOTE_COMMIT → sends COMMIT.
    
3. It sends COMMIT to Order (OK) but fails to reach Payment (network fail).
    
4. Order commits; Payment is still PREPARED. Now, if Payment later recovers and gets the COMMIT from coordinator, the system is fine. If coordinator dies, someone must decide to commit or abort — otherwise Payment remains PREPARED (locks held) — blocking.
    

---

## 7) How rollback happens

- In 2PC rollback is **coordinated**: coordinator issues `GLOBAL_ABORT` and participants roll back prepared changes. Because participants had recorded their PREPARED state durably, they can undo safely upon abort.
    
- In **Saga** (async alternative): rollback is done via **compensating transactions** (explicit code that undoes the effect). Example: if Payment done but later Order fails, Saga will call `refund` API to undo payment. Saga is non-atomic but non-blocking.
    

---

## 8) Full sequence example (order + payment) — happy path

1. Client calls Coordinator `processOrder`.
    
2. Coordinator creates `txId = T1`.
    
3. Coordinator → OrderService `/prepare` with T1 → Order saves row status=PREPARED & returns VOTE_COMMIT.
    
4. Coordinator → PaymentService `/prepare` with T1 → Payment saves payment hold status=PREPARED & returns VOTE_COMMIT.
    
5. Coordinator sees all votes commit → sends `/commit` to both.
    
6. Both commit: Order status=COMMITTED, Payment status=COMMITTED (capture funds).
    
7. Coordinator returns success to client.
    

Failure path where Payment fails on prepare:

1. Order PREPARED, Payment returns VOTE_ABORT (insufficient funds).
    
2. Coordinator sends `/abort` to Order (Order sets status=ABORTED, releases any reserved inventory).
    
3. Return failure to client.
    

---

## 9) Implementation notes & production caveats

- **True 2PC requires XA/JTA** when participants are real DBs; implementing via REST + local updates is simulation and has edge cases.
    
- **2PC is blocking**: participants in PREPARED may hold locks, causing reduced availability.
    
- **Single point of failure**: coordinator failure requires recovery protocols (logs, persistent coordinator state).
    
- **Performance**: 2PC has extra network round-trips; slows system.
    
- **Most microservices teams prefer Saga** (or TCC) for better availability and to avoid blocking.
    
- **For bank/finance** where strict atomicity is essential, use transactional middleware that supports distributed transactions (XA) or design an architecture where a single service owns the critical resource.
    

---

## 10) Alternative: Quick Saga sketch (for contrast)

- Orchestrated Saga: Coordinator calls local `createOrder` (committed locally), then `chargePayment`. If payment fails, coordinator calls `cancelOrder` (compensating action).
    
- Event-based Saga: one service emits `OrderCreated` event, Payment service consumes, etc. Compensating events on failures.
    

---

## 11) Recap & Practical Recommendation

- **Transaction** = atomic unit of work (ACID).
    
- **Distributed transaction** = spans multiple systems — costly and complex.
    
- **2PC** provides atomic commit but is blocking and complex; needs durable prepare state and a transaction manager for reliability.
    
- For modern microservices, prefer **Saga** or **TCC** unless you have strong reasons and infrastructure for 2PC/XA.
    

---

If you want, next I can:

- Provide a **complete runnable Spring Boot project skeleton** (3 modules: coordinator, order, payment) with the REST endpoints shown above (pom, entities, controllers, services), or
    
- Show a **Saga implementation** (orchestration and choreography examples) so you can compare code-level complexity,
    
- Or draw a **sequence diagram** for 2PC happy/failure paths.
    

Which one would you like to see implemented next?