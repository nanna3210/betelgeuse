---
notion_page_id: 3f5db6aa-17a8-81d2-a366-f597427bcf1c
---
# AWS Lambda Mastery — Part 9: SQS → Lambda (One of the Most Important Enterprise Patterns)

If you master **SQS + Lambda**, you will understand how large-scale systems handle:

- Traffic spikes
    
- Service failures
    
- Asynchronous processing
    
- Reliability
    
- Decoupling
    

Many senior backend engineers spend more time designing queues than writing business logic.

---

# First Understand The Problem

Suppose you have your Movie Booking System.

User clicks:

```text
Book Ticket
```

Traditional flow:

```text
User
 ↓
Booking Service
 ↓
Payment Service
 ↓
Notification Service
 ↓
Response
```

---

What happens if:

```text
Payment Service Down
```

?

```text
Booking Fails
```

---

What happens if:

```text
100,000 users
book tickets simultaneously?
```

Your payment service may crash.

---

# The Queue Solution

Instead of:

```text
Booking Service
 ↓
Payment Service
```

do:

```text
Booking Service
 ↓
SQS Queue
 ↓
Lambda
 ↓
Payment Service
```

---

Visual

```mermaid
flowchart TD

A[Booking Service]
--> B[SQS Queue]

B --> C[Payment Lambda]

C --> D[Payment Processing]
```

Now booking doesn't wait for payment.

---

# What Is SQS?

SQS = Simple Queue Service

Think of it as:

```text
Temporary Waiting Room
```

for messages.

---

Real Life Analogy

Imagine a bank.

Without queue:

```text
Customer 1
 ↓
Cashier

Customer 2
 ↓
Wait
```

Chaos.

---

With queue:

```text
Customer 1
Customer 2
Customer 3
Customer 4

      ↓

    Queue

      ↓

   Cashier
```

Organized.

---

# What Goes Into SQS?

Messages.

Example:

```json
{
   "bookingId":1001,
   "userId":55,
   "amount":450
}
```

---

Booking Service sends:

```java
SendMessageRequest
```

to queue.

---

Queue now contains:

```text
Message 1
Message 2
Message 3
Message 4
```

---

# How Lambda Works With SQS

This is important.

Many developers think:

```text
SQS
 ↓
Push
 ↓
Lambda
```

Not exactly.

---

Actual Flow

```text
Lambda Service
 ↓
Poll Queue
 ↓
Receive Messages
 ↓
Invoke Function
```

AWS handles polling automatically.

You don't write polling code.

---

# Architecture

```text
Producer
 ↓
SQS
 ↓
Lambda
 ↓
Business Logic
```

Producer can be:

- Spring Boot App
    
- Lambda
    
- Microservice
    
- Mobile App
    
- External System
    

---

# Example Message

Queue contains:

```json
{
  "bookingId":1001
}
```

AWS triggers Lambda.

---

# Lambda Event

Unlike API Gateway:

```java
APIGatewayProxyRequestEvent
```

SQS uses:

```java
SQSEvent
```

---

Handler

```java
public class PaymentHandler
implements RequestHandler<
        SQSEvent,
        String> {

    @Override
    public String handleRequest(
            SQSEvent event,
            Context context) {

        return "Processed";
    }
}
```

---

# Reading Messages

```java
for (SQSEvent.SQSMessage message
        : event.getRecords()) {

    System.out.println(
            message.getBody());
}
```

---

Message Body

```json
{
  "bookingId":1001
}
```

Output:

```text
{"bookingId":1001}
```

---

# Important Concept: Batch Processing

Lambda does not necessarily receive:

```text
1 Message
```

It may receive:

```text
10 Messages
```

or

```text
100 Messages
```

depending on batch size.

---

Example

Queue:

```text
Booking 1001
Booking 1002
Booking 1003
Booking 1004
```

Lambda receives:

```text
Batch
 ├─1001
 ├─1002
 ├─1003
 └─1004
```

in one invocation.

---

Always Process All Records

Bad:

```java
event.getRecords().get(0);
```

Only processes first message.

---

Good:

```java
for(SQSMessage message :
        event.getRecords()) {

    process(message);
}
```

---

# Real Payment Example

Message:

```json
{
   "bookingId":1001,
   "amount":450
}
```

---

Handler

```java
public String handleRequest(
        SQSEvent event,
        Context context) {

    for(SQSMessage message :
            event.getRecords()) {

        paymentService.process(
                message.getBody());
    }

    return "Success";
}
```

---

# Why Queues Are Powerful

Imagine:

```text
10 bookings/second
```

Payment service handles it.

---

Suddenly:

```text
10,000 bookings/second
```

during IPL finals.

Without queue:

```text
Payment Service Crashes
```

---

With queue:

```text
Bookings
 ↓
Queue Stores Messages
 ↓
Lambda Processes Gradually
```

System survives.

---

# Decoupling

Without SQS:

```text
Booking Service
 ↓
Payment Service
```

Strongly coupled.

---

With SQS:

```text
Booking Service
 ↓
Queue
 ↓
Payment Service
```

Loosely coupled.

Booking service doesn't care:

- Who processes
    
- When processing happens
    
- Whether consumer restarts
    

---

# Retry Mechanism

This is one reason enterprises love SQS.

---

Suppose:

Message:

```json
{
   "bookingId":1001
}
```

Lambda starts processing.

---

Payment Gateway Fails

```java
throw new RuntimeException();
```

Lambda fails.

---

What happens?

Message is NOT lost.

SQS keeps it.

After visibility timeout expires:

```text
Message Reappears
```

and Lambda retries.

---

Visual

```text
Message
 ↓
Lambda
 ↓
Failure
 ↓
Back To Queue
 ↓
Retry
```

---

# Visibility Timeout

Critical interview topic.

Suppose:

```text
Message Received
```

AWS hides it temporarily.

This hidden period:

```text
Visibility Timeout
```

---

Why?

To prevent:

```text
Lambda A
Lambda B
```

processing same message simultaneously.

---

Example

```text
Visibility Timeout = 30 seconds
```

Lambda gets:

```text
Booking #1001
```

Other consumers cannot see it.

---

If Lambda succeeds:

```text
Message Deleted
```

---

If Lambda fails:

```text
Message Visible Again
```

for retry.

---

# Dead Letter Queue (DLQ)

Suppose:

```text
Retry 1 Failed
Retry 2 Failed
Retry 3 Failed
Retry 4 Failed
Retry 5 Failed
```

Message is probably bad.

---

Example

```json
{
   "bookingId":null
}
```

Invalid data.

---

Instead of infinite retries:

```text
Move To DLQ
```

Dead Letter Queue.

---

Architecture

```text
Main Queue
 ↓
Lambda
 ↓
Failure
 ↓
DLQ
```

Operations team can investigate later.

---

# FIFO Queue

Normal SQS:

```text
Message 1
Message 2
Message 3
```

Order not guaranteed.

---

FIFO Queue:

```text
Message 1
 ↓
Message 2
 ↓
Message 3
```

Order guaranteed.

---

Useful for:

- Banking transactions
    
- Inventory updates
    
- Payment processing
    

---

# Real Enterprise Architecture

Movie Booking System

```mermaid
flowchart TD

A[API Gateway]
--> B[Booking Lambda]

B --> C[SQS Queue]

C --> D[Payment Lambda]

D --> E[SNS Topic]

E --> F[Email Lambda]
E --> G[Analytics Lambda]
E --> H[Invoice Lambda]
```

This is much closer to what you'll see in production.

---

# Spring Boot Equivalent

In Spring Boot microservices:

Producer:

```java
kafkaTemplate.send(...)
```

or

```java
rabbitTemplate.convertAndSend(...)
```

---

In AWS Serverless:

Producer:

```java
sqsClient.sendMessage(...)
```

Consumer:

```java
Lambda
```

---

# Real-Time Use Case For Your Logistics App

Merchant uploads orders.

```text
CSV Upload
 ↓
S3
 ↓
Import Lambda
 ↓
SQS
 ↓
Dispatch Lambda
 ↓
Driver Assignment
```

Why queue?

Because:

```text
100 Orders
or
100,000 Orders
```

same architecture works.

---

# Interview-Ready Answer

### Why use SQS with Lambda?

SQS provides reliable asynchronous communication between services. Messages are stored durably in the queue, Lambda automatically polls and processes them, failed messages can be retried, and traffic spikes can be absorbed without overwhelming downstream services.

---

# Common & Tricky Interview Questions

### Q1: Does SQS push messages to Lambda?

No.

AWS Lambda polls SQS automatically and invokes the function when messages are available.

---

### Q2: What happens if Lambda fails?

The message remains in SQS and becomes available again after the visibility timeout expires.

---

### Q3: What is Visibility Timeout?

The period during which a received message is hidden from other consumers while it is being processed.

---

### Q4: What is a Dead Letter Queue?

A queue where messages are moved after exceeding the maximum retry attempts.

---

### Q5: Why use FIFO Queue?

To guarantee:

- Message ordering
    
- Exactly-once processing behavior (within SQS FIFO constraints)
    

---

# Next Topic (Very Important)

Next we'll learn:

```text
SNS → Lambda
```

and you'll finally understand one of the most commonly asked interview questions:

```text
SNS vs SQS
```

including:

- Fan-out Architecture
    
- Pub/Sub
    
- Event-Driven Systems
    
- Domain Events
    
- Microservice Communication
    

This is where modern event-driven architecture really begins.