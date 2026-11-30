---
notion_page_id: 3f5db6aa-17a8-8137-9687-fbbaf3a2c6c3
---
**Spring WebClient is the modern, non-blocking, reactive HTTP client in Spring WebFlux, designed to replace RestTemplate for asynchronous and streaming use cases. It works seamlessly in both reactive stacks and traditional servlet-based applications, making it versatile for microservices and APIs.**

---

## 🔑 Key Features of WebClient

- **Reactive & Non-blocking**: Built on Project Reactor (`Flux` and `Mono`), ideal for high-throughput systems.
- **Replacement for RestTemplate**: Recommended for new projects; RestTemplate is deprecated.
- **Fluent API**: Chainable methods for clean request/response handling.
- **Supports Both Async & Sync**: Can block for results in servlet apps, but shines in reactive pipelines.
- **Streaming Support**: Handles continuous data streams (e.g., Kafka, SSE).
- **Customizable**: Filters, interceptors, codecs, and pluggable HTTP clients (Netty, Jetty, Apache).

---

## ⚙️ Setup in Spring Boot

Add dependency in `pom.xml`:

```xml
<dependency>
  <groupId>org.springframework.boot</groupId>
  <artifactId>spring-boot-starter-webflux</artifactId>
</dependency>
```

Configure a bean:

```java
@Bean
public WebClient webClient(WebClient.Builder builder) {
    return builder.baseUrl("https://api.example.com").build();
}
```

---

## 📖 Usage Examples

### 1. **GET Request**

```java
Mono<User> userMono = webClient.get()
    .uri("/users/{id}", 101)
    .retrieve()
    .bodyToMono(User.class);
```

### 2. **POST Request**

```java
Mono<User> createdUser = webClient.post()
    .uri("/users")
    .bodyValue(new User("Nav", "India"))
    .retrieve()
    .bodyToMono(User.class);
```

### 3. **Streaming with Flux**

```java
Flux<Message> messages = webClient.get()
    .uri("/stream/messages")
    .retrieve()
    .bodyToFlux(Message.class);
```

---

## 📊 Comparison Table

|**RestTemplate**|**RestClient**|**WebClient**|
|---|---|---|
|Deprecated|Blocking replacement|Reactive replacement|
|Template API|Fluent API|Fluent API|
|Blocking|Blocking|Non-blocking|
|Limited streaming|No streaming|Full streaming|
|Spring 3–5|Spring 6.1+|Spring 5+|

---

## ⚠️ Risks & Trade-offs

- **Blocking misuse**: Using `.block()` in reactive pipelines negates benefits.
- **Complexity**: Requires understanding of `Mono` and `Flux`.
- **Error handling**: Must configure `onStatus()` or `exchangeToMono()` for resilience.
- **Threading model**: Misuse can lead to thread starvation if blocking calls are mixed with reactive flows.

---

## 📌 Real-world Scenarios

- **Use WebClient** for:
    - Calling external APIs in microservices.
    - Streaming data (chat, IoT, SSE).
    - Reactive pipelines with `Flux`/`Mono`.
- **Use RestClient** for synchronous, blocking calls in MVC apps.
- **Use HttpExchange** for declarative API contracts in Spring 6+.

---

Nav, since you’re already studying **Flux/Mono** and **transaction models**, WebClient is the perfect bridge: it lets you consume APIs reactively with `Flux` and `Mono`. Would you like me to show a **visual diagram comparing RestClient vs WebClient vs HttpExchange** so you can quickly map their use cases?

 WebClient Deep Dive

Before learning methods, understand **why WebClient was created**.

---

# Why Did Spring Introduce WebClient?

Before Spring 5, Spring only had:

```text
RestTemplate
```

Problem:

```text
One Request
      |
One Thread
      |
Wait for Response
```

If 1000 requests come:

```text
1000 Requests
      |
1000 Threads Waiting
```

Most of those threads are doing absolutely nothing except waiting for network I/O.

This leads to:

- High memory consumption
    
- Context switching overhead
    
- Poor scalability
    

To solve this, Spring introduced:

```text
WebClient
```

as part of:

```text
Spring WebFlux
```

in Spring Framework 5.

---

