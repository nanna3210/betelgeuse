---
notion_page_id: 3f5db6aa-17a8-812a-b81b-eb611ae475ab
---
Circular dependencies in Spring occur when two or more beans depend on each other, creating a loop that prevents proper initialization. In your case, the `Order` bean needs the `Invoice` bean, and the `Invoice` bean needs the `Order` bean. Using `@Lazy` and `@PostConstruct` can help resolve this, but let’s break it down with a clear solution.

### Problem
- Spring's dependency injection fails when beans form a circular dependency because Spring tries to instantiate one bean before the other, leading to a `BeanCurrentlyInCreationException`.
- Example scenario:
  ```java
  @Component
  public class Order {
      @Autowired
      private Invoice invoice;
  }

  @Component
  public class Invoice {
      @Autowired
      private Order order;
  }
  ```
  Here, Spring cannot decide which bean to create first, as each requires the other.

### Solutions
Here are practical approaches to resolve the circular dependency, focusing on `@Lazy` and `@PostConstruct` where applicable:

#### 1. **Use `@Lazy` Annotation**
The `@Lazy` annotation delays the initialization of a bean until it’s first needed, breaking the circular dependency during the initial creation phase.

**Implementation:**
```java
@Component
public class Order {
    private final Invoice invoice;

    @Autowired
    public Order(@Lazy Invoice invoice) {
        this.invoice = invoice;
    }

    // Business logic
}
```

```java
@Component
public class Invoice {
    private final Order order;

    @Autowired
    public Invoice(@Lazy Order order) {
        this.order = order;
    }

    // Business logic
}
```

- **How it works**: By marking one or both dependencies as `@Lazy`, Spring creates a proxy for the lazily-loaded bean instead of fully initializing it during the context startup. The actual bean is resolved only when the dependency is accessed.
- **Pros**: Simple, maintains dependency injection, works well for constructor or field injection.
- **Cons**: Lazy initialization may hide issues that surface later during runtime. Use with caution if beans require immediate initialization.

#### 2. **Use `@PostConstruct` for Late Initialization**
If one of the beans can initialize its dependency after construction, you can use `@PostConstruct` to set up the dependency post-creation.

**Implementation:**
```java
@Component
public class Order {
    private Invoice invoice;

    @Autowired
    public void setInvoice(Invoice invoice) { // Setter injection
        this.invoice = invoice;
    }

    @PostConstruct
    public void init() {
        // Perform initialization logic that requires invoice
        System.out.println("Order initialized with Invoice: " + invoice);
    }
}
```

```java
@Component
public class Invoice {
    private Order order;

    @Autowired
    public void setInvoice(Order order) { // Setter injection
        this.order = order;
    }

    @PostConstruct
    public void init() {
        // Perform initialization logic that requires order
        System.out.println("Invoice initialized with Order: " + order);
    }
}
```

- **How it works**: Spring creates both beans first, then uses setter injection to provide dependencies. The `@PostConstruct` method runs after all dependencies are injected, allowing safe access to the other bean.
- **Pros**: Explicit control over initialization logic, avoids proxies.
- **Cons**: Requires setter injection (less immutable than constructor injection), and you must ensure `@PostConstruct` logic doesn’t introduce new dependencies.

#### 3. **Refactor to Break the Dependency**
If possible, redesign the beans to eliminate the circular dependency. This is the most robust solution but may require rethinking your domain model.

**Options:**
- **Extract a Third Bean**: Move shared logic or dependencies to a third bean that both `Order` and `Invoice` depend on.
  ```java
  @Component
  public class OrderInvoiceContext {
      // Shared logic or data
  }

  @Component
  public class Order {
      private final OrderInvoiceContext context;

      @Autowired
      public Order(OrderInvoiceContext context) {
          this.context = context;
      }
  }

  @Component
  public class Invoice {
      private final OrderInvoiceContext context;

      @Autowired
      public Invoice(OrderInvoiceContext context) {
          this.context = context;
      }
  }
  ```
