---
notion_page_id: 3f5db6aa-17a8-8124-9400-c04fbb220ff3
---
Alright Nav, let’s simplify this so it clicks.

---

## 🔑 What `@HttpExchange` Is

- It’s a **Spring 6 annotation** used to declare HTTP endpoints on **interfaces**.
- Think of it as a **contract**: you describe the HTTP call (method, path, headers), and Spring can use that interface either:
    - On the **client side** → to generate a proxy that makes HTTP calls.
    - On the **server side** → to map incoming requests to controller methods.

It’s like `@RequestMapping`, but designed for **shared contracts** between client and server.

---

## 📊 Example: Shared API Contract

```java
@HttpExchange("/users")
public interface UserService {

    @GetExchange("/{id}")
    User getUser(@PathVariable Long id);

    @PostExchange
    User createUser(@RequestBody User user);
}
```

### Client Side

```java
HttpServiceProxyFactory factory = HttpServiceProxyFactory.builder()
    .clientAdapter(WebClientAdapter.forClient(WebClient.create("http://localhost:8080")))
    .build();

UserService userService = factory.createClient(UserService.class);
User u = userService.getUser(1L); // makes HTTP GET /users/1
```

### Server Side

```java
@Controller
public class UserController implements UserService {
    @Override
    public User getUser(Long id) { ... }

    @Override
    public User createUser(User user) { ... }
}
```

---

## 📊 Diagram

```mermaid
flowchart LR
    ClientInterface["@HttpExchange UserService"]
    Proxy["HttpServiceProxyFactory (client proxy)"]
    ServerController["Controller implementing UserService"]

    ClientInterface --> Proxy --> ServerController
```

---

## ✅ Why It’s Useful

- **Comparable to `@RequestMapping`**, but works on both sides.
- Lets you **define the API once** and reuse it for client and server.
- Perfect for **microservices**: one team defines the contract, others consume it without duplicating code.

---

So in short:

- `@RequestMapping` → server‑only mapping.
- `@HttpExchange` → shared contract usable by both client and server.

---

Would you like me to show you a **side‑by‑side comparison of `@RequestMapping` vs `@HttpExchange` with code snippets** so you can see exactly how they differ in usage?