---
notion_page_id: 3f5db6aa-17a8-81e4-8292-f3de33f9b827
---
Mockito is a powerful tool for unit testing, but it has some **drawbacks and limitations** that you should be aware of.

---

## **1. Can’t Mock Static Methods (Without PowerMock)**

Mockito **cannot** mock `static` methods directly.  
❌ **Example:**

```java
public class Utility {
    public static String getGreeting() {
        return "Hello, World!";
    }
}
```

```java
// This will not work with Mockito alone
when(Utility.getGreeting()).thenReturn("Hi");
```

✅ **Workaround**: Use **PowerMock** or **Mockito 4+ with mockStatic**.

```java
try (MockedStatic<Utility> mocked = mockStatic(Utility.class)) {
    mocked.when(Utility::getGreeting).thenReturn("Hi");
}
```

---

## **2. Can’t Mock Final Classes or Methods (Without Configuration)**

By default, Mockito **does not allow** mocking `final` classes or `final` methods.  
❌ **Example:**

```java
public final class FinalService {
    public String getData() { return "Real Data"; }
}
```

```java
// Will fail because FinalService is final
FinalService service = mock(FinalService.class);
```

✅ **Workaround**: Enable **Mockito MockMaker Inline**.  
Add this to `resources/mockito-extensions/org.mockito.plugins.MockMaker`:

```
mock-maker-inline
```

---

## **3. Can’t Mock Private Methods (Without Reflection)**

Mockito **does not** allow mocking private methods directly.  
❌ **Example:**

```java
public class PaymentService {
    private String generateTransactionId() { return UUID.randomUUID().toString(); }
}
```

```java
// This will NOT work
when(paymentService.generateTransactionId()).thenReturn("12345");
```

✅ **Workaround**: Use `spy` + reflection, but it's not ideal. Instead, **refactor private methods** into a separate class.

---

## **4. Doesn’t Work Well for Integration Tests**

Mockito is best for **unit tests**, not **integration tests**.

- It **bypasses** real database calls, API calls, and system behavior.
    
- It **does not** validate real interactions with other services.  
    ✅ **Solution**: Use **Testcontainers** or **H2 Database** for integration tests.
    

---

## **5. Can Lead to Over-Mocking (False Confidence)**

- Excessive mocking can create **artificial tests** that don’t match real-world scenarios.
    
- Your tests might pass, but the real system could still fail in production.  
    ✅ **Solution**: Use **real dependencies** for critical parts like database, APIs, or authentication.
    

---

## **6. Mockito Doesn’t Mock Constructors**

- If a class has business logic in the constructor, Mockito **cannot** mock it. ❌ **Example:**
    

```java
public class OrderService {
    public OrderService() { throw new RuntimeException("Can't create instance"); }
}
```

```java
// This will fail
OrderService orderService = mock(OrderService.class);
```

✅ **Solution**: Use `@InjectMocks` with a mocked dependency instead of calling the constructor.

---

## **7. No Support for Mocking Enums**

- Mockito **cannot** mock enums because they are singleton instances. ✅ **Solution**: Use `spy()` if needed.
    

---

### **Conclusion: When NOT to Use Mockito**

🚫 **Don’t use Mockito if:**  
✔ You need to mock static or final methods (use PowerMock or MockMaker Inline).  
✔ You need to test real database interactions (use Testcontainers or an embedded DB).  
✔ You are doing an integration test (use real services instead).  
✔ You rely too much on mocks, creating **false confidence** in tests.

Would you like recommendations for testing best practices? 🚀