---
notion_page_id: 3f5db6aa-17a8-8166-8a54-d9ba5b3a1a25
---
Let's see a **realistic Spring Boot 3.2+ HTTP Interface (@HttpExchange)** example.

---

# Scenario

We have:

```text
Order Service
    |
    | calls
    v
Customer Service
```

Customer Service exposes:

```http
GET /customers/101
```

returns:

```json
{
  "id":101,
  "name":"John",
  "email":"john@gmail.com"
}
```

---

# Step 1: DTO

```java
public record Customer(
        Long id,
        String name,
        String email
) {
}
```

---

# Step 2: Create HTTP Interface

```java
import org.springframework.web.service.annotation.GetExchange;
import org.springframework.web.service.annotation.HttpExchange;

@HttpExchange("/customers")
public interface CustomerClient {

    @GetExchange("/{id}")
    Customer getCustomer(Long id);
}
```

At this point:

```text
CustomerClient
```

is only an interface.

No implementation exists.

---

# Step 3: Create RestClient

```java
@Configuration
public class ClientConfig {

    @Bean
    RestClient restClient() {
        return RestClient.builder()
                .baseUrl("http://localhost:8081")
                .build();
    }
}
```

---

# Step 4: Create Proxy Factory

This is the magic part.

```java
@Bean
CustomerClient customerClient(RestClient restClient) {

    RestClientAdapter adapter =
            RestClientAdapter.create(restClient);

    HttpServiceProxyFactory factory =
            HttpServiceProxyFactory
                    .builderFor(adapter)
                    .build();

    return factory.createClient(CustomerClient.class);
}
```

What happens internally?

```mermaid
graph LR

A[CustomerClient Interface]

--> B[HttpServiceProxyFactory]

--> C[Generated Proxy]

--> D[RestClient]

--> E[Customer Service]
```

Spring generates the implementation dynamically.

---

# Step 5: Use It

```java
@Service
public class OrderService {

    private final CustomerClient customerClient;

    public OrderService(CustomerClient customerClient) {
        this.customerClient = customerClient;
    }

    public void createOrder() {

        Customer customer =
                customerClient.getCustomer(101L);

        System.out.println(customer.name());
    }
}
```

Notice:

```java
Customer customer =
        customerClient.getCustomer(101L);
```

Looks exactly like a local Java method call.

But internally:

```text
HTTP Request
↓
Customer Service
↓
JSON Response
↓
Customer Object
```

---

# Proper Version with PathVariable

In real projects you should write:

```java
@HttpExchange("/customers")
public interface CustomerClient {

    @GetExchange("/{id}")
    Customer getCustomer(
        @PathVariable Long id
    );
}
```

Exactly like a controller.

---

# POST Example

Suppose Customer Service exposes:

```http
POST /customers
```

---

DTO

```java
public record CustomerRequest(
        String name,
        String email
) {
}
```

---

HTTP Interface

```java
@HttpExchange("/customers")
public interface CustomerClient {

    @PostExchange
    Customer createCustomer(
            @RequestBody CustomerRequest request
    );
}
```

Usage:

```java
Customer customer =
        customerClient.createCustomer(
                new CustomerRequest(
                        "John",
                        "john@gmail.com"
                )
        );
```

---

# Query Parameter Example

API:

```http
GET /customers?city=Delhi
```

Interface:

```java
@GetExchange
List<Customer> findCustomers(
        @RequestParam String city
);
```

Usage:

```java
findCustomers("Delhi");
```

Generated request:

```http
GET /customers?city=Delhi
```

---

# Header Example

```java
@GetExchange("/{id}")
Customer getCustomer(
        @PathVariable Long id,
        @RequestHeader("Authorization")
        String token
);
```

Usage:

```java
customerClient.getCustomer(
        101L,
        "Bearer xyz"
);
```

---

# Reactive Version (Using WebClient)

If the underlying client is WebClient:

```java
@GetExchange("/{id}")
Mono<Customer> getCustomer(
        @PathVariable Long id
);
```

Now the flow becomes:

```text
CustomerClient
      ↓
HttpExchange
      ↓
WebClient
      ↓
Mono<Customer>
```

Reactive and non-blocking.

---

# Why People Like HTTP Interface

Compare.

### RestClient

```java
Customer customer =
    restClient.get()
              .uri("/customers/{id}", id)
              .retrieve()
              .body(Customer.class);
```

---

### HTTP Interface

```java
Customer customer =
    customerClient.getCustomer(id);
```

Much cleaner.

---

# Most Important Interview Point

HTTP Interface is **not the actual HTTP client**.

It is a:

```text
Declarative Client Layer
```

that sits on top of:

```text
RestClient
or
WebClient
```

Think of it like:

```text
Feign
   ↓
uses HTTP client

HttpExchange
   ↓
uses RestClient/WebClient
```

The interface is just a contract; the real HTTP work is still performed by RestClient or WebClient underneath.
Here’s a **complete working example of `@HttpExchange` in Spring 6** showing both the **client** and **server** sides:

---

## 📖 Step 1: Define the Contract Interface

```java
@HttpExchange("/users")
public interface UserApi {

    @GetExchange("/{id}")
    User getUser(@PathVariable Long id);

    @PostExchange
    User createUser(@RequestBody User user);
}
```

- `@HttpExchange("/users")` → base path for the API.
- `@GetExchange("/{id}")` → GET endpoint with path variable.
- `@PostExchange` → POST endpoint with request body.

---

## 📖 Step 2: Server Implementation

```java
@Controller
public class UserController implements UserApi {

    @Override
    public User getUser(Long id) {
        return new User(id, "Nav", "India");
    }

    @Override
    public User createUser(User user) {
        user.setId(101L);
        return user;
    }
}
```

- The controller **implements the interface**, ensuring contract consistency.
- No need to duplicate endpoint definitions — the interface drives both sides.

---

## 📖 Step 3: Client Proxy

```java
HttpServiceProxyFactory factory = HttpServiceProxyFactory.builder()
    .clientAdapter(WebClientAdapter.forClient(WebClient.create("http://localhost:8080")))
    .build();

UserApi client = factory.createClient(UserApi.class);

// Call endpoints
User u = client.getUser(1L); // GET /users/1
User created = client.createUser(new User(null, "Nav", "India")); // POST /users
```

- `HttpServiceProxyFactory` generates a proxy for the interface.
- Under the hood, it uses **WebClient** (or RestClient) to make HTTP calls.

---

## 📊 Why This Is Powerful

|Feature|Benefit|
|---|---|
|**Shared Contract**|Define once, use on both client & server|
|**Type Safety**|Compile-time validation of endpoints|
|**Adapters**|Works with WebClient (reactive) or RestClient (blocking)|
|**Microservices**|Perfect for teams sharing API contracts|

---

Nav, this example shows how **`@HttpExchange` eliminates duplication**: one interface drives both the **controller** and the **client proxy**. Would you like me to extend this into a **Mermaid diagram showing the flow (Client → Proxy → Server)** so you can visualize the request lifecycle more clearly?