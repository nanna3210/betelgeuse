---
notion_page_id: 3f5db6aa-17a8-810d-a674-dc93d21a9d47
---
# AWS Lambda Mastery — Part 11: EventBridge → Lambda

Now we're entering **architect-level territory**.

Most developers know:

```text
API Gateway
S3
SQS
SNS
```

But when companies start building large event-driven systems, you'll often see:

```text
EventBridge
```

---

# What Is EventBridge?

Think of EventBridge as a:

```text
Smart Event Router
```

It receives events and decides:

```text
Who should receive them?
```

based on rules.

---

# Real World Analogy

Imagine an airport.

People arrive.

```text
Passenger
    ↓
Airport
```

The airport decides:

```text
Gate A
Gate B
Gate C
```

based on destination.

---

EventBridge works similarly.

```text
Event
   ↓
EventBridge
   ↓
Rule Matching
   ↓
Target Service
```

---

# SNS vs EventBridge

Many developers confuse these.

Let's compare.

---

## SNS

```text
Publisher
    ↓
SNS Topic
   / | \
  /  |  \
 A   B   C
```

Everyone receives the message.

---

Example

Booking Created.

```text
Booking Service
      ↓
SNS Topic
```

Subscribers:

```text
Email
Analytics
Invoice
```

All receive it.

---

## EventBridge

```text
Publisher
      ↓
EventBridge
      ↓
Rules
   /    |    \
  /     |     \
A      B      C
```

Only matching consumers receive it.

---

# Example

Event:

```json
{
  "source":"booking-service",
  "detail-type":"BOOKING_CREATED",
  "bookingId":1001
}
```

---

Rule 1

```text
detail-type = BOOKING_CREATED
```

Send to:

```text
Email Lambda
```

---

Rule 2

```text
detail-type = PAYMENT_COMPLETED
```

Send to:

```text
Invoice Lambda
```

---

Rule 3

```text
detail-type = DRIVER_ASSIGNED
```

Send to:

```text
Notification Lambda
```

---

Notice:

```text
Not every consumer gets every event.
```

EventBridge intelligently routes.

---

# Why EventBridge Exists

Imagine a logistics platform.

Events:

```text
ORDER_CREATED
ORDER_CANCELLED
PAYMENT_SUCCESS
PAYMENT_FAILED
DELIVERY_STARTED
DELIVERY_COMPLETED
```

If SNS handled everything:

```text
Every consumer receives every event.
```

Then consumers must ignore irrelevant events.

Wasteful.

---

EventBridge solves this.

```text
ORDER_CREATED
      ↓
Dispatch Service

PAYMENT_SUCCESS
      ↓
Billing Service

DELIVERY_COMPLETED
      ↓
Customer Notification Service
```

Only relevant consumers get events.

---

# EventBridge Architecture

```mermaid
flowchart TD

A[Order Service]
--> B[EventBridge]

B --> C[Dispatch Lambda]

B --> D[Billing Lambda]

B --> E[Notification Lambda]
```

---

# Event Structure

Most EventBridge events look like:

```json
{
  "source":"order-service",
  "detail-type":"ORDER_CREATED",
  "detail":{
      "orderId":101,
      "amount":500
  }
}
```

Important fields:

|Field|Meaning|
|---|---|
|source|Who produced event|
|detail-type|Event name|
|detail|Actual payload|

---

# Lambda Receiving EventBridge Events

Handler:

```java
public class OrderHandler
implements RequestHandler<
        EventBridgeEvent<String,String>,
        String> {

    @Override
    public String handleRequest(
            EventBridgeEvent<String,String> event,
            Context context) {

        return "Processed";
    }
}
```

---

Access Event Data

```java
String source =
        event.getSource();

String eventType =
        event.getDetailType();
```

---

Result

```text
source = order-service

eventType = ORDER_CREATED
```

---

# Most Common Use Case #1

# Scheduled Jobs

This is huge.

---

Spring Boot:

```java
@Scheduled(
    cron = "0 0 22 * * *"
)
public void generateReport() {
}
```

Requires:

```text
Application Running
```

all the time.

---

Lambda Version

```text
EventBridge Schedule
        ↓
Lambda
```

No server.

---

Example

Every day:

```text
10:00 PM
```

Trigger:

```text
Report Lambda
```

---

Architecture

```text
10 PM Daily
      ↓
EventBridge
      ↓
Report Lambda
```

---

# Real Enterprise Example

Daily Settlement

Banking system:

```text
Every Night
12:00 AM
```

