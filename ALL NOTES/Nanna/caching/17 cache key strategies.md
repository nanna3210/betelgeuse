---
notion_page_id: 3f5db6aa-17a8-81b3-9d56-fe5c734e7b8c
---
Excellent, Nav — let’s master **cache key strategies**. This is critical in banking/insurance because eligibility or premium calculations often depend on **multiple attributes**, not just `customerId`. If you don’t design keys carefully, you’ll risk cache collisions or stale data.

---

## 🔑 Why Custom Cache Keys Matter

- **Default behavior**: `@Cacheable` uses method parameters as the key.
- **Problem**: If eligibility depends on both `customerId` and `loanType`, caching only by `customerId` could return wrong results.
- **Solution**: Use **SpEL (Spring Expression Language)** to build composite keys.

---

## ⚙️ Industry Example: Loan Eligibility by Customer + Loan Type

```java
@Service
public class LoanEligibilityService {

    @Cacheable(value = "loanEligibility", key = "#customerId + '_' + #loanType")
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
}
```

### **Result Stored in Cache**

- Cache name: `loanEligibility`
- Key: `"101_HOME"` or `"101_CAR"`
- Value: `LoanEligibilityResult(customerId=101, loanType=HOME, eligible=true, creditScore=745)`

---

## 🖼️ Mermaid Diagram: Composite Key Flow

```mermaid

  flowchart TD

    A["Client Request<br/>checkEligibility(customerId, loanType)"]
        --> B{"Check Cache<br/>using composite key"}

    B -->|Hit| C["Return cached<br/>LoanEligibilityResult"]

    B -->|Miss| D["Fetch Customer<br/>from DB"]

    D --> E["Fetch Credit Score<br/>from API"]

    E --> F["Evaluate Eligibility<br/>based on loanType"]

    F --> G["Store result in Cache<br/>using composite key"]

    G --> H["Return LoanEligibilityResult"]
```
![mermaid-diagram (2).png](.assets/obsidian-1796022676920/Nanna-mermaid-diagram--2-.png)
---

## 🎯 Interview Angle

If asked _“How do you handle caching when multiple parameters affect the result?”_, you can say:

> “I customize cache keys using SpEL. For example, in my LoanEligibilityService, eligibility depends on both customerId and loanType. I build a composite key like `customerId + '_' + loanType`. This ensures that eligibility for a home loan and a car loan are cached separately, avoiding collisions and stale data.”

---

## 🚀 Next Step

We’ve now mastered **cache key customization**. Next, we can move into **conditional caching** — using `condition` and `unless` to decide when to cache (e.g., don’t cache low‑income customers or failed eligibility checks).

👉 Shall I show you how to **apply conditional caching rules in LoanEligibilityService** next?