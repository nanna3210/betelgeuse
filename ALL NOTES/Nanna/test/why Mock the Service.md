---
notion_page_id: 3f5db6aa-17a8-8143-ab8a-e8fc16287eb0
---
Yesss this is a fantastic follow-up 👌 Let’s make this **crystal clear with a real example**.

---

# 🎯 Goal: Testing Only the Controller Layer

Suppose we have this flow in a **Spring Boot** app:

```
Controller → Service → External API
```

---

## 🧱 Real Code Example

### 🔹 Controller

```java
@RestController
@RequestMapping("/orders")
public class OrderController {

    private final OrderService orderService;

    public OrderController(OrderService orderService) {
        this.orderService = orderService;
    }

    @PostMapping
    public ResponseEntity<String> createOrder(@RequestBody OrderRequest request) {
        String result = orderService.placeOrder(request);
        return ResponseEntity.ok(result);
    }
}
```

---

### 🔹 Service (Business Logic + External Call)

```java
@Service
public class OrderService {

    private final PaymentClient paymentClient;

    public OrderService(PaymentClient paymentClient) {
        this.paymentClient = paymentClient;
    }

    public String placeOrder(OrderRequest request) {
        boolean paymentSuccess = paymentClient.charge(request.getAmount());

        if (!paymentSuccess) {
            throw new RuntimeException("Payment failed");
        }

        // Some complex business rules here
        return "Order placed successfully";
    }
}
```

---

### 🔹 External API Client

```java
@Component
public class PaymentClient {
    public boolean charge(double amount) {
        // Calls external payment gateway 😬
        return true;
    }
}
```

---

# ❌ WRONG Way — Not Mocking Service

```java
@WebMvcTest(OrderController.class)
class OrderControllerTest {

    @Autowired
    private MockMvc mockMvc;

    @Test
    void testCreateOrder() throws Exception {
        mockMvc.perform(post("/orders")
                .contentType(MediaType.APPLICATION_JSON)
                .content("{\"amount\":100}"))
                .andExpect(status().isOk());
    }
}
```

### 🚨 What goes wrong?

Even though we are testing **only the controller**, this test now:

❌ Calls real `OrderService`  
❌ Which calls real `PaymentClient`  
❌ Which calls an external system

### Possible Failures:

- Payment API down → test fails
    
- Service logic bug → test fails
    
- Slow external call → test slow
    

👉 But the **controller might be perfectly fine!**

Your test is now **unreliable and slow**.

---

# ✅ CORRECT Way — Mock the Service

```java
@WebMvcTest(OrderController.class)
class OrderControllerTest {

    @Autowired
    private MockMvc mockMvc;

    @MockBean
    private OrderService orderService; // Mocked!

    @Test
    void testCreateOrder() throws Exception {
        when(orderService.placeOrder(any())).thenReturn("Order placed successfully");

        mockMvc.perform(post("/orders")
                .contentType(MediaType.APPLICATION_JSON)
                .content("{\"amount\":100}"))
                .andExpect(status().isOk())
                .andExpect(content().string("Order placed successfully"));
    }
}
```

---

## 🎯 What This Test Now Focuses On

✔ Does `/orders` endpoint work?  
✔ Is request JSON parsed correctly?  
✔ Is HTTP status correct?  
✔ Is response body correct?

It **does NOT care** about:

- Payment gateway
    
- Business logic
    
- DB
    
- External APIs
    

Those belong to **service tests**, not controller tests.

---

# ⚡ Key Insight

Even if service doesn’t use DB, it still:

|Problem|Why It Breaks Controller Test|
|---|---|
|External APIs|Unstable, slow, flaky|
|Business logic bugs|Not controller’s responsibility|
|Complex calculations|Makes controller test harder|
|Exceptions thrown|Failures unrelated to HTTP layer|

So we mock it to keep the test:

🟢 Fast  
🟢 Focused  
🟢 Stable  
🟢 Layer-specific

---

## 🧠 Interview-Ready One-Liner

> “We mock service beans in controller tests to isolate the web layer. Even if the service doesn’t access the database, it may contain complex logic or external calls that can cause unrelated failures and slow tests.”

---

Want next example?

👉 Same explanation but for **why we mock repositories in service tests**