Run:

```text
Settlement Lambda
```

through EventBridge.

---

No EC2.

No Scheduler Server.

No Cron Machine.

---

# Most Common Use Case #2

# Domain Events

Suppose:

```text
Order Created
```

Publish:

```json
{
  "source":"order-service",
  "detail-type":"ORDER_CREATED"
}
```

---

EventBridge Routes:

```text
Dispatch Lambda
Analytics Lambda
Recommendation Lambda
```

based on rules.

---

# Most Common Use Case #3

# SaaS Integrations

EventBridge can receive events from AWS partners.

Examples:

- Zendesk
    
- Shopify
    
- Datadog
    
- Stripe
    

and route them automatically.

---

Example

```text
Stripe Payment Success
       ↓
EventBridge
       ↓
Billing Lambda
```

---

# EventBridge Rules

This is the superpower.

Suppose:

Event:

```json
{
  "source":"order-service",
  "detail-type":"ORDER_CREATED"
}
```

---

Rule:

```text
source = order-service
```

Target:

```text
Analytics Lambda
```

---

Only matching events trigger the Lambda.

---

# Advanced Routing

Event:

```json
{
  "amount":10000
}
```

---

Rule:

```text
amount > 5000
```

Trigger:

```text
Fraud Detection Lambda
```

---

Smaller orders:

```text
Ignore
```

---

This is impossible with SNS alone.

---

# EventBridge vs SNS

|Feature|SNS|EventBridge|
|---|---|---|
|Pub/Sub|Yes|Yes|
|Event Filtering|Limited|Advanced|
|Routing Rules|No|Yes|
|Scheduling|No|Yes|
|SaaS Integrations|Limited|Strong|
|Event Bus Concept|No|Yes|

---

# EventBridge vs SQS

|EventBridge|SQS|
|---|---|
|Routing|Queue|
|Event Distribution|Message Storage|
|Rule Matching|Processing Buffer|
|Scheduling|Retry Queue|

---

# When To Use EventBridge

Use EventBridge when:

```text
Many Events
Many Consumers
Different Routing Rules
```

Examples:

- Logistics Platform
    
- Banking Platform
    
- E-Commerce Platform
    
- SaaS Platform
    

---

# Real Architecture

Imagine your logistics application.

```mermaid
flowchart TD

A[Order Lambda]
--> B[EventBridge]

B --> C[Dispatch Lambda]

B --> D[Billing Lambda]

B --> E[Analytics Lambda]

B --> F[Notification Lambda]
```

Event:

```text
ORDER_CREATED
```

---

EventBridge decides:

```text
Dispatch → Yes
Billing → Yes
Analytics → Yes
Notification → Yes
```

based on rules.

---

# Interview-Ready Answer

### What is EventBridge?

Amazon EventBridge is a serverless event bus that enables event-driven architectures by receiving events from AWS services, custom applications, and SaaS providers, then routing those events to targets such as Lambda functions based on configurable rules.

---

# Common & Tricky Interview Questions

### Q1: EventBridge vs SNS?

SNS broadcasts messages to subscribers.

EventBridge routes events using filtering rules.

---

### Q2: Can EventBridge trigger Lambda?

Yes.

Lambda is one of the most common EventBridge targets.

---

### Q3: Can EventBridge replace Cron Jobs?

Yes.

EventBridge schedules can invoke Lambda at fixed times or intervals.

---

### Q4: Why use EventBridge instead of SNS?

When you need:

- Event filtering
    
- Routing rules
    
- Event buses
    
- SaaS integrations
    
- Complex event-driven architectures
    

---

### Q5: What are common EventBridge use cases?

- Scheduled jobs
    
- Domain events
    
- Cross-service communication
    
- SaaS integrations
    
- Event routing
    

---

# What You Have Learned So Far

```text
API Gateway → Lambda
```

Build REST APIs

```text
S3 → Lambda
```

Process Files

```text
SQS → Lambda
```

Reliable Async Processing

```text
SNS → Lambda
```

Fan-Out Events

```text
EventBridge → Lambda
```

Smart Event Routing

---

# Next Major Section

Now we move into something every production Lambda application needs:

```text
Lambda + DynamoDB
```

You'll learn:

```text
Lambda
   ↓
DynamoDB
   ↓
CRUD Operations
```

including:

- PutItem
    
- GetItem
    
- Query
    
- Scan
    
- Partition Keys
    
- Sort Keys
    
- GSIs
    

This is the most common database combination in serverless applications.