---
notion_page_id: 3f5db6aa-17a8-8103-a1c1-d00a34044f94
---
Perfect, Nav — let’s master **conditional caching**. This is where you decide _when_ to cache and _when not to cache_, using Spring’s `condition` and `unless` attributes. In banking/insurance, this prevents caching **irrelevant or risky data** (like failed eligibility checks or low‑income customers).

---

## ⚙️ Conditional Caching in LoanEligibilityService

### **Condition Example (cache only high‑income customers)**

```java
@Cacheable(
    value = "loanEligibility",
    key = "#customerId + '_' + #loanType",
    condition = "#annualIncome > 300000"
)
public LoanEligibilityResult checkEligibility(
        Long customerId,
        String loanType,
        double annualIncome) {

    Customer customer = customerRepository.findById(customerId)
            .orElseThrow(() ->
                new IllegalArgumentException("Customer not found"));

  int creditScore = creditScoreClient.fetchCreditScore(customer.getPanNumber()); 
    boolean eligible = switch (loanType) {
        case "HOME" ->
            creditScore > 720 && customer.getAnnualIncome() > 800000;

        case "CAR" ->
            creditScore > 650 && customer.getAnnualIncome() > 400000;

        case "PERSONAL" ->
            creditScore > 700;

        default ->
            false;
    };

    return new LoanEligibilityResult(
            customerId,
            loanType,
            eligible,
            creditScore
    );
}
```
```mermaid
flowchart TD

    A["Client Request<br/>customerId + loanType + annualIncome"]
        --> B{"Evaluate condition<br/>annualIncome > 300000"}

    B -->|false| C["SKIP caching completely"]

    C --> D["Execute method normally"]

    D --> E["Fetch Customer from DB"]

    E --> F["Fetch Credit Score from API"]

    F --> G["Evaluate Eligibility"]

    G --> H["Return LoanEligibilityResult"]

    B -->|true| I["Build Cache Key<br/>customerId + '_' + loanType"]

    I --> J{"Check Cache"}

    J -->|Hit| K["Return cached<br/>LoanEligibilityResult"]

    J -->|Miss| L["Execute method"]

    L --> M["Fetch Customer from DB"]

    M --> N["Fetch Credit Score from API"]

    N --> O["Evaluate Eligibility"]

    O --> P["Store result in Cache"]

    P --> Q["Return LoanEligibilityResult"]
```
![mermaid-diagram (4).png](.assets/obsidian-1796022676920/Nanna-mermaid-diagram--4-.png)

➡️ Here, only customers with **annual income > 300,000** are cached. Others always hit DB/API.

---

### **Unless Example (don’t cache failed eligibility)**

```java
@Cacheable(
    value = "loanEligibility",
    key = "#customerId + '_' + #loanType",
    unless = "#result.eligible == false"
)
public LoanEligibilityResult checkEligibility(Long customerId, String loanType) {
    // same logic as before
}
```

➡️ Here, **only eligible customers** are cached. Failed eligibility checks are not stored.

---

## 🖼️ Mermaid Diagram: Conditional Caching Flow

```mermaid
flowchart TD
    A[Client Request checkEligibility] --> B{Check Cache}
    B -->|Hit| C[Return cached result]
    B -->|Miss| D[Fetch DB + API]
    D --> E[Evaluate Eligibility]
    E --> F{Condition/Unless rules}
    F -->|Cache Allowed| G[Store result in Cache]
    F -->|Cache Skipped| H[Return result without caching]
```

---

## unless
```mermaid
flowchart TD

    A["Client Request<br/>customerId + loanType"]
        --> B["Build Cache Key<br/>customerId + '_' + loanType"]

    B --> C{"Check Cache"}

    C -->|Hit| D["Return cached<br/>LoanEligibilityResult"]

    C -->|Miss| E["Execute Method"]

    E --> F["Fetch Customer<br/>from DB"]

    F --> G["Fetch Credit Score<br/>from API"]

    G --> H["Evaluate Eligibility"]

    H --> I["Return LoanEligibilityResult"]

    I --> J{"Evaluate unless<br/>#result.eligible == false"}

    J -->|true| K["DO NOT store in cache"]

    J -->|false| L["Store result in cache<br/>using composite key"]

    K --> M["Return result to client"]

    L --> M
```
![mermaid-diagram (3).png](.assets/obsidian-1796022676920/Nanna-mermaid-diagram--3-.png)

means:

> **"Execute the method normally, but after getting the result, don't cache it if `eligible` is false."**

### But what if two DIFFERENT requests accidentally produce the same key?

That's a **cache-key collision**, and it can cause the wrong result to be returned.

For example, suppose you incorrectly use only:
```
key = "#customerId"
```
Then:
```
101 + HOME     → 101
101 + CAR      → 101
```
Both map to:
```
101
```
Then:
```
First:
101_HOME → eligible=true
        ↓
Cache stores:
101 → HOME result
Second:
101_CAR
   ↓
Cache key = 101
   ↓
CACHE HIT
   ↓
Returns HOME result ❌
```
That's why your composite key is important:
```
key = "#customerId + '_' + #loanType"
```
It produces:
```
101_HOME
101_CAR
101_PERSONAL
```
instead of all of them becoming:
```
101
```
**One cache key = one cache entry.** If two logically different requests need different results, their keys must be different.