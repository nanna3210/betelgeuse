---
notion_page_id: 3f5db6aa-17a8-81d2-b935-e389734307ed
---
# Splitwise-like system — Low-Level Design (LLD)

Nice — this is a great real-world design problem. I’ll give a focused LLD that covers:

- core domain model (entities & DB schema)
    
- key use-cases: add friend, create group, create expense (multiple split strategies)
    
- balance sheet design & how balances are computed/updated
    
- APIs and sequence flows
    
- recommended design patterns and why (with short code sketches for the important ones)
    
- consistency, concurrency, and scaling notes
    

I’ll aim for practical, ready-to-implement guidance (Spring Boot + JPA flavor), plus pattern explanations.

---

# 1 — High-level ideas & constraints

- Users can add friends (mutual link) and group people.
    
- Expenses have a _payer_, a set of _participants_, and a _split strategy_ (equal, exact, percent, shares).
    
- After adding an expense, the system must reflect who owes whom. We keep a per-user **balance sheet** and also store ledger-style transactions for audit.
    
- We want extensibility for new split strategies — use **Strategy Pattern**.
    
- We want clean creation of complex `Expense` objects — use **Builder / Factory**.
    
- We want persistence via repositories (Spring Data JPA) and atomic updates — use DB transactions.
    

---

# 2 — Core domain entities (classes) — conceptual

```
User
  id, name, email, phone, createdAt

Friendship
  id, userId, friendId, status, createdAt

Group
  id, name, ownerId, createdAt

GroupMember
  id, groupId, userId, role, joinedAt

Expense
  id, groupId (nullable), payerId, totalAmount, description, currency, createdAt, splitStrategyType

ExpenseShare (or ExpenseSplit)
  id, expenseId, userId, amount (what this user owes), paidAmount (if partial), note

Transaction (LedgerEntry)
  id, expenseId, fromUserId, toUserId, amount, createdAt

UserBalance (optional denormalized)
  id, userId, currency, netBalance // positive = user is owed money, negative = user owes
```

Notes:

- `ExpenseShare.amount` equals the share assigned to that participant (positive number).
    
- `Transaction` is a double-entry record: if Alice pays and Bob owes ₹100, create `Transaction(from=Bob, to=Alice, amount=100)`. Summing transactions gives pairwise balances.
    
- `UserBalance` is denormalized to speed lookups (cash balance across all others), but can be derived from transactions.
    

---

# 3 — DB table schema (simplified)

**users**

- id (UUID PK)
    
- name
    
- email (unique)
    
- phone
    
- created_at
    

**friendships**

- id
    
- user_id (FK users)
    
- friend_id (FK users)
    
- status (REQUESTED/ACCEPTED)
    
- created_at
    

**groups**

- id
    
- name
    
- owner_id
    
- created_at
    

**group_members**

- id
    
- group_id
    
- user_id
    
- role
    
- joined_at
    

**expenses**

- id
    
- group_id (nullable)
    
- payer_id
    
- total_amount (decimal)
    
- currency
    
- description
    
- split_strategy (ENUM: EQUAL, EXACT, PERCENT, SHARE)
    
- created_at
    

**expense_splits**

- id
    
- expense_id
    
- user_id
    
- amount (decimal) -- share owed by this user
    
- paid_amount (decimal)
    
- note
    

**transactions**

- id
    
- expense_id
    
- from_user_id -- debtor
    
- to_user_id -- creditor (the payer)
    
- amount
    
- created_at
    

**user_balances** (denormalized cache)

- id
    
- user_id
    
- currency
    
- net_balance (decimal) -- positive = user is net creditor
    

---

# 4 — Split strategies (core design) — **Strategy Pattern**

We implement different splitting algorithms with a `SplitStrategy` interface. This keeps expense creation decoupled from split computation and allows adding new strategies later.

```java
public interface SplitStrategy {
    // returns map: userId -> amount they should contribute (non-negative)
    Map<UUID, BigDecimal> split(ExpenseCreationRequest req) throws InvalidSplitException;
}
```

Concrete strategies:

- `EqualSplitStrategy` — splits total equally among participants (optionally excluding payer).
    
- `ExactSplitStrategy` — uses amounts provided by the client; must sum to total.
    
- `PercentSplitStrategy` — uses percentages per user; must sum to 100.
    
- `ShareSplitStrategy` — user shares (e.g., weights): compute proportionally.
    

**Factory**

```java
public class SplitStrategyFactory {
    public static SplitStrategy getStrategy(SplitType type) {
        switch(type) {
            case EQUAL: return new EqualSplitStrategy();
            case EXACT: return new ExactSplitStrategy();
            case PERCENT: return new PercentSplitStrategy();
            case SHARE: return new ShareSplitStrategy();
            default: throw new IllegalArgumentException(...);
        }
    }
}
```

---

# 5 — Creating expense: algorithm & ledger updates

High-level sequence when user creates an expense:

