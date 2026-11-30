---
notion_page_id: 3f5db6aa-17a8-812d-8e7c-e490d04bce39
---
Here’s the **clear and practical difference** between **constructor injection** and **setter injection** — when to use which and why (especially in Spring Boot):

---

# ✅ **Constructor Injection (Most Recommended)**

### **Use when:**

1. **The dependency is mandatory** for the object to function.  
    → Without it, the class cannot work.
    
2. You want **immutability**  
    → Once injected, the dependency cannot be changed.
    
3. You want **easy unit testing**  
    → You can test the class by passing mock dependencies via constructor.
    
4. You want to avoid **NullPointerException**  
    → Because Spring ensures all required dependencies are injected at object creation time.
    
5. You want **cleaner code with fewer annotations**  
    → No need for `@Autowired` (in Spring Boot 2+).
    

### **Example**

```java
@Service
public class BookingService {
    private final PaymentService paymentService;

    public BookingService(PaymentService paymentService) {
        this.paymentService = paymentService;
    }
}
```

### **Why it's preferred**

✔ Mandatory dependencies  
✔ Immutable  
✔ Easy for testing  
✔ No partially initialized objects  
✔ Works best with Spring's framework design

---

# 🛠️ **Setter Injection**

### **Use when:**

1. The dependency is **optional**.  
    → The class can still work even if the dependency is not injected.
    
2. You need to **change the dependency after object creation**.  
    → Rare but sometimes needed for configuration.
    
3. When a dependency cannot be provided at construction time.
    
4. You want to **avoid circular dependencies**  
    → When service A needs B and B needs A, constructor injection may fail; setter helps.
    

### Example

```java
@Service
public class NotificationService {

    private EmailService emailService;

    @Autowired
    public void setEmailService(EmailService emailService) {
        this.emailService = emailService;
    }
}
```

### When Setter Injection makes sense

✔ Optional dependency  
✔ Need to change dependency later  
✔ Solving circular dependency issues  
✔ Legacy code where constructor injection isn’t feasible

---

# 🔥 **Quick Comparison Table**

|Feature|Constructor Injection|Setter Injection|
|---|---|---|
|Mandatory dependency?|✔ Yes|❌ No|
|Optional dependency?|❌ No|✔ Yes|
|Immutable?|✔ Yes|❌ No|
|Null-safe?|✔ Yes|❌ Might be null|
|Avoid circular dependency?|❌ No|✔ Yes|
|Editable after creation?|❌ No|✔ Yes|
|Modern Spring best practice|✔ Preferred|🟡 Use only when needed|

---

# ⭐ **Recommended Rule of Thumb (Simple)**

- **Use constructor injection** for almost everything.
    
- **Use setter injection** only if you _must_ change or optionally provide the dependency.
    

---

If you want, I can also explain **field injection**, why it’s not recommended, or rewrite your current Spring classes using best practices.