# When Did WebClient Come?

|Item|Value|
|---|---|
|Introduced|Spring Framework 5|
|Release Year|2017|
|Module|Spring WebFlux|
|Status|Actively Recommended|

---

# Main Goal

Move from:

```text
Thread Per Request
```

to

```text
Event Loop
```

architecture.

---

# Traditional RestTemplate Architecture

```mermaid
graph TD

A[Request 1] --> T1[Thread 1 Waiting]
B[Request 2] --> T2[Thread 2 Waiting]
C[Request 3] --> T3[Thread 3 Waiting]
D[Request 1000] --> T1000[Thread 1000 Waiting]
```

---

# WebClient Architecture

```mermaid
graph TD

A[1000 Requests]
    |
    v
B[Event Loop]

B --> C[Non Blocking I/O]

C --> D[Callbacks when Response Arrives]
```

A small number of threads can manage thousands of requests.

---

# What Exactly Is WebClient?

WebClient is:

```text
HTTP Client
```

used for:

- REST APIs
    
- Service-to-service communication
    
- External API integrations
    

Just like:

- RestTemplate
    
- RestClient
    
- Feign
    

but designed for:

```text
Reactive Programming
```

---

# Core Characteristics

|Feature|WebClient|
|---|---|
|Blocking|No|
|Non Blocking|Yes|
|Reactive|Yes|
|Async|Yes|
|Streaming|Yes|
|HTTP/2|Yes|
|Recommended|Yes|

---

# Biggest Interview Question

## Is WebClient Asynchronous?

Yes.

---

## Is WebClient Reactive?

Yes.

---

## Is WebClient Non-Blocking?

Yes.

---

## Is WebClient Always Non-Blocking?

No.

You can force it to block.

Example:

```java
.block()
```

Then:

```text
WebClient
+
block()
=
Blocking Client
```

You lose the advantages.

---

# Internal Architecture

```mermaid
graph LR

A[Application]

--> B[WebClient]

--> C[Reactor Netty]

--> D[Event Loop]

--> E[Remote Service]
```

Default engine:

```text
Reactor Netty
```

---

# What Is Reactor?

Spring WebFlux is built on:

Project Reactor

Two important types:

```text
Mono
Flux
```

---

# Mono

Represents:

```text
0 or 1 Result
```

Examples:

```text
Single User
Single Order
Single Response
```

Think:

```text
Future<User>
```

but reactive.

---

# Flux

Represents:

```text
0 to N Results
```

Examples:

```text
List of Users
Stream of Events
Kafka Messages
```

---

# Mental Model

```text
RestTemplate
      ↓
User

WebClient
      ↓
Mono<User>
```

The value may arrive later.

---

# Request Lifecycle

```mermaid
graph LR

A[Send Request]

--> B[Return Mono Immediately]

--> C[Thread Released]

--> D[Response Arrives]

--> E[Mono Completed]
```

Notice:

```text
Thread does NOT wait
```

This is the whole point.

---

# WebClient Builder

WebClient is usually created through:

```text
Builder Pattern
```

because configuration is immutable after creation.

---

# Main HTTP Methods

WebClient supports all standard methods.

```text
get()
post()
put()
patch()
delete()
head()
options()
method()
```

Exactly like RestClient.

---

# URI Configuration

Used through:

```text
uri()
```

Supports:

- Path Variables
    
- Query Parameters
    
- Dynamic URLs
    

---

# Request Headers

Methods:

```text
header()
headers()
accept()
contentType()
```

---

# Request Body

Methods:

```text
body()
bodyValue()
```

Supports:

- JSON
    
- XML
    
- Multipart
    
- Form Data
    

---

# Response Processing

Most important method:

```text
retrieve()
```

This starts response processing.

---

# Response Extraction Methods

### bodyToMono()

Single object.

```text
Mono<User>
```

---

### bodyToFlux()

Multiple objects.

```text
Flux<User>
```

---

# exchangeToMono()

Advanced response handling.

Gives access to:

```text
Status
Headers
Body
```

before conversion.

---

# retrieve() vs exchangeToMono()

### retrieve()

Simple cases.

```text
Body Only
```

---

### exchangeToMono()