1. Client sends `CreateExpenseRequest`:
    
    - payerId, totalAmount, currency, participants (list), splitType, optional per-user detail (exact/percent/share), groupId (nullable), description.
        
2. Server:
    
    - Validate participants include payer (or allow payer to be included/excluded by UI flag).
        
    - Choose `SplitStrategy` via factory and compute `Map<userId, shareAmount>`.
        
    - Validate `sum(shares) == totalAmount` (account for rounding).
        
    - Persist `Expense` and `ExpenseShare` rows.
        
    - Create `Transaction` ledger entries:
        
        - For each participant `u` ≠ payer: create `Transaction(from = u, to = payer, amount = shareAmount-u)`.
            
        - If participant == payer and share < total, create `Transaction(from = payer, to = payer, amount=0)` — typically skip.
            
    - Update `user_balances` (atomic):
        
        - `payer.net_balance += (total - payer_share)` or more robust: for each transaction, `to.net_balance += amount`, `from.net_balance -= amount`.
            
    - Commit DB transaction.
        
    - Notify affected users (via WS/push/email) — possible Observer pattern.
        

**Important detail:** use a DB transaction so expense, splits, transactions, and balances are consistent.

---

# 6 — Balance sheet computation

There are two useful views:

**A. Pairwise balances (who owes whom)**

- Query `transactions` grouped by (from_user, to_user) and sum amounts. This gives pairwise obligations.
    

SQL:

```sql
SELECT from_user_id, to_user_id, SUM(amount) as owed
FROM transactions
GROUP BY from_user_id, to_user_id;
```

**B. Net per user (how much net they owe/are owed)**

- Use `user_balances` table: a quick read.
    
- Or compute on the fly:
    

```sql
SELECT user_id, SUM( CASE WHEN to_user_id = user_id THEN amount ELSE -amount END ) as net
FROM (
  SELECT to_user_id as user_id, amount FROM transactions
  UNION ALL
  SELECT from_user_id as user_id, -amount FROM transactions
) t
GROUP BY user_id;
```

But cheaper: maintain `user_balances` incrementally during transaction creation.

**Presentation to user:**

- Balance sheet could show pairwise simplified debts (netted): For each user pair A,B, compare sums A→B and B→A and net them so only one direction remains. Frontend typically simplifies.
    

---

# 7 — REST API endpoints (examples)

```
POST /users                 -> create user
POST /users/{id}/friends    -> send/accept friend request
POST /groups                -> create group
POST /groups/{id}/members   -> add members

POST /expenses              -> create expense
GET  /users/{id}/balance    -> returns net balance, and simplified debts (pairwise)
GET  /groups/{groupId}/expenses
GET  /users/{id}/transactions
POST /expenses/{id}/settle  -> mark settlement/record payment between two users
```

**CreateExpenseRequest (JSON)**:

```json
{
  "payerId": "uuid",
  "groupId": "uuid",           // optional
  "totalAmount": 1000.0,
  "currency": "INR",
  "participants": ["id1","id2","id3"],
  "splitType": "PERCENT",
  "splits": [ { "userId":"id1","value":50 }, { "userId":"id2","value":30 }, { "userId":"id3","value":20 } ],
  "description": "Dinner"
}
```

---

# 8 — Code sketches (important classes)

### Expense entity (JPA-style)

```java
@Entity
public class Expense {
    @Id private UUID id;
    private UUID groupId;
    private UUID payerId;
    private BigDecimal totalAmount;
    private String currency;
    private String description;
    @Enumerated(EnumType.STRING) private SplitType splitType;
    private Instant createdAt;
    // getters/setters
}
```

### Transaction (ledger)

```java
@Entity
public class Transaction {
    @Id private UUID id;
    private UUID expenseId;
    private UUID fromUserId;
    private UUID toUserId;
    private BigDecimal amount;
    private Instant createdAt;
}
```

### SplitStrategy example — Equal

```java
public class EqualSplitStrategy implements SplitStrategy {
    @Override
    public Map<UUID, BigDecimal> split(ExpenseCreationRequest req) {
        List<UUID> participants = req.getParticipants();
        int n = participants.size();
        BigDecimal share = req.getTotalAmount().divide(new BigDecimal(n), 2, RoundingMode.HALF_UP);
        // handle rounding remainder by adding to payer or first participants
        Map<UUID, BigDecimal> result = new HashMap<>();
        for(UUID u : participants) result.put(u, share);
        // fix remainder if needed...
        return result;
    }
}
```

---

# 9 — Design patterns used & why

1. **Strategy Pattern** — _for split strategies_
    
    - Each splitting algorithm (equal, exact, percent, shares) is a concrete strategy implementing a `SplitStrategy` interface.
        
    - Why: open for new strategies without changing expense creation code.
        
2. **Factory Pattern** — _to produce the appropriate SplitStrategy_
    
    - Clean encapsulation of mapping enum -> strategy instance.
        
3. **Builder Pattern** — _for constructing complex Expense objects_
    
    - A user may pass many optional fields; builder helps assemble `Expense`.
        
