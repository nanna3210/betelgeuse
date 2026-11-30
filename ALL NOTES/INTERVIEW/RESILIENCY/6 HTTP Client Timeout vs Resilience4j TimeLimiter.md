---
notion_page_id: 3f5db6aa-17a8-81b2-9c3e-eb52cbb013f3
---
Excellent. This is actually one of the **most misunderstood topics** in Spring Boot interviews.

I've interviewed developers with **8–10 years of experience** who believed:

> "Resilience4j TimeLimiter is used to configure HTTP timeouts."

**That is incorrect.**

There are **two completely different timeout mechanisms**.

---

# Chapter 4.1 — HTTP Client Timeout vs Resilience4j TimeLimiter

This chapter alone will probably clear up years of confusion.

---

# First, Let's Understand the Architecture

Suppose Payment Service calls Fraud Service.

```text
                    Payment Service

                          |
                          |

                    PaymentService.java

                          |

                  Resilience4j TimeLimiter

                          |

                Spring RestClient/WebClient

                          |

                  Apache HttpClient

                          |

                         TCP

                          |

                     Fraud Service
```

Notice carefully.

There are **multiple layers**.

Each layer can have its own timeout.

---

# What Happens When You Call Another Service?

Suppose you write

```java
restClient.get()

          .uri("/fraud")

          .retrieve()

          .body(String.class);
```

Looks like one line.

Internally it becomes

```text
Your Code

↓

Spring RestClient

↓

Apache HttpClient

↓

DNS Lookup

↓

TCP Connection

↓

TLS Handshake

↓

Send HTTP Request

↓

Fraud Service

↓

Read Response

↓

Deserialize JSON

↓

Return Object
```

Every one of these steps may take time.

---

# Where Can It Hang?

Let's see.

---

## DNS Lookup

```text
Payment Service

↓

Find IP of fraud-service
```

DNS server is slow.

Your application waits.

---

## TCP Connection

```text
Payment

↓

Open Socket
```

Destination machine unavailable.

Waiting...

---

## TLS Handshake

```text
Client

↓

SSL Negotiation

↓

Certificates

↓

Encryption
```

Can also hang.

---

## Sending Request

Uploading

```text
50 MB
```

Network becomes slow.

---

## Waiting For Response

Fraud Service

```java
Thread.sleep(30000);
```

Now client waits.

---

Notice something.

**Resilience4j doesn't know which stage is slow.**

It only sees

```text
Method Started

↓

Method Finished
```

---

# Two Different Timeout Categories

## Category 1

Network Timeout

Implemented by

- RestClient
    
- WebClient
    
- Apache HttpClient
    
- OkHttp
    
- Feign
    

These control

```text
Connection

Read

Write
```

---

## Category 2

Business Timeout

Implemented by

```text
Resilience4j TimeLimiter
```

This controls

```text
Entire Business Operation
```

---

# Think of It Like a Restaurant

Imagine ordering food.

---

HTTP Timeout

```text
Waiter

↓

Kitchen
```

If waiter doesn't even reach the kitchen,

you stop waiting.

---

TimeLimiter

Restaurant Manager says

```text
Every customer

must receive food

within

10 minutes
```

Manager doesn't care why.

Kitchen.

Waiter.

Cashier.

Doesn't matter.

Overall limit.

---

# HTTP Timeout Example

Suppose Fraud Service

```java
Thread.sleep(30_000);
```

---

Configure

```java
Read Timeout

2 seconds
```

Timeline

```text
Call

↓

Receive nothing

↓

2 seconds

↓

SocketTimeoutException
```

Notice

The HTTP client itself throws the exception.

Resilience4j isn't even involved.

---

# TimeLimiter Example

HTTP timeout

```text
60 seconds
```

TimeLimiter

```text
2 seconds
```

Timeline

```text
Call Starts

↓

HTTP Client Waiting

↓

2 seconds

↓

TimeLimiter fires

↓

TimeoutException
```

HTTP Client still waiting internally.

TimeLimiter already returned control.

---

# Which One Happens First?

Whoever expires first.

Example

HTTP

```text
Read Timeout

3 sec
```

TimeLimiter

```text
5 sec
```

Timeline

```text
3 sec

↓

SocketTimeoutException
```

TimeLimiter never activates.

---

Reverse.

HTTP

```text
30 sec
```

TimeLimiter

```text
2 sec
```

Timeline

```text
2 sec

↓

TimeoutException
```

HTTP client still waiting.

---

# Production Architecture

Most banks configure BOTH.

