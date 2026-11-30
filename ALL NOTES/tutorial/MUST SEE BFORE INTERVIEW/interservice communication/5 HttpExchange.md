---
notion_page_id: 3f5db6aa-17a8-8117-a406-fd487e9f0838
---
# HTTP Interface / @HttpExchange Deep Dive

This is one of the newest Spring technologies and many developers haven't used it yet, which makes it a good interview differentiator.

---

# Why Did Spring Create HTTP Interface?

Spring already had:

```text
RestTemplate
```

Then:

```text
WebClient
```

Then many teams adopted:

```text
OpenFeign
```

Problem:

### RestClient

Lots of code.

### WebClient

Lots of code.

### Feign

Requires Spring Cloud dependency.

Spring wanted:

```text
Feign Simplicity
+
Native Spring Support
=
HTTP Interface
```

---

# When Was It Introduced?

Introduced in:

```text
Spring Framework 6
```

Matured significantly in:

```text
Spring Framework 6.1
Spring Boot 3.2
```

---

# What Is HTTP Interface?

It's a way to define HTTP clients using interfaces.

You write:

```text
Java Interface
```

Spring generates:

```text
Runtime Implementation
```

Similar idea to Feign.

---

# Architecture

```mermaid
graph LR

A[Application]

--> B[HTTP Interface]

--> C[Spring Proxy]

--> D[RestClient/WebClient]

--> E[Remote Service]
```

Notice something important:

HTTP Interface is not actually the HTTP client.

It sits on top of:

- RestClient
    
- WebClient
    

---

# Key Components

## 1. @HttpExchange

Base annotation.

Defines:

```text
Remote API
```

---

## 2. Method-Level Annotations

Spring provides:

```text
@GetExchange
@PostExchange
@PutExchange
@PatchExchange
@DeleteExchange
```

Think of them as the client-side equivalent of:

```text
@GetMapping
@PostMapping
```

used in controllers.

---

# Characteristics

|Feature|HTTP Interface|
|---|---|
|Native Spring|Yes|
|Declarative|Yes|
|Interface Based|Yes|
|Blocking|Depends|
|Reactive|Depends|
|Spring Cloud Needed|No|
|Service Discovery|No Native Support|

---

# Biggest Interview Question

## Is HTTP Interface a Client?

Technically:

```text
No
```

It is:

```text
Client Abstraction
```

that delegates to:

```text
RestClient
or
WebClient
```

---

# Blocking vs Reactive

Depends on underlying implementation.

---

## Using RestClient

```text
HTTP Interface
      ↓
RestClient
      ↓
Blocking
```

---

## Using WebClient

```text
HTTP Interface
      ↓
WebClient
      ↓
Reactive
```

---

# Request Mapping Support

Supports:

```text
@PathVariable
@RequestParam
@RequestHeader
@RequestBody
```

Just like controllers.

---

# Return Types

Depends on backend client.

---

## Blocking

Returns:

```text
User
Order
String
ResponseEntity
```

---

## Reactive

Returns:

```text
Mono<User>
Flux<User>
```

---

# Why Is It Similar to Feign?

Because both use:

```text
Java Interface
```

and generate implementations.

---

# Internal Flow

```mermaid
graph TD

A[Business Service]

--> B[HTTP Interface]

--> C[Generated Proxy]

--> D[RestClient or WebClient]

--> E[Remote Service]
```

---

# Configuration

HTTP Interface itself has very little configuration.

Configuration happens on:

```text
RestClient
or
WebClient
```

which sits underneath.

---

# Timeouts

Configured on:

```text
RestClient
```

or

```text
WebClient
```

not directly on the interface.

---

# Error Handling

Delegated to underlying client.

---

## RestClient Backend

Uses:

```text
Status Handlers
```

---

## WebClient Backend

Uses:

```text
onStatus()
```

---

# Authentication

Usually configured globally through:

```text
RestClient Builder
WebClient Builder
```

Examples:

- JWT
    
- OAuth2
    
- Basic Auth
    

---

# Interceptors

Again delegated.

---

## RestClient

```text
ClientHttpRequestInterceptor
```

---

## WebClient

```text
ExchangeFilterFunction
```

---

# Advantages

## 1. Very Little Boilerplate

Comparable to Feign.

---

## 2. Native Spring

No Spring Cloud dependency.

---

## 3. Type Safe

Compiler validates method signatures.

---

## 4. Works with RestClient

Future-friendly Spring architecture.

---

## 5. Works with WebClient

Can become reactive.

---

# Disadvantages

## 1. New Technology

Adoption still growing.

---

## 2. Smaller Community

Compared to Feign.

---

## 3. No Built-in Service Discovery

Feign is stronger here.

---

## 4. No Native Load Balancing

Requires extra setup.

---

# HTTP Interface vs Feign

|Feature|HTTP Interface|Feign|
|---|---|---|
|Native Spring|✅|❌|
|Spring Cloud Required|❌|✅|
|Declarative|✅|✅|
|Interface Based|✅|✅|
|Service Discovery|❌|✅|
|Load Balancing|❌|✅|
|Reactive Support|✅|Limited|
|Future Direction|Strong|Still Popular|

---

# HTTP Interface vs RestClient

|Feature|HTTP Interface|RestClient|
|---|---|---|
|Interface Based|✅|❌|
|Boilerplate|Very Low|Medium|
|Flexibility|Medium|High|
|Declarative|✅|❌|

---

# HTTP Interface vs WebClient