Advanced cases.

```text
Body
Headers
Status Code
```

---

# Error Handling

### onStatus()

Handle:

```text
4xx
5xx
```

responses.

Equivalent idea to:

```text
ResponseErrorHandler
```

in RestTemplate.

---

# Timeouts

Configured at Reactor Netty level.

Common settings:

```text
Connection Timeout
Read Timeout
Write Timeout
```

---

# Authentication

Supports:

```text
Basic Auth
Bearer Token
OAuth2
JWT
Custom Headers
```

---

# Filters

Equivalent to interceptors.

Called:

```text
ExchangeFilterFunction
```

Uses:

- Logging
    
- Security
    
- Tracing
    
- Correlation IDs
    

---

# Streaming Support

One of WebClient's biggest strengths.

Example:

```text
Server Sent Events
Live Data Streams
Market Data
Notification Streams
```

RestTemplate cannot do this efficiently.

---

# Backpressure

Very important reactive concept.

Suppose producer sends:

```text
10000 messages/sec
```

Consumer can handle:

```text
100 messages/sec
```

Without backpressure:

```text
Memory Explosion
```

With Reactor:

```text
Consumer controls flow
```

This is a major advantage over traditional models.

---

# Thread Usage Comparison

## RestTemplate

```text
1000 Requests
      |
1000 Waiting Threads
```

---

## WebClient

```text
1000 Requests
      |
4-20 Event Loop Threads
```

Huge difference.

---

# Advantages

## 1. Non-Blocking

Most important advantage.

---

## 2. Better Scalability

Handles far more concurrent requests.

---

## 3. Lower Memory Usage

Fewer threads.

---

## 4. Streaming Support

SSE and reactive streams.

---

## 5. HTTP/2 Friendly

Works very well with modern protocols.

---

## 6. Reactive Ecosystem

Integrates with:

- Reactor
    
- WebFlux
    
- RSocket
    
- Kafka reactive libraries
    

---

# Disadvantages

## 1. Learning Curve

Need to understand:

- Mono
    
- Flux
    
- Reactive Streams
    

---

## 2. Harder Debugging

Call stacks are more complex.

---

## 3. Overkill for CRUD Apps

Many enterprise applications don't need reactive programming.

---

## 4. Mixing Blocking Calls Is Dangerous

Example:

```java
.block()
```

can destroy scalability benefits.

---

# Thread Safety

A configured WebClient instance is:

```text
Thread Safe
```

and typically registered as a singleton bean.

---

# Real-World Usage

### Typical Enterprise CRUD System

```text
RestClient
```

Often enough.

---

### High Traffic Gateway

```text
WebClient
```

Excellent choice.

---

### Notification Platform

Like the notification system you've been studying:

```text
Notification Service
        |
        |---- User Service
        |
        |---- Template Service
        |
        |---- Preference Service
```

If thousands of notifications are processed concurrently, WebClient helps avoid thread exhaustion while calling multiple downstream services.

---

# Interview Comparison

|Feature|RestTemplate|RestClient|WebClient|
|---|---|---|---|
|Blocking|Yes|Yes|No|
|Reactive|No|No|Yes|
|Async|No|No|Yes|
|Streaming|No|Limited|Yes|
|Scalability|Medium|Medium|High|
|Recommended|Legacy|Yes|Yes|
|Learning Curve|Easy|Easy|Higher|

## When Should You Choose WebClient?

Choose WebClient when:

- High concurrency is expected
    
- Reactive architecture is used
    
- Streaming is required
    
- Throughput is more important than simplicity
    
- Building API gateways or high-scale microservices
    

Choose RestClient when:

- Traditional Spring MVC application
    
- Simple service-to-service calls
    
- No reactive requirements
    
- Team wants straightforward synchronous programming
    

The next logical topic after WebClient is **OpenFeign**, because that's what many Spring Boot microservice teams use for day-to-day inter-service communication even though internally it's still making HTTP calls.
Perfect, let’s break down **WebClient URI configuration, request methods, and advanced features** step by step with examples.

---

## 🌐 URI Configuration with `uri()`

WebClient’s `uri()` method supports:

- **Path Variables**
- **Query Parameters**
- **Dynamic URLs**

