---
notion_page_id: 3f5db6aa-17a8-81b9-b6ad-cad571013ff9
---
Perfect, Nav — let’s master **conditional caching**. This is where you decide _when_ to cache and _when not to cache_, using Spring’s `condition` and `unless` attributes. In banking/insurance, this prevents caching **irrelevant or risky data** (like failed eligibility checks or low‑income customers).

---

## ⚙️ Conditional Caching in LoanEligibilityService

### **Condition Example (cache only high‑income customers)**

```java
@Cacheable(
    value = "loanEligibility",
    key = "#customerId + '_' + #loanType",
    condition = "#customer.annualIncome > 300000"
)
public LoanEligibilityResult checkEligibility(Long customerId, String loanType) {
    Customer customer = customerRepository.findById(customerId)
            .orElseThrow(() -> new IllegalArgumentException("Customer not found"));

    int creditScore = creditScoreClient.fetchCreditScore(customer.getPanNumber());

    boolean eligible = switch (loanType) {
        case "HOME" -> creditScore > 720 && customer.getAnnualIncome() > 800000;
        case "CAR"  -> creditScore > 650 && customer.getAnnualIncome() > 400000;
        case "PERSONAL" -> creditScore > 700;
        default -> false;
    };

    return new LoanEligibilityResult(customerId, loanType, eligible, creditScore);
}
```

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

## 🎯 Interview Angle

If asked _“How do you prevent caching irrelevant data?”_, you can say:

> “Spring Boot supports conditional caching with `condition` and `unless`. For example, in my LoanEligibilityService, I cache only customers with income above 300,000 using `condition`. I also avoid caching failed eligibility results using `unless = #result.eligible == false`. This ensures the cache holds only meaningful data, reducing memory usage and avoiding stale or misleading entries.”

---

## 🚀 Next Step

We’ve now mastered **conditional caching**. Next, we can move into **multi‑level real‑world scenarios** — like caching **REST API responses** or **insurance premium calculations**.

👉 Do you want me to **show you how to apply caching to insurance premium calculation (industry‑style)** next?