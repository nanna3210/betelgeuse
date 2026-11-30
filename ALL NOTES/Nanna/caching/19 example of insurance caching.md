---
notion_page_id: 3f5db6aa-17a8-81f5-b53f-e061212f886e
---
Alright Nav, let’s apply caching to a **real insurance domain scenario**: **premium calculation**. This is a classic industry case because premium computation often involves **complex rules, DB lookups, and external actuarial tables**. Caching makes these calculations fast and scalable.

---

## 🏢 Insurance Domain Example: Premium Calculation Cache

### **Service Layer**

```java
@Service
public class PremiumCalculationService {

    private final CustomerRepository customerRepository;
    private final RiskFactorClient riskFactorClient;

    public PremiumCalculationService(CustomerRepository customerRepository,
                                     RiskFactorClient riskFactorClient) {
        this.customerRepository = customerRepository;
        this.riskFactorClient = riskFactorClient;
    }

    @Cacheable(
        value = "premiumCalculation",
        key = "#customerId + '_' + #policyType",
        unless = "#result.premiumAmount < 1000" // skip caching trivial premiums
    )
    public PremiumResult calculatePremium(Long customerId, String policyType) {
        Customer customer = customerRepository.findById(customerId)
                .orElseThrow(() -> new IllegalArgumentException("Customer not found"));

        RiskFactor riskFactor = riskFactorClient.fetchRiskFactor(customer.getAge(), customer.getHealthStatus());

        double baseRate = switch (policyType) {
            case "HEALTH" -> 5000;
            case "LIFE"   -> 10000;
            case "VEHICLE"-> 3000;
            default -> 2000;
        };

        double premium = baseRate * riskFactor.multiplier();

        return new PremiumResult(customerId, policyType, premium, riskFactor);
    }

    @CacheEvict(value = "premiumCalculation", key = "#customerId + '_' + #policyType")
    public void invalidatePremium(Long customerId, String policyType) {
        // Evict when customer health or risk profile changes
    }
}
```

### **Result Object**

```java
public record PremiumResult(Long customerId, String policyType, double premiumAmount, RiskFactor riskFactor) {}
```

---

## 🖼️ Mermaid Diagram: Premium Calculation Cache Flow

```mermaid
flowchart TD

    A["Client Request<br/>calculatePremium(customerId, policyType)"]
        --> B{"Check Cache<br/>with composite key"}

    B -->|Hit| C["Return cached<br/>PremiumResult"]

    B -->|Miss| D["Fetch Customer<br/>from DB"]

    D --> E["Fetch Risk Factor<br/>from external system"]

    E --> F["Compute Premium<br/>based on policyType + riskFactor"]

    F --> G{"Unless rule:<br/>premium < 1000?"}

    G -->|Yes| H["Return result<br/>without caching"]

    G -->|No| I["Store PremiumResult<br/>in Cache"]

    I --> J["Return PremiumResult"]
```
![mermaid-diagram (5).png](.assets/obsidian-1796022676920/Nanna-mermaid-diagram--5-.png)
---

## 🗄️ What Gets Cached

- **Cache name**: `premiumCalculation`
- **Key**: `customerId_policyType` (e.g., `"201_HEALTH"`)
- **Value**: `PremiumResult` → contains customerId, policyType, premiumAmount, riskFactor.

---

## 🎯 Interview Angle

If asked _“How would you use caching in insurance premium calculation?”_, you can say:

> “Premium calculation involves DB lookups and external actuarial risk factor APIs. I cache the computed `PremiumResult` keyed by `customerId + policyType`. I use `unless` to skip caching trivial premiums, and `@CacheEvict` when customer health or risk profile changes. This reduces repeated expensive calculations while ensuring correctness.”

---

## 🚀 Next Step

We’ve now applied caching to **insurance premium calculation**. Next, we can explore **cache monitoring & debugging** — using **Spring Boot Actuator** and tools like Redis CLI to track cache hits/misses and ensure performance in production.

👉 Shall I show you how to **monitor and debug cache behavior in production** next?