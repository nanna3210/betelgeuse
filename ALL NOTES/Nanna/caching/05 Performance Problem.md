---
notion_page_id: 3f5db6aa-17a8-81af-9850-f9f6965eb1c9
---
Excellent feedback, Nanna.

For **you specifically**, a theory-heavy approach is not optimal because you're a backend developer preparing for real enterprise development and interviews.

From now on, I suggest we learn caching in this format:

---

# Lesson Structure

## 1. Problem Statement

Banking scenario.

Example:

> Customer profile API is taking 2 seconds because every request hits MySQL.

---

## 2. Without Cache (Java Code)

```java
@Service
@RequiredArgsConstructor
public class CustomerService {

    private final CustomerRepository repository;

    public Customer getCustomer(Long customerId) {
        return repository.findById(customerId)
                .orElseThrow();
    }
}
```

Flow:

```text
Request
   ↓
Service
   ↓
MySQL
```

Every request hits DB.

---

## 3. Performance Problem

```text
Request 1 -> DB
Request 2 -> DB
Request 3 -> DB
Request 4 -> DB
```

Same customer.

Same query.

Same result.

Waste of resources.

---

## 4. Apply Cache (Code)

```java
@Service
@RequiredArgsConstructor
public class CustomerService {

    private final CustomerRepository repository;

    @Cacheable(value = "customers", key = "#customerId")
    public Customer getCustomer(Long customerId) {

        System.out.println("Fetching from DB");

        return repository.findById(customerId)
                .orElseThrow();
    }
}
```

---
**Translation:**

> "Before running this method, check if we already have a saved result in the `customers` cache using the given `customerId`. If found, return that saved result instead of executing the method. If not found, execute the method and store the result in the cache for future use."

### Breaking it down

- `@Cacheable`
    
    - Tells Spring to cache the method's result.
- `value = "customers"`
    
    - Use a cache named **customers**.
- `key = "#customerId"`
    
    - Use the method parameter `customerId` as the cache key.
## 5. Runtime Execution

### First Request

```java
customerService.getCustomer(101L);
```

Output:

```text
Fetching from DB
```

Cache Miss.

---

### Second Request

```java
customerService.getCustomer(101L);
```

Output:

```text
(no log)
```

Cache Hit.

Returned from cache.

---

## 6. Internal Spring Flow

```mermaid
flowchart LR

A[Controller]
--> B[Spring Proxy]

B --> C{Cache Exists?}

C -->|Yes| D[Return Cache]

C -->|No| E[Execute Method]

E --> F[DB]

F --> G[Store in Cache]

G --> D
```

---
### A simple analogy

Think of it like:

> "If I've already looked up customer 101 before, don't go back to the database. Just give me the answer I wrote down earlier."

This is one of the most common Spring caching annotations used to reduce database calls and improve performance.

## 7. Interview Question

### How does `@Cacheable` work internally?

Answer:

Spring creates an AOP proxy around the bean.

When the method is invoked:

1. Proxy checks cache.
    
2. If key exists, return cached value.
    
3. If key doesn't exist, execute method.
    
4. Store result in cache.
    
5. Return result.
    

---

## 8. Production Banking Version

```java
@Cacheable(
        value = "customers",
        key = "#customerId",
        unless = "#result == null"
)
public Customer getCustomer(Long customerId) {
    return repository.findById(customerId)
            .orElse(null);
}
```

Avoid caching nulls.
In Spring caching expressions, `#result` is a **special variable** provided by Spring Expression Language (SpEL).
`unless` is a condition that Spring evaluates **after the method executes**.
Your code:

When the method returns:
```java 
Customer customer = ...  

return customer;
```
Spring internally makes that returned value available as:
```java
#result
```