|Feature|HTTP Interface|WebClient|
|---|---|---|
|Abstraction Level|High|Lower|
|Code Volume|Low|More|
|Reactive|Yes (if backed by WebClient)|Yes|
|Control|Less|More|

---

# Real-World Usage

Imagine:

```mermaid
graph TD

A[Order Service]

--> B[Customer Service]

--> C[Inventory Service]

--> D[Payment Service]
```

With Feign:

```text
Spring Cloud Dependency
```

required.

With HTTP Interface:

```text
Pure Spring Framework
```

solution.

That's why many Spring Boot 3.2+ teams are evaluating HTTP Interface as the long-term replacement for many Feign use cases.

---

# Interview Questions

### What is HTTP Interface?

A declarative HTTP client abstraction introduced in Spring Framework 6 that generates client implementations from interfaces.

---

### Is it a replacement for Feign?

Not officially, but many teams use it as a lightweight native alternative.

---

### Does it require Spring Cloud?

No.

---

### Can it be reactive?

Yes, when backed by WebClient.

---

### Can it be blocking?

Yes, when backed by RestClient.

---

### What is its biggest advantage?

Feign-like declarative programming without requiring Spring Cloud.

---

## Where We Are Now

We've covered the major Spring-level HTTP communication options:

```text
✓ RestTemplate
✓ RestClient
✓ WebClient
✓ OpenFeign
✓ HTTP Interface
```

The next logical step is to go **below Spring** and study:

```text
Java HttpClient
Apache HttpClient
OkHttp
```

because RestClient, WebClient, and sometimes Feign ultimately rely on lower-level HTTP engines underneath. Understanding those gives you the full picture of the HTTP stack.
**`@HttpExchange` is a Spring 6 annotation that lets you define HTTP API contracts directly on interfaces, usable by both client and server. It’s declarative, type‑safe, and designed to replace boilerplate around `RestTemplate`, `WebClient`, or Feign when you want a shared contract.**

---

## 🔑 Key Features

- **Shared Contract**: Define endpoints once, reuse on client and server.
- **Shortcut Annotations**: `@GetExchange`, `@PostExchange`, `@PutExchange`, `@DeleteExchange`.
- **Attributes**: Supports `url`, `method`, `headers`, `contentType`, `accept`.
- **Client Proxy**: Works with `HttpServiceProxyFactory` to generate clients.
- **Server Implementation**: Controllers or services can implement the interface.

---

## 📖 Example: Shared API Contract

### Interface

```java
@HttpExchange("/users")
public interface UserApi {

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

UserApi client = factory.createClient(UserApi.class);
User u = client.getUser(1L); // GET /users/1
```

### Server Side

```java
@Controller
public class UserController implements UserApi {
    @Override
    public User getUser(Long id) { ... }

    @Override
    public User createUser(User user) { ... }
}
```

---

## 📊 Comparison Table

|Feature|**RestClient**|**WebClient**|**FeignClient**|**HttpExchange**|
|---|---|---|---|---|
|Style|Fluent API|Reactive API|Declarative interface|Declarative contract|
|Blocking|Yes|Non-blocking|Blocking|Both (depends on adapter)|
|Boilerplate|Low|Medium|Lowest|Lowest|
|Streaming|No|Yes|No|Yes (via WebClient adapter)|
|Service Discovery|Manual|Manual|Built-in|Manual|
|Best Fit|MVC apps|Reactive pipelines|Spring Cloud microservices|Shared contracts across client/server|

---

## ⚠️ Risks & Trade-offs

- **Learning curve**: Newer API, less documentation compared to Feign/WebClient.
- **Adapter dependency**: Needs `HttpServiceProxyFactory` with WebClient or RestClient underneath.
- **Not a drop-in replacement**: Works best when designing contracts upfront, not retrofitting existing controllers.

---

## 📌 Real-world Scenarios

- **Use HttpExchange** when:
    - You want **one interface** reused by both client and server.
    - You’re building **microservices** with shared contracts.
    - You want **type safety** and avoid duplicating DTOs and endpoints.

---

Nav, since you’ve already explored **RestClient, WebClient, and Feign**, `@HttpExchange` is the **bridge**: it unifies contract definition and lets you plug in either blocking (`RestClient`) or reactive (`WebClient`) adapters. Would you like me to sketch a **Mermaid diagram showing the flow (Interface → Proxy Factory → Client → Server Implementation)** so you can visualize how HttpExchange ties both sides together?
Here’s a **Mermaid sequence diagram** that illustrates how **`@HttpExchange` works end-to-end** — from the interface definition, through the proxy factory, to the client call, and finally the server implementation:

```mermaid
sequenceDiagram
    participant Interface as UserApi Interface
    participant ProxyFactory as HttpServiceProxyFactory
    participant Client as Client Proxy
    participant Server as UserController (Server Impl)

    Interface->>ProxyFactory: Define contract with @HttpExchange
    ProxyFactory->>Client: Generate proxy implementation
    Client->>Server: Invoke method (e.g., getUser(1))
    Server-->>Client: Return response (User object)
    Client-->>Interface: Response mapped to DTO
```

This flow shows:

- **Interface** → defines the API contract with `@HttpExchange`.
- **ProxyFactory** → generates a client proxy using WebClient or RestClient adapter.
- **Client** → calls the remote service transparently.
- **Server** → implements the same interface, ensuring type safety and consistency.

---

Nav, this diagram makes it clear: **HttpExchange unifies client and server with one contract**, unlike Feign (client-only) or WebClient (manual calls). Would you like me to extend this visualization into a **side-by-side comparison diagram of Feign vs HttpExchange** so you can see how they differ in architecture?