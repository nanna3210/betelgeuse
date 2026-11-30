---
notion_page_id: 3f5db6aa-17a8-81a4-98a3-d4c642460c90
---
Got it, Nav — no toy demos, let’s go **industry‑style**. I’ll show you **usable Spring Boot caching code** in a **banking domain** scenario. Think of a **Loan Service** where loan eligibility checks are expensive (multiple DB joins, external credit score API calls). We’ll cache results to avoid hammering the DB and external systems.

---

## 🏦 Banking Domain Example: Loan Eligibility Cache

### **Service Layer with Caching**

```java
@Service
public class LoanEligibilityService {

    private final CustomerRepository customerRepository;
    private final CreditScoreClient creditScoreClient;

    public LoanEligibilityService(CustomerRepository customerRepository,
                                  CreditScoreClient creditScoreClient) {
        this.customerRepository = customerRepository;
        this.creditScoreClient = creditScoreClient;
    }

    @Cacheable(value = "loanEligibility", key = "#customerId")
    public LoanEligibilityResult checkEligibility(Long customerId) {
        Customer customer = customerRepository.findById(customerId)
                .orElseThrow(() -> new IllegalArgumentException("Customer not found"));

        int creditScore = creditScoreClient.fetchCreditScore(customer.getPanNumber());

        boolean eligible = creditScore > 700 && customer.getAnnualIncome() > 500000;

        return new LoanEligibilityResult(customerId, eligible, creditScore);
    }

    @CacheEvict(value = "loanEligibility", key = "#customerId")
    public void invalidateEligibility(Long customerId) {
        // Called when customer data changes (income update, PAN change, etc.)
    }
}
```

### **Entity & Result**

```java
@Entity
public class Customer {
    @Id
    private Long id;
    private String name;
    private String panNumber;
    private double annualIncome;
    // getters/setters
}

public record LoanEligibilityResult(Long customerId, boolean eligible, int creditScore) {}
```

---

## 🖼️ Mermaid Diagram: Loan Eligibility Cache Flow

```mermaid
sequenceDiagram
    participant Client
    participant LoanService
    participant Cache
    participant DB
    participant CreditAPI

    Client->>LoanService: checkEligibility(customerId)
    LoanService->>Cache: Lookup loanEligibility(customerId)
    alt Cache hit
        Cache-->>LoanService: Return cached result
        LoanService-->>Client: Send eligibility result
    else Cache miss
        LoanService->>DB: Fetch customer details
        DB-->>LoanService: Return customer
        LoanService->>CreditAPI: Fetch credit score
        CreditAPI-->>LoanService: Return score
        LoanService->>Cache: Store eligibility result
        LoanService-->>Client: Send eligibility result
    end
```

---

## 🎯 Why This Is Industry‑Standard

- **Domain relevance**: Loan eligibility checks are common in banking/insurance.
- **Performance gain**: Avoid repeated DB + external API calls.
- **Maintainability**: Cache eviction when customer data changes ensures correctness.
- **Interview‑ready**: You can explain caching with a **real business case** instead of toy examples.

---
Great question, Nav — let’s break down exactly what happens in that **LoanEligibilityService** code so you can see what data is cached and what hits the DB/API the first time.

---

## 🗄️ What Data Gets Stored in Cache

- The cache name is **`loanEligibility`**.
- The **key** is the `customerId`.
- The **value** stored is a `LoanEligibilityResult` object, which contains:
    - `customerId` → the unique ID of the customer.
    - `eligible` → boolean flag (true/false) based on credit score and income.
    - `creditScore` → integer fetched from external credit score API.

So, for example, after the first call for `customerId = 101`, the cache will hold:

```json
{
  "key": 101,
  "value": {
    "customerId": 101,
    "eligible": true,
    "creditScore": 745
  }
}
```

---

## ⚡ What Happens on the First Call (Cache Miss)

1. **Cache lookup**: Spring checks if `loanEligibility[customerId]` exists.
    - First time → **MISS**.
2. **Database hit**: Fetch customer details (`name`, `PAN`, `annualIncome`) from `CustomerRepository`.
3. **External API hit**: Call `CreditScoreClient` to fetch credit score using PAN.
4. **Business logic**: Evaluate eligibility (`creditScore > 700 && income > 500000`).
5. **Cache store**: Save the `LoanEligibilityResult` in cache under key = `customerId`.
6. **Return result**: Send eligibility result back to client.

---

## ⚡ What Happens on Subsequent Calls (Cache Hit)

1. **Cache lookup**: Spring finds `loanEligibility[customerId]`.
2. **Return cached result instantly** — no DB or API calls.

---

## 🖼️ Visualizing Cache Miss vs Hit

```mermaid
flowchart TD
    A[Client Request checkEligibility] --> B{Cache lookup}
    B -->|Hit| C[Return cached LoanEligibilityResult]
    B -->|Miss| D[Fetch Customer from DB]
    D --> E[Fetch Credit Score from API]
    E --> F[Evaluate Eligibility]
    F --> G[Store result in Cache]
    G --> H[Return LoanEligibilityResult]

```

---

## 🎯 Interview-Ready Explanation

If asked _“What data is stored in cache and what happens on the first call?”_, you can say:

> “In my LoanEligibilityService, the cache stores a `LoanEligibilityResult` keyed by customerId. On the first call, Spring checks the cache and finds nothing, so it queries the Customer DB and calls the external Credit Score API. It then evaluates eligibility, stores the result in cache, and returns it. On subsequent calls, the cache is hit directly, avoiding DB and API calls.”

---

## 🚀 Next Step

Now that you understand **what data is cached vs what hits DB/API**, we can extend this to **Redis distributed caching** so the same logic works across multiple application instances in a real banking deployment.

👉 Do you want me to **show you the Redis configuration + code for this LoanEligibilityService** next?