```java 
@Cacheable(  
value = "customers",  
key = "#customerId",  
unless = "#result == null"  
)  
public Customer getCustomer(Long customerId) {  
return repository.findById(customerId)  
.orElse(null);  
}
```
Plain English:
> "Cache the result, unless the returned value is null."
### What happens?
#### First call: Customer exists
``` java 
getCustomer(101)
Returns: Customer{id=101}
Spring checks:
#result == null
Result: false
```
So Spring **stores it in cache**.
---
#### First call: Customer does NOT exist
```
getCustomer(999)
Returns: null
Spring checks: #result == null
Result:true
```
So Spring **does not cache anything**.
---

---
## Common conditions you can use
### 1. Don't cache inactive customers
```java 
unless = "!#result.active"
or
unless = "#result.active == false"
```
Meaning:
> Cache only active customers.
---
### 2. Don't cache VIP customers
```java 
unless = "#result.type == 'VIP'"
```
Meaning:
> Cache everyone except VIPs.
Maybe VIP records change frequently.
---
### 3. Don't cache empty lists
```java 
@Cacheable(  
value = "customers",  
unless = "#result.isEmpty()"  
)  
public List<Customer> getCustomers() {  
...  
}
```
Meaning:
> Cache only when the list contains data.
---
### 4. Don't cache large objects
```java
unless = "#result.orders.size() > 1000"
```
Meaning:
> Skip caching huge results.
---
### 5. Multiple conditions
```java
unless = "#result == null || !#result.active"
```
Meaning:
> Don't cache if customer is null OR inactive.
---
## Difference between `condition` and `unless`
Many developers confuse these.
### `condition`
Checked **before** method execution.
```java
@Cacheable(  
value = "customers",  
key = "#customerId",  
condition = "#customerId > 0"  
)
```
Plain English:
> Only use caching when customerId > 0.
If `customerId <= 0`, Spring skips the cache completely and directly calls the method.
---
### `unless`
Checked **after** method execution.
```java
unless = "#result == null"
```
Plain English:
> Run the method first, then decide whether to save the result in cache.
### Easy way to remember
condition -> Should I use cache?  
↑ before method runs  
unless -> Should I store result?  
↑ after method returns
For your example:
unless = "#result == null"

is a very common pattern because it prevents caching "customer not found" results, allowing a newly created customer to be found immediately on a later request.

---

## 9. Common Mistakes
### Mistake #1
```java
this.getCustomer(101L);
```
inside same class.
Cache won't work.
We'll learn why.

```mermaid
flowchart TB
    subgraph Broken["❌ BROKEN: Self-Invocation (this.getCustomer)"]
        A1[External Caller] -->|calls| P1[Spring Proxy]
        P1 -->|delegates to| T1[Target Bean]
        T1 -->|"this.getCustomer(101L)"| T1
        T1 -.->|"@Cacheable SKIPPED<br/>no cache check, no cache put"| DB1[(Database)]
        T1 -->|result| P1
        P1 -->|result| A1
        C1[Cache] -.->|"never touched"| T1
    end

    subgraph Working["✅ WORKING: External Call Through Proxy"]
        A2[External Caller] -->|calls| P2[Spring Proxy]
        P2 -->|"1. check cache"| C2[Cache]
        C2 -.->|"2a. HIT: return cached"| P2
        P2 -->|"2b. MISS: proceed"| T2[Target Bean]
        T2 -->|executes real method| DB2[(Database)]
        T2 -->|result| P2
        P2 -->|"3. store in cache"| C2
        P2 -->|result| A2
    end

    style Broken fill:#ffe6e6,stroke:#cc0000
    style Working fill:#e6ffe6,stroke:#00aa00
    style C1 fill:#ffcccc
```
---
# The `this.getCustomer(101L)` Mistake — Explained Simply

Let me tell you a **story** first, then show the code.

---

## 🏪 The Story: The Bakery with a Smart Cashier

Imagine a bakery called **Spring Bakery**.

- There's a **cashier** at the counter (this is the **Proxy**).
- There's a **baker** in the back kitchen (this is your **actual class**).
- There's a **fridge** with pre-made cookies (this is the **Cache**).
- There's a **big oven** that takes 30 minutes (this is the **Database**).

