---
notion_page_id: 3f5db6aa-17a8-81d1-a849-c37b61579007
---
# RestClient Deep Dive (Spring Framework 6.1)

Before learning methods, understand **why RestClient exists**.

---

# Why Did Spring Introduce RestClient?

For many years Spring had:

```text
RestTemplate
```

Then Spring introduced:

```text
WebClient
```

But a problem appeared.

### RestTemplate

Pros:

- Simple
    
- Easy to use
    

Cons:

- Old API design
    
- Blocking
    
- Difficult to extend
    
- Maintenance mode
    

### WebClient

Pros:

- Reactive
    
- Modern API
    
- Powerful
    

Cons:

- Verbose for simple synchronous calls
    
- Requires understanding Mono/Flux
    
- Overkill for many CRUD applications
    

Spring noticed a gap:

```text
RestTemplate  -----------> Too old

WebClient     -----------> Too complex for simple sync calls
```

So they introduced:

```text
RestClient
```

---

# When Was RestClient Introduced?

Introduced in:

```text
Spring Framework 6.1
```

Released around:

```text
November 2023
```

Available in:

- Spring Boot 3.2+
    
- Spring Framework 6.1+
    

---

# Official Goal

Spring wanted:

```text
RestTemplate Simplicity
+
WebClient Fluent API
=
RestClient
```

---

# Positioning

```mermaid
graph LR

A[RestTemplate]
--> B[RestClient]
--> C[WebClient]

A -->|Simple but old| B

B -->|Modern sync client| C

C -->|Reactive client| D[High Scalability]
```

---

# Is RestClient Reactive?

No.

This is a very common interview question.

### RestClient

```text
Synchronous
Blocking
```

### WebClient

```text
Asynchronous
Reactive
Non-blocking
```

---

# Is RestClient a Replacement for WebClient?

No.

Different purposes.

|Requirement|Recommended|
|---|---|
|Simple HTTP call|RestClient|
|Reactive application|WebClient|
|High concurrency|WebClient|
|Traditional Spring MVC|RestClient|

---

# Is RestClient a Replacement for RestTemplate?

Yes.

This is the key message from Spring.

For new synchronous HTTP communication:

```text
Use RestClient
```

instead of:

```text
Use RestTemplate
```

---

# Major Advantages Over RestTemplate

---

## 1. Fluent API

RestTemplate:

```java
restTemplate.getForObject(...)
```

RestClient:

```java
restClient.get()
          .uri(...)
          .retrieve()
```

Much more readable.

---

## 2. Better Extensibility

Supports:

- Interceptors
    
- Request customization
    
- Error handling
    
- Filters
    

More naturally.

---

## 3. Consistent API Design

Looks very similar to:

```text
WebClient
```

This reduces learning effort.

Example:

```text
WebClient

get()
 uri()
 retrieve()
 bodyToMono()

RestClient

get()
 uri()
 retrieve()
 body()
```

Notice the similarity.

---

## 4. Modern Spring Investment

Spring team actively enhances:

```text
RestClient
```

while:

```text
RestTemplate
```

is only maintained.

---

## 5. Better Type Safety

Works nicely with:

- Generics
    
- Response extraction
    
- Typed responses
    

---

# Internal Architecture

RestClient is not a completely new HTTP engine.

Internally it can use:

```text
JDK HttpClient
Apache HttpClient
Jetty Client
Other ClientHttpRequestFactory implementations
```

Architecture:

```mermaid
graph LR

A[Application]

--> B[RestClient]

--> C[ClientHttpRequestFactory]

--> D[JDK HttpClient / Apache HttpClient]

--> E[Remote Service]
```

---

# Characteristics

|Feature|RestClient|
|---|---|
|Blocking|Yes|
|Reactive|No|
|Synchronous|Yes|
|Fluent API|Yes|
|Spring Recommended|Yes|
|Streaming|Limited|
|HTTP/2 Support|Depends on underlying client|
|Spring Boot Support|3.2+|

---

# Core Building Blocks

Every RestClient call follows:

```text
HTTP Method
      ↓
URI
      ↓
Headers
      ↓
Body
      ↓
Retrieve
      ↓
Convert Response
```

---

# HTTP Methods Supported

All standard HTTP methods.

```text
GET
POST
PUT
DELETE
PATCH
HEAD
OPTIONS
```

---

# Main Entry Methods

These are the methods interviewers expect you to know.

## HTTP Method Builders

```java
get()
post()
put()
patch()
delete()
head()
options()
method()
```

---

### Why method() Exists?

For custom HTTP methods.

Example:

```text
PROPFIND
TRACE
CUSTOM METHODS
```

---

# URI Configuration

```java
uri()
```

Used for:

```text
Path Variables
Query Parameters
Absolute URLs
Relative URLs
```

---

# Request Customization

## headers()

Add multiple headers.

---

## header()

Add single header.

---

## accept()

Specify accepted response types.

---

## contentType()

Specify request content type.

---

## body()

Attach request body.

---

# Response Retrieval

## retrieve()

Most commonly used.

Triggers HTTP call.

```text
Request Sent
Response Received
```

---

# Response Extraction

## body()

Return only response body.

Equivalent conceptually to:

```java
RestTemplate.getForObject()
```

---

## toEntity()

Return:

```text
Body
Headers
Status Code
```

Equivalent conceptually to:

```java
RestTemplate.getForEntity()
```

---

# Error Handling

RestTemplate:

```text
ResponseErrorHandler
```

RestClient:

```text
Status Handlers
```

Cleaner approach.

You can define:

```text
4xx handling
5xx handling
Custom exceptions
```

per request or globally.

---

# Interceptors

Supported through:

```text
ClientHttpRequestInterceptor
```

