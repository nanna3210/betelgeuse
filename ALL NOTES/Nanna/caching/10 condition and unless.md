# `condition` vs `unless` in `@Cacheable`
This is one of the most confusing caching topics because both seem to decide **whether something should be cached**, but they work at completely different times.
---
# First Understand the Flow
When a request comes:
```java
getCustomer(101L);
```
Spring does:
```text
1. Evaluate condition
2. Check cache
3. Execute method (if needed)
4. Evaluate unless
5. Store in cache (if allowed)
```
Notice:
```text
condition -> BEFORE method execution
unless    -> AFTER method execution
```
This is the biggest difference.
---
# `condition`
Suppose a bank application only wants to cache premium customers.
```java
@Cacheable(
        value = "customers",
        condition = "#customerId > 1000"
)
public Customer getCustomer(Long customerId) {
    System.out.println("Fetching from DB");
    return repository.findById(customerId).get();
}
```
---
## Case 1
```java
getCustomer(1500L);
```
Spring checks:
```java
#customerId > 1000
```
Result:
```java
1500 > 1000
```
TRUE
So caching is enabled.
Flow:
```text
Cache Check
     ↓
Not Found
     ↓
Method Executes
     ↓
Result Stored
```
---
## Case 2
```java
getCustomer(500L);
```
Spring checks:
```java
500 > 1000
```
FALSE
Flow:
```text
Condition Failed
      ↓
Skip Cache Completely
      ↓
Method Executes
      ↓
No Cache Storage
```
Every call will hit the database.
---
Think of `condition` as:
> "Should caching even participate in this request?"
---
# Real Banking Example
Imagine:
```text
VIP Customers → Cache
Regular Customers → No Cache
```
Because VIP customer profiles are requested frequently.
```java
@Cacheable(
    value = "customerProfile",
    condition = "#customerType == 'VIP'"
)
```
**What it means in plain English:**

> _"Cache the result in the `customerProfile` cache — **but only if** `customerType` is `'VIP'`. For non-VIP customers, don't touch the cache at all."_
> ## 🔑 Key Rule to Remember
- **`condition` runs BEFORE the method.**
- **`condition = false` → entire cache is skipped** (no lookup, no store).
- **`condition = true` → normal caching behavior** (check cache, then store on miss).
- **No `unless` here** → on a miss, the result **always** gets stored (assuming condition was true).

```mermaid
flowchart TB
    Start["getProfile(101, 'VIP')<br/>called"] --> Cond

    Cond{"<b>condition</b><br/>#customerType == 'VIP'<br/>(BEFORE method)"}

    Cond -->|"FALSE<br/>(e.g. 'REGULAR')"| Skip["🚫 Cache completely bypassed<br/>No lookup, no store"]

    Cond -->|"TRUE<br/>(VIP)"| Check["🔍 Look up key in cache<br/>key = default = SimpleKey(id, type)<br/>OR #customerId if explicit"]

    Check --> Hit{"Cache HIT?"}
    Hit -->|"yes"| Return1["✅ Return cached profile<br/>method NOT executed"]

    Hit -->|"no"| Run["⚙️ Execute method<br/>repository.findProfile(101)"]
    Run --> Store["💾 Store result in cache<br/>(no `unless` → always stored)"]
    Store --> Return2["✅ Return result"]

    Skip --> RunS["⚙️ Execute method anyway<br/>repository.findProfile(id)"]
    RunS --> Return3["✅ Return result<br/>(NOT stored in cache)"]

    style Cond fill:#800000,color:#fff
    style Skip fill:#ffe6e6,stroke:#cc0000
    style RunS fill:#ffe6e6,stroke:#cc0000
    style Store fill:#e6ffe6,stroke:#00aa00
    style Return1 fill:#e6ffe6,stroke:#00aa00
```
# Flow for `@Cacheable(condition = "#customerType == 'VIP'")`

Let me trace this **step by step**, then draw it.

Let's walk through 4 calls:

### Call 1: `getProfile(101, "VIP")` — first time

| Step | What happens |
|---|---|
| `condition` = `"VIP" == "VIP"` | ✅ **true** |
| Cache lookup for key | MISS |
| Method runs | `repository.findProfile(101)` → hits DB |
| Result stored? | ✅ Yes (no `unless` to block it) |
| Returned | Fresh profile |

### Call 2: `getProfile(101, "VIP")` — second time

| Step | What happens |
|---|---|
| `condition` | ✅ true |
| Cache lookup | **HIT** ✅ |
| Method runs? | ❌ No |
| Returned | Cached profile (instant) |

### Call 3: `getProfile(202, "REGULAR")`

