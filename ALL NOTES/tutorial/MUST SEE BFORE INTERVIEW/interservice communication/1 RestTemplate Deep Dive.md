---
notion_page_id: 3f5db6aa-17a8-816e-a26c-fa1ac30b7876
---
# RestTemplate Deep Dive

If an interviewer spends 20 minutes on RestTemplate, these are the areas they usually explore:

1. What is RestTemplate?
    
2. How do you configure it?
    
3. What methods does it provide?
    
4. How do you customize it?
    
5. How do you handle errors?
    
6. How do you configure timeouts?
    
7. How do you add headers?
    
8. How do you add interceptors?
    
9. How do you use connection pooling?
    
10. What are its limitations?
    

---

# What is RestTemplate?

`RestTemplate` is Spring's synchronous HTTP client used to consume REST APIs.

It abstracts away:

```text
HttpURLConnection
Socket
TCP
HTTP Request Creation
HTTP Response Parsing
```

and provides a convenient API.

---

# Can We Configure It As a Bean?

Yes. In real projects, you almost never create it with:

```java
new RestTemplate();
```

Instead:

```java
@Configuration
public class RestTemplateConfig {

    @Bean
    public RestTemplate restTemplate() {
        return new RestTemplate();
    }
}
```

Usage:

```java
@Service
public class UserService {

    private final RestTemplate restTemplate;

    public UserService(RestTemplate restTemplate) {
        this.restTemplate = restTemplate;
    }
}
```

Benefits:

- Single instance
    
- Centralized configuration
    
- Easier testing
    
- Easier customization
    

---

# Core Methods of RestTemplate

Think of these in three categories.

---

## Category 1: GET Operations

### getForObject()

Returns only body.

```java
User user =
        restTemplate.getForObject(
                url,
                User.class);
```

Response:

```json
{
  "id":1,
  "name":"John"
}
```

Mapped directly to:

```java
User
```

---

### getForEntity()

Returns entire HTTP response.

```java
ResponseEntity<User> response =
        restTemplate.getForEntity(
                url,
                User.class);
```

Access:

```java
response.getBody();
response.getStatusCode();
response.getHeaders();
```

---

# Category 2: POST Operations

### postForObject()

```java
User user =
        restTemplate.postForObject(
                url,
                request,
                User.class);
```

Returns body.

---

### postForEntity()

```java
ResponseEntity<User> response =
        restTemplate.postForEntity(
                url,
                request,
                User.class);
```

Returns full response.

---

### postForLocation()

Used when API returns:

```http
Location: /users/101
```

```java
URI location =
        restTemplate.postForLocation(
                url,
                request);
```

Returns only URI.

---

# Category 3: PUT / DELETE

### put()

```java
restTemplate.put(url, request);
```

No response body.

---

### delete()

```java
restTemplate.delete(url);
```

Deletes resource.

---

# Generic Method

## exchange()

Most important method for interviews.

Supports:

- GET
    
- POST
    
- PUT
    
- PATCH
    
- DELETE
    
- Headers
    
- Query params
    

Everything.

---

Example structure:

```java
ResponseEntity<User> response =
        restTemplate.exchange(
                url,
                HttpMethod.GET,
                entity,
                User.class);
```

Many companies standardize on `exchange()` because it handles every scenario.

---

# Why exchange() is Powerful

Because it supports:

```text
Headers
Authentication
Custom HTTP methods
ResponseEntity
Generic Types
```

---

# Handling Headers

Create headers:

```java
HttpHeaders headers =
        new HttpHeaders();
```

Add values:

```java
headers.set("Authorization",
            "Bearer token");
```

```java
headers.setContentType(
        MediaType.APPLICATION_JSON);
```

Wrap request:

```java
HttpEntity<?> entity =
        new HttpEntity<>(headers);
```

Pass into:

```java
exchange()
```

---

# HttpEntity

Represents:

```text
Headers
+
Body
```

Example:

```java
HttpEntity<UserRequest> request =
        new HttpEntity<>(
                userRequest,
                headers);
```

---