### Example

```java
Mono<User> userMono = webClient.get()
    .uri(uriBuilder -> uriBuilder
        .path("/users/{id}")
        .queryParam("active", true)
        .build(101))
    .retrieve()
    .bodyToMono(User.class);
```

Here:

- `path("/users/{id}")` → path variable substitution
- `queryParam("active", true)` → query parameter
- `build(101)` → dynamic value injection

---

## 📦 Methods for Request Body & Response

- **body()** → accepts `Publisher` (Flux/Mono) for streaming request body.
- **bodyValue()** → simpler, for single object payloads.
- **bodyToMono()** → convert response body to `Mono<T>`.
- **bodyToFlux()** → convert response body to `Flux<T>`.
- **retrieve()** → simplified response handling, auto error mapping.
- **exchangeToMono()** → gives full `ClientResponse` for custom handling.

### Example

```java
Mono<User> createdUser = webClient.post()
    .uri("/users")
    .bodyValue(new User("Nav", "India"))
    .retrieve()
    .bodyToMono(User.class);
```

---

## ⚠️ Error Handling

- **onStatus()** → handle HTTP error codes.

```java
Mono<User> userMono = webClient.get()
    .uri("/users/999")
    .retrieve()
    .onStatus(HttpStatus::is4xxClientError,
        response -> Mono.error(new RuntimeException("Client error")))
    .onStatus(HttpStatus::is5xxServerError,
        response -> Mono.error(new RuntimeException("Server error")))
    .bodyToMono(User.class);
```

---

## ⏱️ Timeouts

Configure via `HttpClient`:

```java
HttpClient httpClient = HttpClient.create()
    .responseTimeout(Duration.ofSeconds(5));

WebClient webClient = WebClient.builder()
    .clientConnector(new ReactorClientHttpConnector(httpClient))
    .build();
```

---

## 🔐 Authentication

- **Basic Auth**

```java
WebClient webClient = WebClient.builder()
    .baseUrl("https://api.example.com")
    .defaultHeaders(headers -> headers.setBasicAuth("user", "password"))
    .build();
```

- **Bearer Token**

```java
webClient.get()
    .uri("/secure")
    .headers(h -> h.setBearerAuth("jwt-token"))
    .retrieve()
    .bodyToMono(String.class);
```

---

## 📡 Streaming Support & Backpressure

- **Streaming with Flux**

```java
Flux<Message> messages = webClient.get()
    .uri("/stream/messages")
    .retrieve()
    .bodyToFlux(Message.class);
```

- **Backpressure**: Flux supports `limitRate()` or `take()` to control consumption.

```java
messages.limitRate(10).subscribe(System.out::println);
```

---

## 📊 Summary Table

|Feature|Example Method|Use Case|
|---|---|---|
|**Path Variables**|`.uri("/users/{id}", 101)`|Dynamic resource access|
|**Query Parameters**|`.queryParam("active", true)`|Filtering requests|
|**bodyValue()**|`.bodyValue(new User(...))`|Simple JSON payload|
|**body()**|`.body(Flux.just(...))`|Streaming payload|
|**bodyToMono()**|`.bodyToMono(User.class)`|Single response|
|**bodyToFlux()**|`.bodyToFlux(User.class)`|Multiple responses|
|**retrieve()**|`.retrieve().bodyToMono(...)`|Simplified response|
|**exchangeToMono()**|`.exchangeToMono(...)`|Full response control|
|**onStatus()**|`.onStatus(...)`|Error handling|
|**Timeouts**|`responseTimeout(Duration.ofSeconds(5))`|Prevent hanging calls|
|**Authentication**|`.setBearerAuth("token")`|Secure APIs|
|**Streaming**|`.bodyToFlux(...)`|Continuous data|
|**Backpressure**|`.limitRate(10)`|Flow control|

---

Nav, since you’re diving deep into **Flux/Mono** and **WebClient**, this is the perfect playground to connect your **RxJS async pipe knowledge** with **Spring reactive pipelines**. Would you like me to create a **Mermaid sequence diagram showing WebClient request flow (uri → retrieve → bodyToMono/Flux → error handling)** so you can visualize the lifecycle clearly?