```text
Controller

↓

Payment Service

↓

TimeLimiter

↓

Retry

↓

Circuit Breaker

↓

RestClient

↓

Apache HttpClient

↓

Fraud Service
```

Notice

TimeLimiter is outside.

HTTP timeout is inside.

---

# Configure HTTP Timeouts

Spring Boot 3

RestClient

uses

Apache HttpClient

or

JDK HttpClient

depending on configuration.

---

Example

```java
@Configuration
public class RestClientConfig {

    @Bean
    RestClient restClient() {

        HttpClient httpClient =
                HttpClient.newBuilder()

                        .connectTimeout(Duration.ofSeconds(2))

                        .build();

        JdkClientHttpRequestFactory factory =
                new JdkClientHttpRequestFactory(httpClient);

        return RestClient.builder()

                .requestFactory(factory)

                .baseUrl("http://localhost:8081")

                .build();

    }

}
```

Connection timeout

```text
2 seconds
```

---

# Apache HttpClient Example

```java
@Bean
RestClient restClient() {

    RequestConfig config = RequestConfig.custom()

            .setConnectTimeout(Timeout.ofSeconds(2))

            .setResponseTimeout(Timeout.ofSeconds(3))

            .build();

    CloseableHttpClient client = HttpClients.custom()

            .setDefaultRequestConfig(config)

            .build();

    HttpComponentsClientHttpRequestFactory factory =
            new HttpComponentsClientHttpRequestFactory(client);

    return RestClient.builder()

            .requestFactory(factory)

            .build();
}
```

Notice

Apache lets you configure

- Connection Timeout
    
- Response Timeout
    
- Connection Request Timeout
    

individually.

---

# WebClient Timeout

Reactive applications use

```java
HttpClient httpClient = HttpClient.create()

        .responseTimeout(Duration.ofSeconds(3));

WebClient webClient =

        WebClient.builder()

                .clientConnector(

                        new ReactorClientHttpConnector(httpClient))

                .build();
```

Again

This is

HTTP timeout

NOT

TimeLimiter.

---

# Enterprise Configuration

Most enterprise systems look like this

```text
HTTP Connection Timeout

1 second

↓

HTTP Read Timeout

2 seconds

↓

Retry

2 Attempts

↓

Circuit Breaker

↓

Fallback
```

Then

Business TimeLimiter

```text
Overall

5 seconds
```

---

# Why Use Both?

Suppose

DNS hangs.

HTTP timeout catches it.

Suppose

Business logic is executing too long.

TimeLimiter catches it.

Suppose

Retry takes too long.

TimeLimiter limits total execution.

Each solves a different problem.

---

# Real Banking Example

Transfer money

↓

Call

Fraud

↓

Call

AML

↓

Call

Customer

↓

Call

Notification

Entire workflow

must finish

within

5 seconds.

Even if each HTTP timeout is

2 seconds

overall request should not exceed SLA.

That's exactly why

TimeLimiter exists.

---

# Interview Question

**Interviewer:**

> Why do we need Resilience4j TimeLimiter when RestClient already has timeout?

A strong answer would be:

> **RestClient timeouts operate at the network level. They limit how long the client waits for connection establishment or a response from the remote service. Resilience4j TimeLimiter operates at the business-operation level. It limits the total execution time of an asynchronous operation, regardless of whether the delay comes from network communication, computation, or multiple downstream calls. In production, we often configure both because they solve different problems and complement each other.**

---

# What Senior Developers Know

Many developers stop at configuring HTTP timeouts.

Senior engineers think about **end-to-end latency budgets**.

For example, if your API has a 3-second SLA and the request calls three downstream services, you don't simply give each one a 3-second timeout. You distribute the budget:

```text
API SLA                     3000 ms
│
├── Authentication          200 ms
├── Customer Service        500 ms
├── Fraud Service          1000 ms
├── Notification Service    300 ms
├── Logging/Audit           200 ms
└── Safety margin           800 ms
```

This is called a **latency budget**, and it's a key concept in designing resilient distributed systems.

---

## Next Chapter: Retry Pattern

The next topic will answer another critical question:

> **If a timeout occurs, should we automatically try again?**

We'll go much deeper than simply adding `@Retry`. We'll cover:

- How retries work internally
    
- Retry state machines
    
- Which exceptions should and shouldn't be retried
    
- Exponential backoff
    
- Jitter
    
- Idempotency
    
- Retry storms
    
- Production-grade Spring Boot + Resilience4j implementation
    
- Enterprise banking examples and common interview questions