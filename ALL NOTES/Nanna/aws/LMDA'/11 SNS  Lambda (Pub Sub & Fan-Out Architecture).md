---
notion_page_id: 3f5db6aa-17a8-81e2-8ccd-d93aad9b64f6
---
# AWS Lambda Mastery — Part 10: SNS → Lambda (Pub/Sub & Fan-Out Architecture)

If SQS teaches you **asynchronous processing**, SNS teaches you **event-driven architecture**.

This is where many enterprise systems become truly scalable.

---

# First Understand The Problem

Suppose a movie ticket is booked.

What needs to happen?

```text
Booking Completed
```

Now multiple actions are required:

```text
Send Email
Generate Invoice
Update Analytics
Send SMS
Update Loyalty Points
```

---

## Traditional Approach

```java
public void bookTicket() {

    saveBooking();

    sendEmail();

    generateInvoice();

    updateAnalytics();

    updateLoyaltyPoints();
}
```

Looks simple.

But imagine:

```text
Email Service Down
```

Now:

```text
Booking Fails
```

Bad design.

---

# Better Solution

Instead:

```text
Booking Completed
       ↓
Publish Event
```

Anyone interested listens.

This is exactly what SNS does.

---

# What Is SNS?

SNS = Simple Notification Service

Think:

```text
Publisher
    ↓
 SNS Topic
    ↓
Subscribers
```

---

Real Life Analogy

Imagine a newspaper.

```text
Newspaper Company
       ↓
Publishes News
       ↓
Subscribers Receive It
```

The newspaper doesn't care:

- Who reads it
    
- How many read it
    
- What they do with it
    

SNS works exactly the same way.

---

# Pub/Sub Model

```text
Publisher
    ↓
 SNS Topic
   / | \
  /  |  \
 ↓   ↓   ↓
A    B    C
```

One message.

Many consumers.

---

# SQS vs SNS

This interview question appears everywhere.

---

## SQS

```text
Producer
    ↓
 Queue
    ↓
Consumer
```

Usually:

```text
One Message
       ↓
One Consumer
```

---

## SNS

```text
Publisher
      ↓
 SNS Topic
      ↓
Many Consumers
```

Usually:

```text
One Message
       ↓
Many Consumers
```

---

# Real Example

Movie booked.

Event:

```json
{
  "bookingId":1001,
  "movie":"Avengers"
}
```

Publish to SNS.

---

Subscribers:

```text
Email Lambda
Analytics Lambda
Invoice Lambda
SMS Lambda
```

All receive the same event.

---

Architecture

```mermaid
flowchart TD

A[Booking Lambda]
--> B[SNS Topic]

B --> C[Email Lambda]
B --> D[Analytics Lambda]
B --> E[Invoice Lambda]
B --> F[SMS Lambda]
```

This pattern is called:

# Fan-Out Architecture

One event fans out to many consumers.

---

# Why Enterprises Love SNS

Imagine tomorrow:

Business says:

```text
Add WhatsApp Notification
```

---

Without SNS

You modify:

```java
bookTicket()
```

again.

---

With SNS

Create:

```text
WhatsApp Lambda
```

Subscribe it.

Done.

No change to booking service.

---

# Domain Events

Modern systems think in events.

Instead of:

```text
Call Email Service
Call Analytics Service
Call SMS Service
```

Think:

```text
BookingCreated Event
```

---

Publisher:

```text
Booking Service
```

publishes:

```json
{
  "eventType":"BOOKING_CREATED",
  "bookingId":1001
}
```

---

Consumers decide:

```text
Email Service cares
Analytics Service cares
Invoice Service cares
```

or not.

Publisher doesn't care.

This creates loose coupling.

---

# SNS Topic

Think of a topic as:

```text
Broadcast Channel
```

Example:

```text
booking-events
```

---

Publish:

```json
{
  "bookingId":1001
}
```

to:

```text
booking-events
```

---

Every subscriber receives it.

---

# Publishing From Lambda

Booking Lambda finishes booking.

Then:

```java
snsClient.publish(
    PublishRequest.builder()
        .topicArn(topicArn)
        .message(message)
        .build()
);
```

---

Flow

```text
Booking Lambda
      ↓
Publish Event
      ↓
SNS Topic
      ↓
Subscribers
```

---

# Lambda Subscriber

SNS triggers Lambda automatically.

Handler:

```java
public class EmailHandler
implements RequestHandler<SNSEvent, String> {

    @Override
    public String handleRequest(
            SNSEvent event,
            Context context) {

        return "Processed";
    }
}
```

