---
notion_page_id: 3f5db6aa-17a8-81e7-83aa-d158cc615468
---
# Inter-Service Communication in Microservices — Complete Classification

The biggest confusion is that people mix **communication protocols**, **client libraries**, and **messaging systems** into one bucket.

A cleaner classification is:

```mermaid
graph TD

A[Inter Service Communication]

A --> B[Synchronous]
A --> C[Asynchronous]

B --> B1[REST over HTTP]
B --> B2[gRPC]
B --> B3[GraphQL]

B1 --> D1[RestTemplate]
B1 --> D2[RestClient]
B1 --> D3[WebClient]
B1 --> D4[OpenFeign]
B1 --> D5[HTTP Interface HttpExchange]
B1 --> D6[Java HttpClient]
B1 --> D7[Apache HttpClient]
B1 --> D8[OkHttp]

C --> E1[Kafka]
C --> E2[RabbitMQ]
C --> E3[ActiveMQ]
C --> E4[Amazon SQS]
C --> E5[Amazon SNS]
C --> E6[Event Bus]

A --> F[Supporting Components]

F --> F1[Service Discovery]
F --> F2[API Gateway]
F --> F3[Circuit Breaker]
F --> F4[Load Balancer]
F --> F5[Distributed Tracing]
```

---

# 1. REST Communication

REST is not a library.

REST is an architectural style.

Everything below is merely a way to call REST endpoints.

---

## RestTemplate

### Features

- Blocking
    
- Synchronous
    
- Traditional Spring HTTP client
    
- Simple API
    

### Advantages

- Easy to learn
    
- Mature
    
- Large ecosystem support
    

### Disadvantages

- Thread blocking
    
- Lower scalability
    
- No new feature investment from Spring
    

### Status

Legacy but still widely used in older projects.

---

## RestClient

(Spring 6.1+)

### Features

- Blocking
    
- Fluent API
    
- Successor to RestTemplate
    

### Advantages

- Cleaner syntax
    
- Modern API design
    
- Spring's future recommendation
    

### Disadvantages

- Still blocking
    
- Less mature ecosystem than RestTemplate
    

### Best For

Traditional Spring Boot applications that don't need reactive programming.

---

## WebClient

### Features

- Non-blocking
    
- Reactive
    
- Supports streaming
    
- Works with WebFlux
    

### Advantages

- High throughput
    
- Better resource utilization
    
- Scales under heavy traffic
    

### Disadvantages

- Steeper learning curve
    
- Reactive debugging can be difficult
    
- Overkill for simple CRUD systems
    

### Best For

High-volume systems.

---

## OpenFeign

### Features

- Declarative client
    
- Interface-based
    
- Integrates with Spring Cloud
    

### Advantages

- Minimal boilerplate
    
- Easy to read
    
- Service discovery integration
    

### Disadvantages

- Additional abstraction layer
    
- Less control over HTTP details
    

### Best For

Microservice environments with many REST calls.

---

## HTTP Interface / HTTP Exchange

### Features

- Interface-driven
    
- Native Spring implementation
    
- Generates HTTP clients automatically
    

### Advantages

- Type-safe
    
- Less code
    
- No Spring Cloud dependency
    

### Disadvantages

- Newer technology
    
- Smaller adoption than Feign
    

### Best For

Modern Spring Boot 3 applications.

---

## Java HttpClient

### Features

- Built into Java 11+
    
- Supports HTTP/1.1 and HTTP/2
    
- Sync and Async APIs
    

### Advantages

- No third-party dependency
    
- Lightweight
    
- Standard JDK solution
    

### Disadvantages

- More boilerplate
    
- Missing Spring ecosystem integration
    

### Best For

Pure Java applications.

---

## Apache HttpClient

### Features

- Mature HTTP library
    
- Connection pooling
    
- SSL customization
    
- Proxy support
    

### Advantages

- Highly configurable
    
- Enterprise proven
    

### Disadvantages

- More code
    
- External dependency
    

### Best For

Complex networking requirements.

---

## OkHttp

### Features

- Lightweight
    
- Efficient connection pooling
    
- HTTP/2 support
    

