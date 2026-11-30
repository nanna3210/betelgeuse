---
notion_page_id: 3f5db6aa-17a8-81a5-bd74-ccc5271e0ff8
---
Alright Nav, let’s apply caching to **REST API responses** — a very common **real‑world scenario** in banking/insurance systems. Imagine an API endpoint that returns **loan eligibility** or **insurance premium quotes**. These responses are expensive to compute (DB + external API calls), but clients often request the same data repeatedly.

---

## ⚙️ Industry Example: REST API with Cached Response

### **Controller Layer**

```java
@RestController
@RequestMapping("/api/premium")
public class PremiumController {

    private final PremiumCalculationService premiumService;

    public PremiumController(PremiumCalculationService premiumService) {
        this.premiumService = premiumService;
    }

    @GetMapping("/{customerId}/{policyType}")
    public PremiumResult getPremium(@PathVariable Long customerId,
                                    @PathVariable String policyType) {
        return premiumService.calculatePremium(customerId, policyType);
    }
}
```

### **Service Layer with Cache**

```java
@Service
public class PremiumCalculationService {

    private final CustomerRepository customerRepository;
    private final RiskFactorClient riskFactorClient;

    @Cacheable(
        value = "premiumCalculation",
        key = "#customerId + '_' + #policyType",
        unless = "#result.premiumAmount < 1000"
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
}
```

---

## 🗄️ What Gets Cached

- **Cache name**: `premiumCalculation`
- **Key**: `customerId_policyType` (e.g., `"201_HEALTH"`)
- **Value**: `PremiumResult` → contains customerId, policyType, premiumAmount, riskFactor.

So when a client hits `/api/premium/201/HEALTH`:

- **First call** → DB + external risk API → compute premium → store in cache.
- **Subsequent calls** → return cached `PremiumResult` instantly.

---

## 🖼️ Mermaid Diagram: REST API Cache Flow

```mermaid
sequenceDiagram
    participant Client
    participant Controller
    participant Service
    participant Cache
    participant DB
    participant RiskAPI

    Client->>Controller: GET /api/premium/201/HEALTH
    Controller->>Service: calculatePremium(201, HEALTH)
    Service->>Cache: Lookup premiumCalculation[201_HEALTH]
    alt Cache hit
        Cache-->>Service: Return PremiumResult
        Service-->>Controller: Return PremiumResult
        Controller-->>Client: Send JSON response
    else Cache miss
        Service->>DB: Fetch Customer
        DB-->>Service: Return Customer
        Service->>RiskAPI: Fetch Risk Factor
        RiskAPI-->>Service: Return Risk Factor
        Service->>Cache: Store PremiumResult
        Service-->>Controller: Return PremiumResult
        Controller-->>Client: Send JSON response
    end
```

---

## 🎯 Interview Angle

If asked _“How would you cache REST API responses in Spring Boot?”_, you can say:

> “I annotate the service method with `@Cacheable`, so the controller always returns cached results when available. For example, in my Premium API, the first request computes the premium using DB + external risk API, stores it in cache, and subsequent requests return instantly. This reduces latency and load while ensuring consistent responses.”

---

## 🚀 Next Step

We’ve now applied caching to **REST API responses**. Next, we can explore **security/session data caching** — for example, caching **JWT validation results** or **user permissions** to speed up authentication in banking/insurance apps.

👉 Do you want me to **show you how to cache security/session data (like user permissions)** next?