### ✅ Normal Customer Flow (Works!)

1. You walk in and ask the **cashier** for a cookie 🍪.
2. The cashier **first checks the fridge**.
3. If a cookie is there → gives it to you instantly. ✅
4. If not → asks the baker to make one, baker uses the big oven (slow).
5. Cashier **puts a copy in the fridge** for next time.

**The cashier is the magic.** Without the cashier, no one checks the fridge.

---

### ❌ The Mistake: The Baker Calls Himself

Now imagine the baker is working in the back, and someone asks him for a **different** cookie.

The baker thinks: *"Let me just get that other cookie myself"* and he goes:

```
this.getCustomer(101L)   // "Hey me, go make a cookie"
```

He **doesn't walk out to the cashier**. He just does it himself.

- ❌ He doesn't check the fridge.
- ❌ He doesn't put anything in the fridge.
- ❌ Every single time → uses the big oven (slow database call).

**The fridge never gets used. The cache is useless.**

---

## 🧠 Now the Technical Version (Same Story)

### The Setup

```java
@Service
public class CustomerService {

    // This is the "baker's signature move"
    // @Cacheable = "Cashier, please check the fridge first!"
    @Cacheable("customers")
    public Customer getCustomer(Long id) {
        System.out.println("🐢 Slow: going to DATABASE for " + id);
        return customerRepo.findById(id).orElseThrow();
    }

    // ❌ THE MISTAKE
    public Customer findCustomer(Long id) {
        return this.getCustomer(id);   // calls itself — skips the cashier!
    }
}
```

### What `this` means

In Java, `this` means **"me, myself, the actual object"**.

When Spring wraps your `CustomerService` with caching magic, it creates **two things**:

| Thing | What it is |
|---|---|
| **Proxy** (the cashier) | A wrapper around your class. Knows how to check the cache. |
| **Target** (the baker) | Your actual class with your actual code. Knows nothing about caching. |

- When **outside code** calls `customerService.getCustomer(101L)` → it talks to the **Proxy** → cache works ✅
- When **your own class** calls `this.getCustomer(101L)` → `this` = the **Target** → cache skipped ❌

---

## 📊 Diagram (Simple Version)

```mermaid
flowchart TB
    subgraph OUTSIDE["🌍 Outside World"]
        User[Your Controller / Test]
    end

    subgraph SPRING["🏪 Spring Bakery"]
        Cashier["🙋 Proxy (Cashier)<br/>Checks the cache"]
        Fridge[("🧊 Cache<br/>(Fridge)")]
        Baker["👨‍🍳 Target (Baker)<br/>Your actual code"]
    end

    DB[("🔥 Database<br/>(Slow Oven)")]

    User -->|"✅ Calls getCustomer()"| Cashier
    Cashier -->|"1. Is it in the fridge?"| Fridge
    Fridge -.->|"HIT → return fast"| Cashier
    Cashier -->|"2. MISS → ask baker"| Baker
    Baker -->|"3. Cooks it (slow)"| DB
    DB --> Baker
    Baker -->|"4. Give to cashier"| Cashier
    Cashier -->|"5. Save a copy in fridge"| Fridge
    Cashier --> User

    Baker -.->|"❌ this.getCustomer()<br/>goes DIRECTLY here<br/>SKIPS cashier + fridge"| Baker

    style Baker fill:#ffe6e6,stroke:#cc0000
    style Cashier fill:#e6ffe6,stroke:#00aa00
    style Fridge fill:#cce5ff
    style DB fill:#ffcccc
```

The **red dotted arrow** is the bug.  
The baker talks to himself, and the cashier + fridge are bypassed.

---

## 🔬 Proof: What You'd See in the Logs

```java
// Called from a test or controller:
customerService.findCustomer(101L);   // first call
customerService.findCustomer(101L);   // second call
customerService.findCustomer(101L);   // third call
```

**Output (broken):**
```
🐢 Slow: going to DATABASE for 101
🐢 Slow: going to DATABASE for 101
🐢 Slow: going to DATABASE for 101
```

