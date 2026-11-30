---
notion_page_id: 3f5db6aa-17a8-814e-a5f6-e4b109757ad6
---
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