| Step | What happens |
|---|---|
| `condition` = `"REGULAR" == "VIP"` | ❌ **false** |
| Cache | **Entirely skipped** — no lookup |
| Method runs | Yes → hits DB |
| Result stored? | ❌ No |
| Returned | Fresh profile |

### Call 4: `getProfile(202, "REGULAR")` — again

| Step | What happens |
|---|---|
| `condition` | ❌ false |
| Cache | Skipped again |
| Method runs | Yes → hits DB **again** 😱 |
| Stored? | ❌ No |

**Important:** non-VIP calls **never benefit from the cache**. Every call goes to the DB. That's the whole point of `condition` — it's a hard on/off switch.

---

## 📊 Quick Trace Table

| Call | `customerType` | condition? | Cache lookup? | Method runs? | Stored? |
|---|---|---|---|---|---|
| `getProfile(101, "VIP")` | VIP | ✅ true | MISS | ✅ yes | ✅ **yes** |
| `getProfile(101, "VIP")` | VIP | ✅ true | **HIT** | ❌ no | — |
| `getProfile(202, "REGULAR")` | REGULAR | ❌ false | 🚫 skipped | ✅ yes | ❌ no |
| `getProfile(202, "REGULAR")` | REGULAR | ❌ false | 🚫 skipped | ✅ yes | ❌ no |

---



Only VIP customers benefit from caching.
---
# `unless`
Now let's look at another problem.
Suppose customer exists:
```java
Customer(101)
```
But sometimes database returns:
```java
null
```
for non-existing customers.
You may not want to cache null values.
---
Example:
```java
@Cacheable(
    value = "customers",
    unless = "#result == null"
)
public Customer getCustomer(Long customerId) {
    System.out.println("Fetching from DB");
    return repository.findById(customerId)
                     .orElse(null);
}
```
---
Call:
```java
getCustomer(999L);
```
Database returns:
```java
null
```
Flow:
```text
Cache Check
     ↓
Not Found
     ↓
Method Executes
     ↓
Result = null
     ↓
unless evaluated
     ↓
Do NOT store in cache
```
---
Next call:
```java
getCustomer(999L);
```
Again:
```text
Cache Miss
Method Executes Again
Database Hit Again
```
Because null was never cached.
---
# Why Can't `condition` Do This?
Look carefully.
```java
condition = "#result == null"
```
Impossible.
Because:
```text
condition runs BEFORE method execution
```
At that time:
```text
result doesn't exist yet
```
Spring hasn't executed the method.
So `condition` can only use:
```java
#customerId
#branchCode
#accountNumber
```
Method parameters.
Not result.
---
# Why `unless` Can Use `#result`
Because:
```text
unless runs AFTER method execution
```
At that moment Spring already knows:
```java
Customer customer = methodResult;
```
Therefore:
```java
#result
```
is available.
---
# Real Example: Loan Eligibility
```java
@Cacheable(
        value = "loanEligibility",
        unless = "#result.equals('REJECTED')"
)
public String checkEligibility(Long customerId) {
    System.out.println("Checking rules...");
    return eligibilityEngine.check(customerId);
}
```
---
Customer 101:
```java
ELIGIBLE
```
Flow:
```text
Method Executes
     ↓
Result = ELIGIBLE
     ↓
unless FALSE
     ↓
Store in Cache
```
---
Customer 102:
```java
REJECTED
```
Flow:
```text
Method Executes
     ↓
Result = REJECTED
     ↓
unless TRUE
     ↓
Don't Cache
```
Reason:
Bank wants rejected applications to be recalculated every time because eligibility may change tomorrow.
---
# Side-by-Side Comparison
|Feature|condition|unless|
|---|---|---|
|Runs Before Method?|✅ Yes|❌ No|
|Runs After Method?|❌ No|✅ Yes|
|Can Use Parameters?|✅ Yes|✅ Yes|
|Can Use `#result`?|❌ No|✅ Yes|
|Controls Cache Participation?|✅ Yes|❌ No|
|Controls Cache Storage?|❌ No|✅ Yes|
---
# Easy Way to Remember
Imagine a security guard and a cashier.
### `condition`
Security guard at the entrance.
```text
Allowed?
```
If NO:
```text
Never enter cache system.
```
---
### `unless`
Cashier at the exit.
```text
Transaction finished.
```
Now decide:
```text
Should we save this result in cache?
```
---
# Interview Question
**Difference between `condition` and `unless` in Spring Cache?**
`condition` is evaluated before method execution and decides whether caching should participate for the current request. `unless` is evaluated after method execution and decides whether the returned result should be stored in cache. Since `unless` runs after execution, it can access `#result`, whereas `condition` cannot.
---
The next important topic is **`@CachePut`**, where the method executes every time but Spring still updates the cache. This is usually where people finally understand the difference between `@Cacheable`, `@CachePut`, and `@CacheEvict`.