😱 The database got hit **every single time**. Cache did nothing.

**If we fix it**, output would be:
```
🐢 Slow: going to DATABASE for 101
   (2nd and 3rd calls return silently — served from cache!)
```

---

## 🛠️ How to Fix It — 3 Easy Options

### Fix #1: Move the cached method to a **separate class** (best)

```java
@Service
public class CustomerCacheService {
    @Cacheable("customers")
    public Customer getCustomer(Long id) { ... }
}

@Service
public class CustomerService {
    @Autowired private CustomerCacheService cacheService;

    public Customer findCustomer(Long id) {
        return cacheService.getCustomer(id);   // ✅ goes through proxy
    }
}
```


```
Controller  →  Service  →  Repository
```

- The controller calls the service method.
- The service method has `@Cacheable`.
- **Nobody calls it from inside the same class.**

In this setup, **caching works perfectly**. No problem at all. 🎉

So the question becomes:

> **"If everything is done properly, when does this bug EVER happen?"**

Fair question. Let me answer it honestly.

---

## 🤔 When Does the `this.` Bug ACTUALLY Happen?

It happens in these **real-world scenarios** — not in the "textbook clean code" case:

#### Scenario 1: You have **two public methods** and one calls the other

```java
@Service
public class OrderService {

    @Cacheable("orders")
    public Order getOrder(Long id) { ... }

    // A different feature you added later
    public Receipt printReceipt(Long id) {
        Order order = this.getOrder(id);   // ❌ BUG! cache skipped
        return buildReceipt(order);
    }
}
```

Someone builds a `printReceipt` feature, reuses `getOrder` — **bug introduced silently**.

---

#### Scenario 2: Refactoring — someone "cleans up" duplicated logic

Original (works fine):

```java
// Controller A
orderService.getOrder(1L);   // ✅ cache works

// Controller B
orderService.getOrder(1L);   // ✅ cache works
```

Later a dev adds a helper inside the same service:

```java
public void processAll(List<Long> ids) {
    for (Long id : ids) {
        Order o = this.getOrder(id);   // ❌ BUG
    }
}
```

---

#### Scenario 3: Scheduled jobs, event listeners, or `@PostConstruct`

```java
@Scheduled(fixedRate = 60000)
public void refreshAll() {
    this.getOrder(1L);   // ❌ called from within the same bean — bug
}
```

---

#### Scenario 4: **`@Transactional` — the SAME bug, MUCH more common** 🔥

This is the big one. Look at this:

```java
@Service
public class AccountService {

    @Transactional
    public void transfer(Long from, Long to, BigDecimal amt) {
        withdraw(from, amt);   // ❌ this.withdraw() — new transaction NOT created
        deposit(to, amt);
    }

    @Transactional(propagation = Propagation.REQUIRES_NEW)
    public void withdraw(Long id, BigDecimal amt) { ... }

    @Transactional(propagation = Propagation.REQUIRES_NEW)
    public void deposit(Long id, BigDecimal amt) { ... }
}
```

You write this **very naturally** — two helpers called from a "main" method.  
But `this.withdraw(...)` skips the proxy → **no new transaction → bug in production**.

This happens **ALL THE TIME** in real projects. It's the #1 Spring interview question.

---

#### Scenario 5: Code review catches it — but only sometimes

The bug is **invisible**. The code compiles. Tests pass (because tests often hit DB anyway). It only shows up under load or in a cache-hit-rate metric.

---

#### 📌 So Your Real Point Is:

> *"In clean code, the bug never happens. Why teach it as a big warning?"*

**Honest answer:** You're right that in the **ideal happy path**, it never happens. But:

1. It happens **accidentally** when code evolves.
2. It's **invisible** — no compiler error, no test failure.
3. It bites **harder with `@Transactional`** than with `@Cacheable`, because transaction bugs = data corruption, not just slow queries.
4. Interviewers **love** asking about it because it separates "used Spring" from "understands Spring".

---

