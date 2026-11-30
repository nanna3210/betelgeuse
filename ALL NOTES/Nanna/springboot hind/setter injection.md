---
notion_page_id: 3f5db6aa-17a8-81f4-b8c7-e457d9ebb0a2
---
If your field is `final`, you CANNOT use setter injection in Spring
✅ **Correct! If your field is `final`, you CANNOT use setter injection in Spring.**

Here’s **why**:

---

## ✅ **1. Why Final Fields Don’t Work with Setter Injection?**

- **Setter injection works by calling a public setter method** **AFTER** the bean is constructed.
    
- If the field is marked as `final`, it must be initialized **at construction time** (Java language rule).
    
- Java does **not allow reassignment to a final field** after the object is created.
    

---

### **Example – Why This Fails**

```java
@Service
public class ReportService {

    private final ReportRepository reportRepository; // ✅ final field

    @Autowired
    public void setReportRepository(ReportRepository reportRepository) {
        this.reportRepository = reportRepository; // ❌ Compile-time error: cannot assign a value to final variable
    }
}
```

---

## ✅ **2. Solution → Use Constructor Injection for Final Fields**

For `final` fields, you **must use constructor injection** because the dependency has to be assigned **at the time of object creation**.

### **Correct Way**

```java
@Service
public class ReportService {

    private final ReportRepository reportRepository; // ✅ final allowed

    @Autowired  // (Optional in Spring Boot 4+, as it auto-detects single constructors)
    public ReportService(ReportRepository reportRepository) {
        this.reportRepository = reportRepository;
    }

    public String generateReport() {
        return reportRepository.fetchReport();
    }
}
```

---

## ✅ **3. Rule of Thumb**

|**Injection Type**|**Final Allowed?**|**When Injected?**|
|---|---|---|
|**Constructor Injection**|✅ Yes|At bean creation (immutable)|
|**Setter Injection**|❌ No|After bean creation (mutable)|
|**Field Injection (@Autowired directly on field)**|❌ No|After bean creation|

---

## ✅ **4. Which Should You Prefer?**

✔ **Constructor Injection** → Best for required, mandatory, or final dependencies (preferred in real-world).  
✔ **Setter Injection** → Best for optional or changeable dependencies.

---

🔥 **Do you want me to give you a complete table comparing _Field vs Setter vs Constructor injection_ with pros & cons (real-world usage)?**  
Or should I show you **why constructor injection is preferred in Spring Boot (and Lombok’s @RequiredArgsConstructor)?** Which one should I explain next?