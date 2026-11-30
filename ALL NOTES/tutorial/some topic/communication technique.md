---
notion_page_id: 3f5db6aa-17a8-8124-8865-c5315ff3f8ee
---
Good catch, Nav — let’s include **RestClient** in the comparison.

Spring 6 introduced **`RestClient`** as a modern replacement for `RestTemplate`. It’s still imperative (blocking) but has a cleaner, fluent API. However, it’s **not declarative** like `@HttpExchange`.

---

## 📊 Side‑by‑Side Comparison

|Approach|Style|Boilerplate|Status|
|---|---|---|---|
|**RestTemplate**|Imperative, manual calls|High|Deprecated|
|**RestClient**|Imperative, fluent builder|Medium|Active (Spring 6)|
|**WebClient**|Reactive, manual calls|Medium|Active|
|**FeignClient**|Declarative, external lib|Low|Popular but external|
|**HttpExchange**|Declarative, native to Spring|Lowest|Recommended (Spring 6+)|

---

## ⚙️ Example: Same Call Across Approaches

### RestTemplate (old)

```java
RestTemplate restTemplate = new RestTemplate();
UserDto user = restTemplate.getForObject("http://localhost:8080/users/1", UserDto.class);
```

### RestClient (Spring 6)

```java
RestClient restClient = RestClient.create("http://localhost:8080");
UserDto user = restClient.get()
        .uri("/users/{id}", 1)
        .retrieve()
        .body(UserDto.class);
```

### WebClient (reactive)

```java
WebClient webClient = WebClient.create("http://localhost:8080");
UserDto user = webClient.get()
        .uri("/users/{id}", 1)
        .retrieve()
        .bodyToMono(UserDto.class)
        .block();
```

### FeignClient (external)

```java
@FeignClient(name = "user-service", url = "http://localhost:8080")
public interface UserClient {
    @GetMapping("/users/{id}")
    UserDto getUser(@PathVariable Long id);
}
```

### HttpExchange (Spring 6, declarative)

```java
@HttpExchange("/users")
public interface UserApi {
    @GetExchange("/{id}")
    UserDto getUser(Long id);
}

// Usage
UserDto user = userApi.getUser(1L);
```

---

## ✅ Summary

- **RestClient** is the modern imperative replacement for `RestTemplate`.
- **WebClient** is reactive, for async/non‑blocking calls.
- **FeignClient** is declarative but external.
- **HttpExchange** is declarative and **native to Spring**, replacing FeignClient and reducing boilerplate compared to RestClient/WebClient.

---

So:

- If you want **imperative but modern** → use **RestClient**.
- If you want **reactive** → use **WebClient**.
- If you want **declarative contracts** → use **HttpExchange**.

---

Would you like me to prepare a **migration cheat‑sheet** showing how to move from `RestTemplate → RestClient → HttpExchange` step by step, so you can see the evolution and know when to pick each?

Alright Nav, here’s a **migration cheat‑sheet** showing how the same API call evolves across the different Spring HTTP client approaches — from the old `RestTemplate` to the modern `RestClient`, and finally to the declarative `@HttpExchange`.

---

## 📊 Migration Cheat‑Sheet

### 1. **RestTemplate** (Legacy, Deprecated)

```java
RestTemplate restTemplate = new RestTemplate();
UserDto user = restTemplate.getForObject("http://localhost:8080/users/{id}", UserDto.class, 1L);
```

- Imperative, verbose.
- Lots of boilerplate.
- Deprecated in Spring 6.

---

### 2. **RestClient** (Spring 6, Imperative Replacement)

```java
RestClient restClient = RestClient.create("http://localhost:8080");
UserDto user = restClient.get()
        .uri("/users/{id}", 1L)
        .retrieve()
        .body(UserDto.class);
```

- Cleaner, fluent API.
- Still imperative (blocking).
- Recommended if you want synchronous calls.

---

### 3. **WebClient** (Reactive, Non‑Blocking)

```java
WebClient webClient = WebClient.create("http://localhost:8080");
UserDto user = webClient.get()
        .uri("/users/{id}", 1L)
        .retrieve()
        .bodyToMono(UserDto.class)
        .block(); // block for demo, but usually async
```

- Reactive style.
- Best for high‑throughput, async microservices.
- More boilerplate than RestClient.

---

### 4. **FeignClient** (Spring Cloud, External Dependency)

```java
@FeignClient(name = "user-service", url = "http://localhost:8080")
public interface UserClient {
    @GetMapping("/users/{id}")
    UserDto getUser(@PathVariable Long id);
}
```

- Declarative.
- Requires Spring Cloud OpenFeign dependency.
- Widely used, but external to Spring Framework core.

---

### 5. **HttpExchange** (Spring 6+, Declarative, Native)

```java
@HttpExchange("/users")
public interface UserApi {
    @GetExchange("/{id}")
    UserDto getUser(Long id);
}

// Usage
HttpServiceProxyFactory factory = HttpServiceProxyFactory.builder(
        WebClientAdapter.forClient(WebClient.create("http://localhost:8080"))
).build();

UserApi userApi = factory.createClient(UserApi.class);
UserDto user = userApi.getUser(1L);
```

- Declarative, type‑safe.
- Native to Spring Framework 6.
- Replaces FeignClient without extra dependency.
- Same interface can be used on **client and server**.

---

## ✅ Rule of Thumb

- **RestClient** → modern imperative replacement for RestTemplate.
- **WebClient** → reactive, async.
- **HttpExchange** → declarative, contract‑driven, recommended for microservices.

---

Nav, would you like me to prepare a **Mermaid timeline diagram** showing the evolution (`RestTemplate → RestClient → WebClient → FeignClient → HttpExchange`) so you can visually drop it into your Obsidian notes as a quick reference?