#### 🎯 The Correct Mental Model

Think of it this way:

| Situation | Cache works? |
|---|---|
| Controller → Service (public method with `@Cacheable`) | ✅ Yes — this is your daily life |
| Service A → Service B (public method with `@Cacheable`) | ✅ Yes |
| Service A → **itself** (`this.method()` with `@Cacheable`) | ❌ No — silent bug |
| Service A → its own **private** method | ❌ No — Spring never proxies private methods anyway |


#### Fix #2: Inject the bean into itself

```java
@Service
public class CustomerService {

    @Autowired private CustomerService self;   // inject myself (the proxy)

    @Cacheable("customers")
    public Customer getCustomer(Long id) { ... }

    public Customer findCustomer(Long id) {
        return self.getCustomer(id);   // ✅ uses the proxy
    }
}
```

#### Fix #3: Put `@Cacheable` on the method that's actually called from outside

```java
public Customer findCustomer(Long id) { ... }   // caller hits this

@Cacheable("customers")
public Customer getCustomer(Long id) { ... }
```
→ Just move `@Cacheable` up to `findCustomer` if that's the entry point.

---

#### 🎯 The One-Line Rule to Remember

> **Spring's magic (`@Cacheable`, `@Transactional`, `@Async`) only works when the call comes from OUTSIDE the class. Calling `this.someMethod()` skips the magic.**

**Analogy recap:**  
🗣️ *"If you want a cookie from the fridge, you MUST go through the cashier. Don't bake it yourself."*

---

Would you like me to also explain **`@Transactional`** with the same bakery analogy? It breaks in **exactly the same way** — and it's the #1 interview gotcha.

## Mistake #2

```java
@Cacheable
private Customer getCustomer(Long id)
```

Won't work.

Proxy cannot intercept private methods.
# Why Can't the Spring Proxy Intercept Private Methods?

Great question. The answer comes down to **how Java itself works** — not Spring being lazy.

---

## 🏪 The Bakery Analogy (Continued)

Remember the bakery:

- **Cashier** (Proxy) = the wrapper that checks the fridge
- **Baker** (Target) = your actual class

Now imagine the baker has a **secret recipe** he keeps in his pocket. **Only he can see it.** Nobody else — not even the cashier — can read that pocket note.

- **Public method** = recipe written on the wall. Anyone (including the cashier) can read it and "wrap" it with instructions.
- **Private method** = recipe in the baker's pocket. The cashier **literally cannot see it**. So he can't intercept anything.

That's the whole idea. Now let's see **why** Java makes it this way.

---

## 🔬 The Technical Reason (Simple Version)

Spring uses **two main ways** to create a proxy:

### 1. **JDK Dynamic Proxy** (interface-based)

Spring creates a **new class** that implements the same interface as your bean.

```java
// Your class
public class CustomerServiceImpl implements CustomerService {
    public Customer getCustomer(Long id) { ... }
    private void secret() { ... }
}

// Spring creates something like this:
public class CustomerServiceProxy implements CustomerService {
    private CustomerServiceImpl target;

    public Customer getCustomer(Long id) {
        // check cache, then call target.getCustomer(id)
    }
    // ❌ There is NO way to override secret() —
    //    because it's private, it's not even in the interface!
}
```

**Key point:** A proxy is just **another Java class**. It can only override methods that are **visible to it** — meaning `public` or `protected` methods declared in the interface or superclass.

A `private` method is **not inherited** by the proxy. It's not in the interface. It doesn't exist from the proxy's point of view. **It cannot be overridden. It cannot be intercepted.**

---

### 2. **CGLIB Proxy** (subclass-based)

When your class has **no interface**, Spring uses CGLIB — it creates a **subclass** of your class.

```java
// Your class
public class CustomerService {
    public Customer getCustomer(Long id) { ... }
    private void secret() { ... }
}

// Spring creates:
public class CustomerService$$SpringCGLIB extends CustomerService {
    @Override
    public Customer getCustomer(Long id) {
        // check cache, then super.getCustomer(id)
    }
    // ❌ Cannot override secret() — it's private!
}
```

