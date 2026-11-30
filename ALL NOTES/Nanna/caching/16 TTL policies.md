---
notion_page_id: 3f5db6aa-17a8-814f-afd2-ec436db9170a
---
Alright Nav, let’s tackle **TTL (Time‑to‑Live) and eviction policies** — this is where caching becomes _safe_ for banking/insurance systems. You don’t want stale eligibility results hanging around forever, but you also don’t want to hammer DB/API too often.

---

## 🕒 TTL (Time‑to‑Live) Strategy

- **Short TTL in L1 Caffeine** → 5–10 minutes.
    - Keeps local cache fresh.
    - If customer income or PAN changes, stale data won’t linger long.
- **Longer TTL in L2 Redis** → 1–2 hours.
    - Ensures distributed consistency.
    - Reduces load on DB + external credit API.

**Industry example:**

- Loan eligibility cached for **2 hours in Redis**.
- Local JVM cache (Caffeine) expires in **10 minutes**.
- If customer data changes, we explicitly evict with `@CacheEvict`.

---

## 🗑️ Eviction Policies

- **Size‑based eviction** → Caffeine can evict least‑recently used (LRU) entries when max size is reached.
- **Time‑based eviction** → Redis evicts entries after TTL expiry.
- **Manual eviction** → Use `@CacheEvict` when customer data changes.

**Example: Evict on income update**

```java
@CacheEvict(value = "loanEligibility", key = "#customerId")
public void updateIncome(Long customerId, double newIncome) {
    Customer customer = customerRepository.findById(customerId)
            .orElseThrow(() -> new IllegalArgumentException("Customer not found"));
    customer.setAnnualIncome(newIncome);
    customerRepository.save(customer);
}
```

---

## 🖼️ Mermaid Diagram: TTL + Eviction Flow

```mermaid
flowchart TD

A["Client Request: checkEligibility"] --> B{"Check L1: Caffeine"}

B -->|Hit| C["Return cached result"]

B -->|Miss| D{"Check L2: Redis"}

D -->|Hit| E["Return cached result"]

D -->|Miss| F["Fetch from DB + API"]

F --> G["Evaluate Eligibility"]

G --> H["Store in Redis<br/>TTL: 2 hours"]

H --> I["Store in Caffeine<br/>TTL: 10 minutes"]

I --> J["Return LoanEligibilityResult"]

K["Customer Income Update"] --> L["@CacheEvict<br/>Remove eligibility entry"]
```

---

![mermaid-diagram (1).png](.assets/obsidian-1796022676920/Nanna-mermaid-diagram--1-.png)



## 🎯 Interview Angle

If asked _“How do you prevent stale data in cache?”_, you can say:

> “I use TTL and eviction policies. For example, in my LoanEligibilityService, I set a short TTL of 10 minutes in Caffeine and a longer TTL of 2 hours in Redis. This balances speed and consistency. Additionally, when customer data changes, I evict the cache entry explicitly with `@CacheEvict`. This ensures eligibility results are always fresh and correct.”

---

## 🚀 Next Step

We’ve now mastered **TTL and eviction policies**. Next, we can move into **cache key strategies** — how to design cache keys when eligibility depends on multiple attributes (like `customerId + loanType`).

👉 Shall I show you how to **customize cache keys for composite attributes** in the LoanEligibilityService next?