Common uses:

- Logging
    
- Security tokens
    
- Correlation IDs
    
- Tracing
    

---

# Timeouts

Can be configured through underlying HTTP client.

Typical settings:

```text
Connection Timeout
Read Timeout
```

---

# Authentication Support

Supports:

```text
Basic Auth
Bearer Token
OAuth2
Custom Headers
```

---

# Message Conversion

Same concept as RestTemplate.

Uses Spring's:

```text
HttpMessageConverter
```

Examples:

```text
JSON
XML
Byte Arrays
Form Data
Multipart Data
```

---

# Connection Pooling

Depends on underlying client.

Common production setup:

```text
RestClient
      ↓
Apache HttpClient
      ↓
Connection Pool
```

Benefits:

- Reuse connections
    
- Lower latency
    
- Better throughput
    

---

# Thread Safety

A configured RestClient instance is generally:

```text
Thread Safe
```

and is usually registered as:

```java
@Bean
```

singleton.

---

# Migration Path

Spring intentionally made migration easy.

```text
RestTemplate
      ↓
RestClient.create(restTemplate)
```

can reuse existing configuration.

This is a favorite Spring interview topic because it shows backward compatibility.

---

# Interview Questions

### Why was RestClient introduced?

To provide a modern synchronous HTTP client with a fluent API while replacing RestTemplate for new development.

---

### Is RestClient reactive?

No.

It is synchronous and blocking.

---

### RestClient vs RestTemplate?

|Feature|RestTemplate|RestClient|
|---|---|---|
|Recommended|No|Yes|
|Fluent API|No|Yes|
|New Features|No|Yes|
|Maintenance Mode|Yes|No|
|Modern Spring Support|Limited|Active|

---

### RestClient vs WebClient?

|Feature|RestClient|WebClient|
|---|---|---|
|Blocking|Yes|No|
|Reactive|No|Yes|
|Simplicity|High|Medium|
|Scalability|Moderate|High|
|Learning Curve|Easy|Higher|

---

### When should I choose RestClient?

Choose RestClient when:

- Using Spring MVC
    
- Making synchronous service calls
    
- Not using reactive programming
    
- Building typical enterprise CRUD microservices
    

That's the sweet spot where RestClient shines.

**RestClient is the modern synchronous HTTP client introduced in Spring Framework 6.1 and supported in Spring Boot 4.0+, designed to replace the now-deprecated RestTemplate. It offers a fluent, builder-based API similar to WebClient but remains blocking, making it ideal for traditional Spring MVC applications.** [Baeldung](https://www.baeldung.com/spring-boot-restclient) [docs.spring.io](https://docs.spring.io/spring-framework/reference/integration/rest-clients.html) [GeeksForGeeks](https://www.geeksforgeeks.org/advance-java/a-guide-to-restclient-in-spring-boot/)

---

## 🔑 Key Highlights of RestClient

- **Replacement for RestTemplate**: RestTemplate is deprecated; RestClient is the recommended synchronous alternative.
- **Fluent API**: Cleaner, chainable syntax inspired by WebClient, reducing boilerplate.
- **Blocking/Synchronous**: Waits for responses before continuing, unlike WebClient’s non-blocking model.
- **Spring Boot Starter**: Available via `spring-boot-starter-restclient` in Spring Boot 4.0+.
- **Thread-Safe**: A single RestClient instance can be reused across multiple threads.
- **Customization**: Supports interceptors, headers, cookies, API versioning, and error handling.

---

## ⚙️ Setup in Spring Boot

Add dependency in `pom.xml`:

```xml
<dependency>
  <groupId>org.springframework.boot</groupId>
  <artifactId>spring-boot-starter-restclient</artifactId>
  <version>4.0.5</version>
</dependency>
```

Or use it directly if you already include `spring-boot-starter-webmvc`.

---

## 📖 Usage Examples

### 1. **Basic GET Request**

```java
RestClient restClient = RestClient.create("https://api.example.com");
String response = restClient.get()
    .uri("/users/{id}", 101)
    .retrieve()
    .body(String.class);
```

### 2. **POST Request with JSON Body**

```java
UserDto user = new UserDto("Nav", "India");
UserDto created = restClient.post()
    .uri("/users")
    .body(user)
    .retrieve()
    .body(UserDto.class);
```

### 3. **Error Handling**

```java
String response = restClient.get()
    .uri("/resource")
    .retrieve()
    .onStatus(HttpStatus::is4xxClientError,
        res -> Mono.error(new RuntimeException("Client error")))
    .onStatus(HttpStatus::is5xxServerError,
        res -> Mono.error(new RuntimeException("Server error")))
    .body(String.class);
```

---

## 📊 Comparison Table

|**RestTemplate**|**RestClient**|**WebClient**|
|---|---|---|
|Deprecated|Modern replacement|Reactive alternative|
|Template API|Fluent API|Fluent API|
|Blocking|Blocking|Non-blocking|
|Verbose|Cleaner|Async, more complex|
|Spring 3.x–5.x|Spring 6.1+|Spring 5+|

---

## ⚠️ Risks & Trade-offs

- **Blocking nature**: Not suitable for high-throughput reactive systems; use WebClient instead.
- **New API adoption**: Requires migration from RestTemplate, but syntax is simpler.
- **Error handling**: Must be explicitly configured with `onStatus()` for robust resilience.

---

Nav, since you’re already exploring **transaction models and microservices**, RestClient is best when you want **simple synchronous calls** in Spring Boot 4+. For **reactive pipelines** or **distributed Saga workflows**, WebClient or HttpExchange may be more aligned. Would you like me to show a **Mermaid diagram comparing RestClient vs WebClient vs HttpExchange** for quick visualization?