# ResponseEntity

Represents:

```text
Status Code
Headers
Body
```

Example:

```java
ResponseEntity<User> response
```

Contains:

```java
response.getBody();
response.getHeaders();
response.getStatusCode();
```

---

# Timeout Configuration

Very common interview question.

Default:

```text
Infinite waiting
```

Bad idea.

---

Example configuration:

```java
@Bean
public RestTemplate restTemplate() {

    SimpleClientHttpRequestFactory factory =
            new SimpleClientHttpRequestFactory();

    factory.setConnectTimeout(5000);
    factory.setReadTimeout(5000);

    return new RestTemplate(factory);
}
```

---

# What is Connect Timeout?

Time allowed to establish connection.

```text
Client -----> Server
```

Example:

```text
5 seconds
```

No connection?

Fail.

---

# What is Read Timeout?

Connection established.

Waiting for response.

```text
Client ----> Server

Connected

Waiting for response...
```

After timeout:

Exception thrown.

---

# Error Handling

Default behavior:

```text
4xx -> Exception

5xx -> Exception
```

---

Example exceptions:

```java
HttpClientErrorException
```

for

```text
400
401
403
404
```

---

```java
HttpServerErrorException
```

for

```text
500
502
503
```

---

# Custom Error Handler

Implement:

```java
ResponseErrorHandler
```

Example:

```java
public class CustomErrorHandler
        implements ResponseErrorHandler {
}
```

Register:

```java
restTemplate.setErrorHandler(
        new CustomErrorHandler());
```

Used heavily in enterprise systems.

---

# Interceptors

Very important.

Equivalent to filters for outgoing requests.

---

Use cases:

- Logging
    
- Authentication
    
- Correlation IDs
    
- Tracing
    

---

Implement:

```java
ClientHttpRequestInterceptor
```

Example:

```java
public class LoggingInterceptor
        implements ClientHttpRequestInterceptor {
}
```

Register:

```java
restTemplate.getInterceptors()
            .add(
               new LoggingInterceptor());
```

---

Flow

```mermaid
graph LR

A[Request]
--> B[Interceptor]

B --> C[Remote Service]

C --> D[Interceptor]

D --> E[Response]
```

---

# Message Converters

Used for serialization.

Example:

```text
Java Object
     ↕
JSON
```

Spring uses:

```java
MappingJackson2HttpMessageConverter
```

internally.

---

View converters:

```java
restTemplate.getMessageConverters();
```

Add custom:

```java
restTemplate.getMessageConverters()
            .add(converter);
```

---

# Authentication

## Basic Auth

```java
headers.setBasicAuth(
        username,
        password);
```

---

## Bearer Token

```java
headers.setBearerAuth(token);
```

Usually done via interceptor.

---

# Connection Pooling

By default:

```text
New Connection
for every request
```

Not ideal.

Enterprise applications use:

```text
Apache HttpClient
```

underneath.

---

Configuration:

```java
PoolingHttpClientConnectionManager
```

provides:

```text
Connection Reuse
Connection Pooling
Better Throughput
```

Architecture:

```mermaid
graph LR

A[RestTemplate]
--> B[Apache HttpClient]

B --> C[Connection Pool]

C --> D[Remote Services]
```

---

# Thread Safety

Interview favorite.

### Is RestTemplate thread-safe?

Generally:

```text
YES
```

After configuration is complete.

Because:

```text
Stateless
Immutable usage pattern
```

A singleton bean is common.

---

# Testing RestTemplate

Spring provides:

```java
MockRestServiceServer
```

Allows mocking remote APIs.

Useful for unit tests.

---

# Real-World Enterprise Configuration

Typical production setup:

```text
RestTemplate Bean
    +
Apache HttpClient
    +
Connection Pool
    +
Timeouts
    +
Logging Interceptor
    +
Tracing Interceptor
    +
Custom Error Handler
    +
Retry Mechanism
```

This is usually what you'll see in older Spring Boot microservice systems before teams migrated to **RestClient**, **WebClient**, or **OpenFeign**.