- **Use an Interface**: Define an interface for one of the beans to reduce direct coupling.
- **Event-Driven Approach**: Use events to communicate between `Order` and `Invoice` instead of direct references (e.g., publish an event when an `Order` is created, and let `Invoice` listen for it).

- **Pros**: Cleaner design, avoids runtime issues, improves maintainability.
- **Cons**: May require significant refactoring, especially in legacy code.

#### 4. **Use `@DependsOn` for Explicit Ordering**
If the circular dependency can be resolved by controlling the order of bean creation, `@DependsOn` can help, though it’s less common for true circular dependencies.

**Implementation:**
```java
@Component
@DependsOn("invoice")
public class Order {
    @Autowired
    private Invoice invoice;
}
```

```java
@Component
public class Invoice {
    @Autowired
    private Order order; // Still problematic unless combined with @Lazy
}
```

- **How it works**: `@DependsOn` forces Spring to create the `Invoice` bean before the `Order` bean, but it doesn’t fully resolve circular dependencies unless combined with `@Lazy` or setter injection.
- **Pros**: Explicit control over bean creation order.
- **Cons**: Doesn’t fully address circularity without additional measures.

### Recommendations
- **Preferred Approach**: Start with `@Lazy` on one or both beans, as it’s the simplest fix and works in most cases. Combine with constructor injection for immutability.
- **If Initialization Logic is Complex**: Use `@PostConstruct` with setter injection to handle post-creation setup.
- **For Long-Term Maintainability**: Refactor to break the circular dependency by introducing a third bean or using an event-driven design.
- **Avoid**: Relying solely on `@DependsOn` without addressing the root circularity, as it’s prone to errors.

### Debugging Tips
- **Enable Logging**: Set `spring.main.lazy-initialization=true` in `application.properties` to make all beans lazy by default (Spring Boot 2.2+), which can help identify circular dependencies.
- **Check Stack Trace**: If you encounter `BeanCurrentlyInCreationException`, review the stack trace to confirm the circular dependency.
- **Test Thoroughly**: Ensure lazy-loaded beans or `@PostConstruct` logic doesn’t introduce runtime `NullPointerException` or unexpected behavior.

### Example with `@Lazy` and `@PostConstruct`
Here’s a complete example combining both for clarity:

```java
@Component
public class Order {
    private final Invoice invoice;

    @Autowired
    public Order(@Lazy Invoice invoice) {
        this.invoice = invoice;
    }

    @PostConstruct
    public void init() {
        System.out.println("Order initialized with Invoice: " + invoice);
    }

    public void processOrder() {
        System.out.println("Processing order with invoice: " + invoice);
    }
}
```

```java
@Component
public class Invoice {
    private final Order order;

    @Autowired
    public Invoice(@Lazy Order order) {
        this.order = order;
    }

    @PostConstruct
    public void init() {
        System.out.println("Invoice initialized with Order: " + order);
    }

    public void generateInvoice() {
        System.out.println("Generating invoice for order: " + order);
    }
}
```

### Testing
- Create a Spring Boot application context and verify that both beans are created without exceptions.
- Call methods like `order.processOrder()` or `invoice.generateInvoice()` to ensure dependencies are resolved correctly.

### Notes
- **Spring Version**: Ensure you’re using a recent version of Spring (e.g., 5.x or 6.x) or Spring Boot (2.x or 3.x), as older versions may have limitations with circular dependency handling.
- **Performance**: `@Lazy` introduces proxies, which may have a slight performance overhead. For high-performance applications, consider refactoring.
- **Avoid Overusing `@Lazy`**: It can mask design flaws, so use it as a temporary fix while planning a refactor.

If you have specific code or a stack trace, I can provide a more tailored solution. Let me know if you want me to analyze a particular setup or suggest further optimizations!