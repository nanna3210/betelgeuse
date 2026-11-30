To address your requirement in a Spring Boot application, where you have two beans (`OnlineOrder` and `OfflineOrder`) implementing an `Order` interface, and you need to decide which implementation to use based on form data (e.g., a boolean field `isOnline` from a form), you can use Spring’s dependency injection with a combination of **conditional logic** and **bean selection**. The form data will determine whether to use the `OnlineOrder` or `OfflineOrder` implementation at runtime.

I’ll provide a concise Spring Boot example that:
1. Defines two beans (`OnlineOrder` and `OfflineOrder`) in a configuration class.
2. Processes form data (e.g., `isOnline` boolean) submitted via a POST request.
3. Selects the appropriate `Order` implementation based on the form data using a service or factory pattern.
4. Executes the selected implementation’s logic.

### Approach
- Use a **factory** or **service** to select the `Order` implementation based on the `isOnline` value from the form.
- Inject both `OnlineOrder` and `OfflineOrder` beans into the service/factory using Spring’s DI.
- Use a controller to handle the form submission and delegate to the service/factory to process the order.

### Example Code
Below is a complete Spring Boot example demonstrating this use case.

```java
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.stereotype.Service;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RestController;

// Order interface
interface Order {
    String processOrder();
}

// OnlineOrder implementation
class OnlineOrder implements Order {
    @Override
    public String processOrder() {
        return "Processing online order";
    }
}

// OfflineOrder implementation
class OfflineOrder implements Order {
    @Override
    public String processOrder() {
        return "Processing offline order";
    }
}

// Configuration class defining beans
@Configuration
class OrderConfig {
    @Bean
    public Order onlineOrder() {
        return new OnlineOrder();
    }

    @Bean
    public Order offlineOrder() {
        return new OfflineOrder();
    }
}

// Service to select the appropriate Order implementation
@Service
class OrderService {
    private final Order onlineOrder;
    private final Order offlineOrder;

    public OrderService(Order onlineOrder, Order offlineOrder) {
        this.onlineOrder = onlineOrder;
        this.offlineOrder = offlineOrder;
    }

    public String processOrder(boolean isOnline) {
        // Select implementation based on isOnline
        Order selectedOrder = isOnline ? onlineOrder : offlineOrder;
        return selectedOrder.processOrder();
    }
}

// DTO for form data
class OrderRequest {
    private boolean isOnline;

    // Getters and setters
    public boolean isOnline() {
        return isOnline;
    }

    public void setOnline(boolean isOnline) {
        this.isOnline = isOnline;
    }
}

// Controller to handle form submission
@RestController
class OrderController {
    private final OrderService orderService;

    public OrderController(OrderService orderService) {
        this.orderService = orderService;
    }

    @PostMapping("/order")
    public String submitOrder(@RequestBody OrderRequest request) {
        // Process order based on form data
        return orderService.processOrder(request.isOnline());
    }
}

// Main application
@SpringBootApplication
public class Application {
    public static void main(String[] args) {
        SpringApplication.run(Application.class, args);
    }
}
```

### Dependencies
```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-web</artifactId>
</dependency>
```

### How It Works
1. **Configuration Class (`OrderConfig`)**:
   - Defines two beans: `onlineOrder` and `offlineOrder`, both implementing the `Order` interface.
   - Spring manages these beans in the IoC container.

2. **Service (`OrderService`)**:
   - Injects both `onlineOrder` and `offlineOrder` beans via constructor injection.
   - Uses the `isOnline` boolean to select the appropriate `Order` implementation.
   - Calls `processOrder` on the selected implementation.

3. **Controller (`OrderController`)**:
   - Handles `POST /order` requests with form data in the `OrderRequest` DTO.
   - Extracts `isOnline` from the request and delegates to `OrderService`.

4. **Form Data (`OrderRequest`)**:
   - Contains a boolean `isOnline` (e.g., `true` for online, `false` for offline).
   - Sent as JSON in the request body.

### Testing
Run the application and test with `curl`:

1. **Online Order**:
   ```bash
   curl -X POST http://localhost:8080/order -H "Content-Type: application/json" -d '{"isOnline":true}'
   ```
   **Output**: `Processing online order`

2. **Offline Order**:
   ```bash
   curl -X POST http://localhost:8080/order -H "Content-Type: application/json" -d '{"isOnline":false}'
   ```
   **Output**: `Processing offline order`

### Resolving Bean Ambiguity
Since both `onlineOrder` and `offlineOrder` implement `Order`, Spring needs to distinguish them during injection. In the example, the constructor parameter names (`onlineOrder`, `offlineOrder`) match the bean names, so Spring resolves them automatically. Alternatively, use `@Qualifier`:

```java
@Service
class OrderService {
    private final Order onlineOrder;
    private final Order offlineOrder;

    public OrderService(@Qualifier("onlineOrder") Order onlineOrder, 
                        @Qualifier("offlineOrder") Order offlineOrder) {
        this.onlineOrder = onlineOrder;
        this.offlineOrder = offlineOrder;
    }
    // ...
}
```

### Alternative: Factory Pattern
Instead of a service, you can use a factory to encapsulate the selection logic:

```java
@Service
class OrderFactory {
    private final Order onlineOrder;
    private final Order offlineOrder;

    public OrderFactory(@Qualifier("onlineOrder") Order onlineOrder, 
                        @Qualifier("offlineOrder") Order offlineOrder) {
        this.onlineOrder = onlineOrder;
        this.offlineOrder = offlineOrder;
    }

    public Order getOrder(boolean isOnline) {
        return isOnline ? onlineOrder : offlineOrder;
    }
}

@RestController
class OrderController {
    private final OrderFactory orderFactory;

    public OrderController(OrderFactory orderFactory) {
        this.orderFactory = orderFactory;
    }

    @PostMapping("/order")
    public String submitOrder(@RequestBody OrderRequest request) {
        Order order = orderFactory.getOrder(request.isOnline());
        return order.processOrder();
    }
}
```

### Why This Solves the Problem
- **Dynamic Selection**: The `isOnline` value from the form determines which `Order` implementation to use at runtime.
- **Loose Coupling**: `OrderService` or `OrderFactory` depends on the `Order` interface, adhering to the Dependency Inversion Principle.
- **Flexibility**: Easily add new `Order` implementations by updating the configuration and selection logic.
- **Spring DI**: Beans are managed by Spring, ensuring proper lifecycle and injection.

### Notes
- **Form Data**: The example assumes JSON form data (`{"isOnline":true}`). For HTML forms, use `@RequestParam` or `@ModelAttribute` instead of `@RequestBody`.
- **Validation**: Add `@Valid` to `OrderRequest` for input validation.
- **Error Handling**: Wrap `processOrder` in a try-catch for robustness.
- **Thread Safety**: Both `OnlineOrder` and `OfflineOrder` should be stateless or thread-safe, as they’re singleton beans.

If you need a variation (e.g., HTML form, multiple form fields, or error handling), let me know! 😊