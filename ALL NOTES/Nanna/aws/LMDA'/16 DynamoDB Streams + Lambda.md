---
notion_page_id: 3f5db6aa-17a8-8196-a936-f3b3b807526a
---
# AWS Lambda Mastery — Part 15: DynamoDB Streams + Lambda

This is where DynamoDB stops being just a database and starts behaving like an event source.

If you've worked with Kafka, you'll immediately recognize the pattern.

---

# First Understand The Problem

Suppose an order is created.

```text
Order Created
    ↓
Save To DynamoDB
```

Now we also need:

```text
Send Email
Update Analytics
Generate Invoice
Notify Driver
```

---

Traditional approach:

```java
saveOrder();

sendEmail();

updateAnalytics();

generateInvoice();

notifyDriver();
```

Everything is tightly coupled.

---

Problem:

```text
Email Service Down
```

Now:

```text
Order Creation May Fail
```

Bad design.

---

# Better Approach

Let DynamoDB tell us when data changes.

```text
Save Order
     ↓
DynamoDB
     ↓
Stream Event
     ↓
Lambda
     ↓
Additional Processing
```

This is exactly what DynamoDB Streams provide.

---

# What Is DynamoDB Stream?

Think of it as:

```text
Change Log
```

for your table.

Every insert, update, or delete generates an event.

---

Example

Table:

```text
Orders
```

Insert:

```json
{
   "orderId":"ORD-101",
   "amount":500
}
```

---

DynamoDB Stream records:

```text
A New Item Was Inserted
```

and can trigger Lambda.

---

# Real World Analogy

Imagine CCTV in a warehouse.

Whenever something changes:

```text
Item Added
Item Updated
Item Removed
```

the camera records it.

---

DynamoDB Streams are the database equivalent.

---

# Stream Events

DynamoDB Streams can capture:

|Event|Meaning|
|---|---|
|INSERT|New item created|
|MODIFY|Existing item updated|
|REMOVE|Item deleted|

---

Example

Insert:

```json
{
   "orderId":"ORD-101"
}
```

Generates:

```text
INSERT Event
```

---

Update:

```json
{
   "status":"DELIVERED"
}
```

Generates:

```text
MODIFY Event
```

---

Delete:

```text
Delete Order
```

Generates:

```text
REMOVE Event
```

---

# Architecture

```mermaid
flowchart TD

A[Order Lambda]
--> B[DynamoDB]

B --> C[DynamoDB Stream]

C --> D[Notification Lambda]
```

---

# What Happens Internally?

Step 1

```text
Save Item
```

---

Step 2

DynamoDB writes item.

---

Step 3

DynamoDB Stream records:

```text
INSERT
```

---

Step 4

AWS invokes Lambda.

---

Step 5

Lambda processes event.

---

# Example

Order saved.

```json
{
   "orderId":"ORD-101",
   "amount":500
}
```

---

Stream Event

```text
INSERT
```

---

Lambda

```text
Send Confirmation Email
```

---

# Why This Is Powerful

Producer:

```text
Order Service
```

does not know about:

```text
Email Service
Analytics Service
Invoice Service
```

---

Producer only does:

```text
Save Order
```

Everything else happens automatically.

This creates loose coupling.

---

# Stream View Types

When enabling streams, AWS asks:

```text
What should be stored?
```

---

Option 1

```text
KEYS_ONLY
```

Stores:

```text
Primary Keys Only
```

Example:

```json
{
  "orderId":"ORD-101"
}
```

---

Option 2

```text
NEW_IMAGE
```

Stores new record.

Example:

```json
{
   "orderId":"ORD-101",
   "amount":500
}
```

---

Option 3

```text
OLD_IMAGE
```

Stores previous record.

Example:

```json
{
   "status":"PENDING"
}
```

---

Option 4

```text
NEW_AND_OLD_IMAGES
```

Stores both.

Most commonly used.

---

# Why New And Old Images Matter

Suppose:

Before:

```json
{
   "status":"PENDING"
}
```

---

After:

```json
{
   "status":"DELIVERED"
}
```

---

Lambda can compare:

```text
Old Value
      ↓
New Value
```

and react accordingly.

---

Example

```text
Status Changed To Delivered
```

Trigger:

```text
Customer Notification
```

---

# Lambda Handler

AWS provides:

```java
DynamodbEvent
```

---

Handler:

```java
public class OrderStreamHandler
implements RequestHandler<
        DynamodbEvent,
        String> {

    @Override
    public String handleRequest(
            DynamodbEvent event,
            Context context) {

        return "Processed";
    }
}
```

---

# Reading Records