**Key point:** CGLIB extends your class and overrides methods. But in Java:

> **A `private` method is invisible outside the class where it's declared.**
> **A subclass CANNOT override a `private` method — it can only *hide* it with a new method of the same name (which is a different method entirely).**

So CGLIB **physically cannot** wrap a private method.

---

## 📊 Diagram: Why the Proxy Can't See Private Methods

```mermaid
flowchart TB
    subgraph JAVA["Java Language Rules"]
        Pub["✅ public / protected method<br/>→ visible to subclass & interface"]
        Priv["❌ private method<br/>→ visible ONLY inside its own class"]
    end

    subgraph PROXY["Spring Proxy tries to extend / implement"]
        P1["Can override public method ✅"]
        P2["Cannot override private method ❌"]
    end

    Pub --> P1
    Priv --> P2

    P2 --> Result["Private method runs directly on target<br/>NO interception, NO cache, NO transaction"]

    style Priv fill:#ffe6e6,stroke:#cc0000
    style P2 fill:#ffe6e6,stroke:#cc0000
    style Result fill:#ffcccc
```

---

## 🧪 A Tiny Java Proof

Try this in plain Java — no Spring needed:

```java
class Parent {
    private void secret() {
        System.out.println("Parent secret");
    }
    public void callSecret() {
        secret();   // calls Parent's secret
    }
}

class Child extends Parent {
    // This is NOT an override. It's a NEW method that happens to share a name.
    private void secret() {
        System.out.println("Child secret");
    }
}

public class Demo {
    public static void main(String[] args) {
        new Child().callSecret();
    }
}
```

**Output:**
```
Parent secret
```

😲 The `Child`'s `secret()` was never called. Because **private methods are bound at compile time to their own class** — they cannot be overridden. CGLIB has the same problem.

---

## 🎯 Two Reasons, Summarized

| Reason | Explanation |
|---|---|
| **1. Java visibility** | `private` = invisible outside the class. A proxy is *outside* the class. It literally cannot see the method. |
| **2. Java overriding rules** | Even if it could see it, `private` methods are **not overridable**. So CGLIB / JDK proxies can't wrap them. |

Also worth knowing:
- **JDK Proxy** only works on methods declared in **interfaces** → so **any** method (even public) that's not in the interface won't be proxied.
- **CGLIB Proxy** works on **public and protected** methods of the class → but never `private`, `final`, or `static` methods.
- **`final` methods** → also can't be overridden → same problem as private.
- **`static` methods** → belong to the class, not the object → not proxied.

---

## 🧠 The Deeper Rule

> **A proxy can only intercept what it can REPLACE.**
> 
> To replace a method, the proxy must:
> 1. **See** it (visibility), and
> 2. **Override** it (not private, not final, not static).

Private methods fail rule #1 **and** rule #2. So they're always bypassed.



---

### Mistake #3

Wrong cache key.

```java
@Cacheable("customers")
```

without understanding key generation.



You did **not explicitly mention the key**, but Spring generates it for you.

``` java
@Cacheable("customers")  

public Customer getCustomer(Long id) {  

...  

}
```
When you call:

```
getCustomer(10L);
```

Spring sees:

- Cache name = `"customers"`
- Method arguments = `(10L)`

Since there is **only one argument**, the default `SimpleKeyGenerator` uses that argument itself as the key.

Conceptually:

```java 
customers  

10 -> Customer(...)
```

It's as if Spring internally did:

```java
@Cacheable(value = "customers", key = "#id")
```

even though you didn't write it.

---

### What if there are 2 parameters?

```java
@Cacheable("customers")  

public Customer getCustomer(Long id, String country) {  

}
```
Call:

```java
getCustomer(10L, "US");
```

Now Spring cannot use a single parameter as the key, so it creates:

```java
SimpleKey(10L, "US")
```

Conceptually:
```markdown
customers  

[10, US] -> Customer(...)
```
---