---

# Reading SNS Messages

```java
for(SNSEvent.SNSRecord record
        : event.getRecords()) {

    String message =
        record.getSNS()
              .getMessage();

    System.out.println(message);
}
```

---

Output

```json
{
  "bookingId":1001
}
```

---

# Complete Flow

```text
User Books Ticket
        ↓
Booking Lambda
        ↓
SNS Topic
    /    |    \
   /     |     \
Email  Invoice Analytics
Lambda Lambda Lambda
```

Each Lambda executes independently.

---

# Failure Isolation

Suppose:

```text
Analytics Lambda Fails
```

---

Question:

Will Email Lambda fail?

Answer:

```text
No
```

---

Question:

Will Invoice Lambda fail?

Answer:

```text
No
```

Each subscriber is independent.

This is extremely important in enterprise systems.

---

# SNS + SQS Fan-Out (Very Common)

In production you often see:

```text
Publisher
     ↓
 SNS
  /     \
 ↓       ↓
SQS     SQS
 ↓       ↓
Lambda  Lambda
```

Why?

Because SNS alone doesn't provide durable buffering like SQS.

---

Architecture

```mermaid
flowchart TD

A[Booking Lambda]
--> B[SNS Topic]

B --> C[SQS Email Queue]
B --> D[SQS Analytics Queue]

C --> E[Email Lambda]

D --> F[Analytics Lambda]
```

Benefits:

```text
Fan-Out
Retries
Buffering
Durability
```

Best of both worlds.

---

# Real Enterprise Example

E-commerce Order Placed

```text
Order Service
      ↓
 OrderCreated Event
      ↓
 SNS
```

Subscribers:

```text
Email Service
Inventory Service
Analytics Service
Shipping Service
Recommendation Service
```

No direct coupling.

---

# Logistics Application Example

Your future logistics system:

```text
Order Created
      ↓
 SNS Topic
```

Subscribers:

```text
Dispatch Lambda
Notification Lambda
Billing Lambda
Analytics Lambda
```

Adding a new subscriber later:

```text
Fraud Detection Lambda
```

requires:

```text
Zero changes
```

to Order Service.

---

# SNS vs SQS Summary

|Feature|SNS|SQS|
|---|---|---|
|Pattern|Pub/Sub|Queue|
|Consumers|Many|Usually One|
|Ordering|No|FIFO Available|
|Buffering|No|Yes|
|Fan-Out|Yes|No|
|Retry Storage|Limited|Strong|
|Use Case|Broadcast Events|Async Processing|

---

# When To Use What?

## Use SNS When

```text
One Event
       ↓
Many Consumers
```

Examples:

- Order Created
    
- Booking Created
    
- Payment Completed
    

---

## Use SQS When

```text
One Task
      ↓
One Processor
```

Examples:

- Payment Processing
    
- Report Generation
    
- Image Processing
    

---

# Interview-Ready Answer

### What is SNS?

SNS (Simple Notification Service) is a fully managed publish-subscribe messaging service that allows a publisher to send a message to multiple subscribers simultaneously. It is commonly used for event-driven architectures and fan-out patterns.

---

# Common & Tricky Interview Questions

### Q1: SNS vs SQS?

**SNS**

```text
One Message
      ↓
Many Consumers
```

**SQS**

```text
One Message
      ↓
One Consumer
```

---

### Q2: What is Fan-Out Architecture?

A pattern where a single event is distributed to multiple independent consumers.

---

### Q3: Can SNS trigger Lambda?

Yes.

SNS can invoke Lambda directly whenever a message is published to a topic.

---

### Q4: Why combine SNS and SQS?

To get:

```text
Fan-Out
+
Buffering
+
Retries
+
Durability
```

---

### Q5: What is loose coupling?

Publishers do not know who consumes events. Consumers can be added or removed without modifying the publisher.

---

# What You Know So Far

```text
API Gateway → Lambda
```

REST APIs

```text
S3 → Lambda
```

File Processing

```text
SQS → Lambda
```

Async Processing

```text
SNS → Lambda
```

Event Broadcasting

---

# Next Topic (Architect-Level Knowledge)

Next we'll learn:

```text
EventBridge → Lambda
```

This is AWS's modern event bus and is heavily used for:

- Scheduled Jobs
    
- Domain Events
    
- Cross-Service Communication
    
- Event Routing
    
- Enterprise Event-Driven Architecture
    

You'll also finally understand:

```text
SNS vs EventBridge
```

which is another very common senior-level interview question.