### Advantages

- Fast
    
- Small footprint
    
- Popular beyond Spring ecosystem
    

### Disadvantages

- Less integrated with Spring
    

### Best For

Performance-focused applications.

---

# 2. gRPC

## Features

- HTTP/2 based
    
- Protocol Buffers
    
- Binary serialization
    
- Bidirectional streaming
    

### Advantages

- Extremely fast
    
- Small payload size
    
- Strong contract enforcement
    
- Streaming support
    

### Disadvantages

- Harder debugging
    
- Less human-readable
    
- Browser limitations
    

### Best For

Internal microservice communication requiring low latency.

---

# 3. GraphQL

## Features

- Client requests exactly required fields
    
- Single endpoint
    

### Advantages

- Prevents over-fetching
    
- Flexible queries
    
- Ideal for frontend aggregation
    

### Disadvantages

- Complexity
    
- Caching challenges
    

### Best For

Frontend-to-backend communication.

---

# 4. Kafka

## Features

- Event streaming platform
    
- Pub/Sub model
    
- Persistent logs
    
- Replay capability
    

### Advantages

- Loose coupling
    
- High throughput
    
- Event replay
    
- Horizontal scalability
    

### Disadvantages

- Operational complexity
    
- Eventual consistency
    
- More infrastructure
    

### Best For

Event-driven architectures.

---

# 5. RabbitMQ

## Features

- Message broker
    
- Queue based
    
- Routing mechanisms
    
- Acknowledgements
    

### Advantages

- Reliable delivery
    
- Flexible routing
    
- Easy to understand
    

### Disadvantages

- Lower throughput than Kafka
    
- Not ideal for event replay
    

### Best For

Task processing.

---

# 6. ActiveMQ

## Features

- JMS compliant
    
- Traditional enterprise messaging
    

### Advantages

- Mature
    
- Enterprise integration
    

### Disadvantages

- Lower popularity in modern cloud-native systems
    

### Best For

Legacy enterprise applications.

---

# 7. Amazon SQS

## Features

- Fully managed queue
    
- AWS-native
    

### Advantages

- No server management
    
- Reliable
    
- Scalable
    

### Disadvantages

- AWS lock-in
    
- Limited advanced messaging features
    

### Best For

AWS microservices.

---

# 8. Amazon SNS

## Features

- Publish-subscribe service
    
- Fan-out messaging
    

### Advantages

- Easy broadcast messaging
    
- Fully managed
    

### Disadvantages

- AWS dependency
    

### Best For

Notification distribution.

---

# Supporting Technologies

These are not communication mechanisms themselves but are almost always discussed in interviews.

---

## Service Discovery

Examples:

- Netflix Eureka
    
- Consul
    

### Purpose

Find service instances dynamically.

### Advantage

No hardcoded URLs.

---

## API Gateway

Examples:

- Spring Cloud Gateway
    
- Kong
    

### Purpose

Single entry point.

### Advantage

Centralized security and routing.

---

## Circuit Breaker

Examples:

- Resilience4j
    
- Hystrix
    

### Purpose

Prevent cascading failures.

---

# What Is Actually Used Today?

For a modern Spring Boot microservice system:

|Layer|Most Common Choice|
|---|---|
|Sync Communication|RestClient / Feign|
|High Performance Sync|WebClient|
|Ultra Low Latency|gRPC|
|Async Communication|Kafka|
|Queue Processing|RabbitMQ|
|AWS Queue|SQS|
|Service Discovery|Eureka / Kubernetes|
|API Gateway|Spring Cloud Gateway|
|Fault Tolerance|Resilience4j|

For senior Java interviews, the strongest answer is:

> Inter-service communication is broadly classified into synchronous communication (REST, gRPC, GraphQL) and asynchronous communication (Kafka, RabbitMQ, ActiveMQ, SQS, SNS). REST communication can be implemented using clients such as RestClient, WebClient, OpenFeign, HTTP Interface, Java HttpClient, Apache HttpClient, and OkHttp. Modern Spring Boot applications typically use RestClient or Feign for synchronous calls and Kafka for asynchronous event-driven communication.