### What if parameter is an object?
```java
@Cacheable("customers")  

public Customer getCustomer(CustomerRequest request) {  

}
```
Then the key becomes the whole object:
request
More precisely, Spring uses that object instance as the key, relying on its `equals()` and `hashCode()` methods.
That's why many teams prefer:

```JAVA
@Cacheable(value = "customers", key = "#request.customerId")
```

so the key is predictable.
Because `key = "customerId"` and `key = "#request.customerId"` mean **two completely different things** in Spring's SpEL (Spring Expression Language).

### `#` means "look at a variable/parameter"

Suppose your method is:

```java
@Cacheable(
    value = "customers",
    key = "#request.customerId"
)
public Customer getCustomer(CustomerRequest request) {
    ...
}
```

Here:

```text
request
   ↓
CustomerRequest object
   ↓
customerId = 101
```

So:

```java
#request.customerId
```

means:

> Take the `request` method parameter and get its `customerId` property.

Result:

```text
101
```

---

### What happens with `"customerId"`?

If you write:

```java
@Cacheable(
    value = "customers",
    key = "customerId"
)
```

Spring interprets `"customerId"` as a **literal SpEL expression/name**, not as "get the customerId field from the request."

You are essentially saying:

> Use the value/expression called `customerId`.

If there isn't such a variable/property available in the SpEL context, it won't work as you intended.

---

## What if `customerId` is directly a method parameter?

Then you can write:

```java
@Cacheable(
    value = "customers",
    key = "#customerId"
)
public Customer getCustomer(Long customerId) {
    ...
}
```

Now:

```text
customerId = 101
```

and:

```java
#customerId
```

produces:

```text
101
```

### Compare

**Parameter is an object:**

```java
getCustomer(CustomerRequest request)
```

Use:

```java
key = "#request.customerId"
```

**Parameter is directly the ID:**

```java
getCustomer(Long customerId)
```

Use:

```java
key = "#customerId"
```

---

### One important distinction

```java
key = "customerId"
```

is **not** the same as:

```java
key = "#customerId"
```

The `#` tells SpEL:


---

### Internally, Spring's default rules are

```
No arguments -> SimpleKey.EMPTY  

One argument -> that argument itself  

Multiple arguments-> SimpleKey(arg1, arg2, ...)
```
So for:

```java
@Cacheable("customers")  

public Customer getCustomer(Long id)
```

the key is indeed:

```
id
```

even though you never explicitly wrote:

```
key = "#id"
```

Spring's default `KeyGenerator` did that automatically for you.

---

## 10. Enterprise Version

Redis Configuration

```java
@Configuration
@EnableCaching
public class CacheConfig {

    @Bean
    public RedisCacheConfiguration redisCacheConfiguration() {

        return RedisCacheConfiguration.defaultCacheConfig()
                .entryTtl(Duration.ofMinutes(10));
    }
}
```

---

## 11. Interview Traps

### Difference between:

```java
@Cacheable
```

and

```java
@CachePut
```

### Why self-invocation doesn't work?

### Why private methods cannot be cached?

### How does Spring generate cache keys?

---

# New Roadmap

Instead of:

```text
Theory
Theory
Theory
```

We'll do:

```text
Problem
↓
Java Code
↓
Execution Flow
↓
Spring Internal Mechanism
↓
Banking Scenario
↓
Interview Questions
↓
Production Version
```

which is much closer to how senior Spring Boot developers learn.

Great question. To understand `@Cacheable`, you need to know that Spring is not doing any magic inside your method. It actually intercepts the method call **before the method executes**.

Consider this code:

```java
@Cacheable(value = "customers", key = "#customerId")
public Customer getCustomer(Long customerId) {

    System.out.println("Fetching from DB");

    return repository.findById(customerId)
            .orElseThrow();
}
```

When Spring starts, it sees the `@Cacheable` annotation and creates a **proxy** around your service bean.

Conceptually, Spring transforms your code into something like:

```java
public Customer getCustomer(Long customerId) {

    String key = "customers::" + customerId;

    Customer cachedCustomer = redis.get(key);

    if(cachedCustomer != null) {
        return cachedCustomer;
    }

    Customer customer = repository.findById(customerId)
                                  .orElseThrow();

    redis.put(key, customer);

    return customer;
}
```

Your actual method is only executed when the cache does not contain the data.

Suppose you call:

```java
getCustomer(101L);
```

Spring first evaluates:

```java
key = "#customerId"
```

which becomes:

```text
101
```

The cache name is:

```text
customers
```

So the final Redis key becomes something like:

```text
customers::101
```

Spring then asks Redis:

```text
GET customers::101
```

If Redis returns a value, Spring immediately returns it to the caller and your method never executes.

If Redis does not have the key, Spring executes:

```java
repository.findById(101L)
```

gets the customer, stores it in Redis, and then returns it.

---

Now let's talk about **what is actually stored in Redis**.

Redis fundamentally stores data as:

```text
Key -> Value
```

The key is always a string.

Example:

```text
customers::101
```

The value is usually a serialized version of your Java object.

Suppose your entity is:

```java
public class Customer {

    private Long id;
    private String name;
    private String email;
}
```

The object in memory looks like:

```java
Customer(
    id=101,
    name="Nanna Dash",
    email="nanna@gmail.com"
)
```

Spring cannot store a Java object directly in Redis.

It must serialize it first.

Depending on configuration, it may store:

```json
{
  "id":101,
  "name":"Nanna Dash",
  "email":"nanna@gmail.com"
}
```

or binary data.

A common configuration uses JSON serialization.

For example:

```java
@Bean
public RedisCacheConfiguration cacheConfiguration() {

    return RedisCacheConfiguration.defaultCacheConfig()
        .serializeValuesWith(
            RedisSerializationContext.SerializationPair
                .fromSerializer(
                    new GenericJackson2JsonRedisSerializer()
                )
        );
}
```

With this configuration, Redis stores JSON.

If you open Redis CLI and run:

```bash
GET customers::101
```

you may see something similar to:

```json
{
  "@class":"com.demo.Customer",
  "id":101,
  "name":"Nanna Dash",
  "email":"nanna@gmail.com"
}
```

---

Now let's see the complete request flow.

The first request:

```java
getCustomer(101)
```

results in:

```text
Spring Proxy
      |
      v
Redis Lookup
      |
      v
Cache Miss
      |
      v
Database Query
      |
      v
Customer Object
      |
      v
Serialize to JSON
      |
      v
Store in Redis
      |
      v
Return Response
```

The second request:

```java
getCustomer(101)
```

results in:

```text
Spring Proxy
      |
      v
Redis Lookup
      |
      v
Cache Hit
      |
      v
Deserialize JSON
      |
      v
Customer Object
      |
      v
Return Response
```

Notice that:

```java
System.out.println("Fetching from DB");
```

does not execute on the second request because the method itself is never called.

---

One important interview point is that `@Cacheable` works through **Spring AOP proxies**.

The proxy sits between the caller and your method:

```text
Controller
    |
    v
Spring Proxy
    |
    +--> Redis Check
    |
    +--> Actual Method
```

That's why a call like this may not work as expected:

```java
@Service
public class CustomerService {

    @Cacheable("customers")
    public Customer getCustomer(Long id) {
        ...
    }

    public void process() {
        getCustomer(101L); // self-invocation
    }
}
```

Here `process()` is calling `getCustomer()` inside the same object, bypassing the proxy. Since the proxy is skipped, caching is skipped too. This is one of the most commonly asked Spring interview questions.

So internally, `@Cacheable` is essentially:

1. Spring creates a proxy.
    
2. Proxy generates a cache key.
    
3. Proxy checks Redis.
    
4. On cache hit, it returns the cached value.
    
5. On cache miss, it executes the method.
    
6. Result is serialized and stored in Redis.
    
7. Future calls are served directly from Redis without executing the method.