```java
for (DynamodbStreamRecord record
        : event.getRecords()) {

    System.out.println(
            record.getEventName());
}
```

Output:

```text
INSERT
```

or

```text
MODIFY
```

or

```text
REMOVE
```

---

# Event Filtering

Example:

```java
if(record.getEventName()
         .equals("INSERT")) {

    sendEmail();
}
```

Only process inserts.

---

# Real Example: Order Created

Order saved.

```json
{
   "orderId":"ORD-101"
}
```

---

Stream Event:

```text
INSERT
```

---

Lambda:

```text
Generate Invoice
```

---

# Real Example: Order Delivered

Before:

```json
{
   "status":"IN_TRANSIT"
}
```

After:

```json
{
   "status":"DELIVERED"
}
```

---

Stream Event:

```text
MODIFY
```

---

Lambda:

```text
Send Delivery Notification
```

---

# Real Example: Banking

Account Table

Update:

```json
{
   "balance":10000
}
```

to

```json
{
   "balance":5000
}
```

---

Stream Event:

```text
MODIFY
```

---

Lambda:

```text
Generate Audit Record
```

---

Very common.

---

# DynamoDB Streams vs SNS

This is a common interview question.

---

## SNS

```text
Application
      ↓
Publish Event
      ↓
SNS
```

Application explicitly publishes.

---

## Streams

```text
Application
      ↓
Save Item
      ↓
DynamoDB Stream
```

Event generated automatically.

---

# DynamoDB Streams vs SQS

|Streams|SQS|
|---|---|
|Database Changes|Application Messages|
|Automatic|Explicit Send|
|Data Events|Business Messages|
|Table Driven|Queue Driven|

---

# Kafka Analogy

If you've used Kafka:

```text
Producer
     ↓
Kafka Topic
     ↓
Consumer
```

---

DynamoDB Streams feels similar:

```text
Table Change
      ↓
Stream
      ↓
Lambda
```

---

# Logistics Application Example

Order inserted.

```json
{
   "orderId":"ORD-1001"
}
```

---

Stream Event:

```text
INSERT
```

---

Lambda:

```text
Assign Driver
```

---

Driver assigned.

Order updated.

```json
{
   "driver":"DRIVER-55"
}
```

---

Stream Event:

```text
MODIFY
```

---

Lambda:

```text
Notify Merchant
```

---

Everything event-driven.

---

# Production Architecture

```mermaid
flowchart TD

A[API Gateway]
--> B[Order Lambda]

B --> C[DynamoDB]

C --> D[DynamoDB Stream]

D --> E[Notification Lambda]

D --> F[Analytics Lambda]

D --> G[Audit Lambda]
```

---

# Why Companies Use Streams

Benefits:

```text
Loose Coupling
Real-Time Processing
Audit Trails
Event-Driven Design
No Polling
Automatic Triggers
```

---

# Interview-Ready Answer

### What are DynamoDB Streams?

DynamoDB Streams capture item-level changes in a DynamoDB table and store them in a time-ordered stream. These changes can trigger Lambda functions for real-time processing such as notifications, analytics, auditing, and event-driven workflows.

---

# Common & Tricky Interview Questions

### Q1: What events can DynamoDB Streams capture?

- INSERT
    
- MODIFY
    
- REMOVE
    

---

### Q2: What is NEW_AND_OLD_IMAGES?

It stores both the previous and current versions of an item, allowing applications to compare changes.

---

### Q3: DynamoDB Streams vs SNS?

SNS requires explicit publishing.

Streams automatically generate events from database changes.

---

### Q4: Can multiple Lambdas consume the same stream?

Yes, multiple consumers can process the stream independently.

---

### Q5: Common use cases?

- Notifications
    
- Auditing
    
- Analytics
    
- Event-driven workflows
    
- Change Data Capture (CDC)
    

---

# Where You Are Now

You understand:

```text
Lambda Fundamentals
```

```text
API Gateway
```

```text
S3
```

```text
SQS
```

```text
SNS
```

```text
EventBridge
```

```text
DynamoDB
```

```text
Partition Key
```

```text
Sort Key
```

```text
GSI
```

```text
DynamoDB Streams
```

This is already enough knowledge to build a serious serverless backend.

---

# Next Major Module

Before building production systems, you need one thing every AWS engineer must know:

```text
IAM + Lambda Security
```

We'll cover:

- IAM Roles
    
- IAM Policies
    
- Trust Policies
    
- Execution Roles
    
- Least Privilege Principle
    
- Lambda Permissions
    
- DynamoDB Permissions
    
- S3 Permissions
    

Without IAM knowledge, even simple Lambda deployments fail. This is one of the most important AWS interview and production topics.