4. **Repository Pattern** (via Spring Data JPA) — _persistence abstraction_
    
    - Clean separation of domain logic and persistence.
        
5. **Observer / Event-driven** — _notifications_
    
    - After expense added, publish an event (e.g., `ExpenseCreatedEvent`) so notification service or websocket producer can notify participants. This decouples business logic from notification side-effects.
        
6. **Ledger (Double-entry bookkeeping)** — not a GOF pattern but a design principle
    
    - Use explicit transactions/ledger entries to keep system auditable and to simplify balance computations.
        
7. **(Optional) Command Pattern** — _for undo/settlement operations_
    
    - To allow undoing an expense or recording settlement and possibly rolling back, a Command encapsulates the action and can be stored for replay/undo.
        

---

# 10 — Sequence flow: Create Expense (step-by-step)

1. Client → `POST /expenses` with payload.
    
2. Controller validates and calls `ExpenseService.createExpense(req)`.
    
3. `ExpenseService`:
    
    - starts DB transaction
        
    - retrieves participants and payer
        
    - chooses `SplitStrategy`, computes per-user shares
        
    - persists `Expense` and `ExpenseSplits`
        
    - for each participant != payer, persist `Transaction(from=participant, to=payer, amount=share)`
        
    - update `user_balances` rows atomically (e.g., `balance += amount` or `balance -= amount`)
        
    - commit transaction
        
    - publish `ExpenseCreatedEvent` to messaging/notification system
        
4. Notification service picks up event and notifies participants (WS/push/email).
    
5. Client receives 201 Created + expense data.
    

---

# 11 — Example: computing user's balance sheet (algorithm)

**To build the balance sheet for user U:**

- Query pairwise sums where U is involved:
    

```sql
-- amounts U owes others
SELECT to_user_id, SUM(amount) as amount_owed_by_U
FROM transactions
WHERE from_user_id = :userId
GROUP BY to_user_id;

-- amounts others owe U
SELECT from_user_id, SUM(amount) as amount_owed_to_U
FROM transactions
WHERE to_user_id = :userId
GROUP BY from_user_id;
```

- For each counterparty, net them: if A owes B ₹200 and B owes A ₹50, net = A owes B ₹150.
    

Return:

- list of {counterpartyId, netAmount, direction} — direction indicates whether user owes or is owed.
    
- total net: sum(outgoing) * -1 + sum(incoming) etc.
    

**If you maintain `user_balances`**, `GET /users/{id}/balance` can return netBalance quickly.

---

# 12 — Concurrency, transactions, and consistency

- All expense creation + ledger + balance update must be done in a **single DB transaction** to keep consistency.
    
- Use **optimistic locking** (version field on `user_balances`) for concurrent updates, or use SQL row-level lock (`SELECT ... FOR UPDATE`) when adjusting balance.
    
- To avoid race conditions in high-throughput systems, consider using **eventual consistency**:
    
    - Write transactions to `transactions` table immediately.
        
    - Publish event to update denormalized `user_balances` asynchronously.
        
    - During the short lag, compute balances from transactions for exact results.
        
- Ensure idempotency for `POST /expenses` (idempotency-key header) to avoid duplicate expense creation.
    

---

# 13 — Scaling & optimization ideas

- Denormalize `user_balances` for fast read; rebuild offline job to correct drift.
    
- Use Redis cache for frequently read balances and invalidate on updates.
    
- Store heavy reads (balance sheet) in pre-aggregated materialized views.
    
- Partition `transactions` table by user or time if it grows huge.
    
- Use message queue for notifications & for async balance recalculation on heavy loads.
    

---

# 14 — Extra: settling debts (simplification)

- When one user pays another directly to settle, record a `Transaction(from=settler, to=settlee, amount=amount)` with a `type=SETTLEMENT`. That reduces net balances.
    
- For automated settlement optimization (minimize transfers), you can run a _greedy settlement algorithm_ on net balances: sort creditors and debtors and match until zeroed — this is outside core LLD but useful for “simplify debts” feature.
    

---

# 15 — Summary (short)

- Use **Strategy** for splitting logic (equal/percent/exact/share).
    
- Use **Expense + ExpenseSplit + Transaction (ledger)** as canonical data model.
    
- Maintain a denormalized `user_balances` for fast lookups, but always have ledger entries as source-of-truth.
    
- Persist expense and ledger entries inside one DB transaction, then notify observers.
    
- Have APIs for creating expenses, getting balances, and settling.
    
- Consider concurrency (locks/optimistic), idempotency, and scaling (caches, MQ, materialized views).
    

---

If you like, I can:

- provide a **detailed code implementation** of `SplitStrategy` classes + `ExpenseService.createExpense(...)` in Spring Boot, or
    
- provide a **sequence diagram** for “create expense” and “compute simplified debts”, or
    
- show the **SQL schema + migrations** (Flyway) and repository interfaces.
    

Which next step would help you most?