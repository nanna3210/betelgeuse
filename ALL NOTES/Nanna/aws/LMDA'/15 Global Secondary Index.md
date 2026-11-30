---
notion_page_id: 3f5db6aa-17a8-819b-9745-d0865392d595
---
# AWS Lambda Mastery — Part 14: Global Secondary Index (GSI)

This is where many developers suddenly realize:

> "Ahhh... now I understand why DynamoDB table design is difficult."

Because sooner or later, every project faces this problem.

---

# Let's Start With a Real Example

Suppose you created an Employee table.

Partition Key:

```text
employeeId
```

Data:

|employeeId|name|email|
|---|---|---|
|101|Nanna|[nanna@gmail.com](mailto:nanna@gmail.com)|
|102|John|[john@gmail.com](mailto:john@gmail.com)|
|103|Bob|[bob@gmail.com](mailto:bob@gmail.com)|

---

Everything works.

You can fetch:

```text
employeeId = 101
```

Very fast.

---

Query:

```text
Get Employee By ID
```

Perfect.

---

# New Requirement

Business says:

```text
Login using email
```

Now you need:

```text
Get Employee By Email
```

Example:

```text
nanna@gmail.com
```

---

Problem:

Your table key is:

```text
employeeId
```

NOT

```text
email
```

---

# What Happens Without GSI?

You may think:

```java
Scan Entire Table
Find Email
```

---

Visual:

```text
Record 1
Record 2
Record 3
Record 4
...
Record 1,000,000
```

Search:

```text
email = nanna@gmail.com
```

---

This is called:

# Scan

Slow.

Expensive.

Bad.

---

# MySQL Developer Thinking

In MySQL:

```sql
SELECT *
FROM employees
WHERE email='nanna@gmail.com';
```

Add an index.

Done.

---

In DynamoDB:

You cannot simply add:

```sql
INDEX(email)
```

like MySQL.

Instead:

You create:

# Global Secondary Index

---

# What Is A GSI?

Think of a GSI as:

```text
Another View Of The Same Data
```

---

Main Table

```text
employeeId
```

used for:

```text
Get Employee By ID
```

---

GSI

```text
email
```

used for:

```text
Get Employee By Email
```

---

Visual

```text
Main Table

employeeId
     ↓
Employee
```

---

GSI

```text
email
   ↓
Employee
```

Same data.

Different lookup path.

---

# Real Visualization

Table:

|employeeId|email|
|---|---|
|101|[nanna@gmail.com](mailto:nanna@gmail.com)|
|102|[john@gmail.com](mailto:john@gmail.com)|

---

Main Table Index

```text
101 → Employee
102 → Employee
```

---

GSI Index

```text
nanna@gmail.com → Employee

john@gmail.com → Employee
```

---

Now both queries are fast.

---

# Example

Without GSI

Need:

```text
Find By Email
```

---

DynamoDB:

```text
Scan Entire Table
```

---

With GSI

Need:

```text
Find By Email
```

---

DynamoDB:

```text
Direct Lookup
```

Milliseconds.

---

# Creating GSI

Table:

```text
Employees
```

Primary Key:

```text
employeeId
```

---

GSI:

```text
email-index
```

Partition Key:

```text
email
```

---

Now:

```text
employeeId lookup
```

works.

And:

```text
email lookup
```

also works.

---

# Spring Boot Analogy

Think:

```java
findByEmployeeId()
```

uses:

```text
Main Table Key
```

---

Think:

```java
findByEmail()
```

uses:

```text
GSI
```

---

# Real Login Example

User enters:

```text
nanna@gmail.com
```

---

Lambda:

```text
Login Lambda
      ↓
DynamoDB GSI
      ↓
Employee
```

---

Fast lookup.

No scan.

---

# Another Example

Orders Table

Primary Key:

```text
orderId
```

---

Data

|orderId|status|
|---|---|
|ORD-1|PENDING|
|ORD-2|COMPLETED|
|ORD-3|PENDING|

---

Business asks:

```text
Show all pending orders
```

---

Problem:

Partition Key:

```text
orderId
```

Not:

```text
status
```

---

Solution:

Create GSI:

```text
status-index
```

Partition Key:

```text
status
```

---

Now query:

```text
status = PENDING
```

Fast.

---

# Logistics Example

Order Table

Primary Key:

```text
orderId
```

---

Business asks:

```text
Get Orders By Merchant
```

---

Create GSI

```text
merchant-index
```

Partition Key:

```text
merchantId
```

---

Business asks:

```text
Get Orders By Driver
```

---

Create GSI

```text
driver-index
```

Partition Key:

```text
driverId
```

---

Each access pattern gets an index.

---

# Important Understanding

GSI is NOT a copy of the table.

Many beginners think:

```text
New Table Created
```

Wrong.

---

Think:

```text
Same Data
Different Lookup Structure
```

---

Like a book.

---

Book:

```text
1000 Pages
```

---

Index:

```text
Java → Page 500
AWS → Page 700
Spring → Page 800
```

---

GSI behaves similarly.

---

# GSI Can Have Sort Key Too

Not just partition key.

---

Example

```text
status-index
```

Partition Key:

```text
status
```

Sort Key:

```text
createdDate
```

---

Data

```text
PENDING
 ├─2026-01-01
 ├─2026-01-02
 ├─2026-01-03
```

---

Now query:

```text
Pending Orders
Between Dates
```

Very efficient.

---

# Multiple GSIs

One table can have several GSIs.

---

Example

Employee Table

Primary Key:

```text
employeeId
```

---

GSI 1

```text
email-index
```

---

GSI 2

```text
department-index
```

---

GSI 3

```text
manager-index
```

---

Now queries:

```text
Find By Email
Find By Department
Find By Manager
```

all become efficient.

---

# Real Lambda Example

API:

```http
GET /employee/email/nanna@gmail.com
```

---

Lambda:

```text
API Gateway
      ↓
Employee Lambda
      ↓
Query email-index
      ↓
Return Employee
```

---

# Querying GSI

Instead of:

```java
tableName("Employees")
```

only,

specify:

```java
indexName("email-index")
```

---

Example

```java
QueryRequest request =
    QueryRequest.builder()
        .tableName("Employees")
        .indexName("email-index")
        .build();
```

---

Now DynamoDB knows:

```text
Use Email Index
```

instead of main key.

---

# Common Mistake

Developers create table:

```text
employeeId
```

---

Then later:

```text
Need Email Search
Need Department Search
Need Manager Search
Need Location Search
```

---

Result:

```text
Scan
Scan
Scan
Scan
```

---

Performance disaster.

---

Always ask:

```text
What queries will I need?
```

before designing table.

---

# GSI vs Partition Key

|Main Key|GSI|
|---|---|
|Primary Access Pattern|Alternative Access Pattern|
|Required|Optional|
|One Table Key|Multiple Possible|
|Base Storage|Secondary Lookup|

---

# Banking Example

Account Table

Primary Key:

```text
accountNumber
```

---

Business asks:

```text
Find Account By PAN
```

---

Create:

```text
pan-index
```

---

Business asks:

```text
Find Account By Mobile
```

---

Create:

```text
mobile-index
```

---

No scans required.

---

# Interview-Ready Answer

### What is a Global Secondary Index (GSI)?

A Global Secondary Index is an alternative index on a DynamoDB table that allows efficient queries using attributes other than the table's primary key. It provides additional access patterns without requiring table scans.

---

# Common & Tricky Interview Questions

### Q1: Why do we need a GSI?

To support queries on attributes that are not part of the table's primary key.

---

### Q2: What happens if I don't create a GSI?

You'll often be forced to perform table scans, which are slow and expensive.

---

### Q3: Can a GSI have its own partition key?

Yes.

A GSI can have a completely different partition key and sort key than the base table.

---

### Q4: Can a table have multiple GSIs?

Yes.

A table can have multiple GSIs to support different access patterns.

---

### Q5: GSI vs Scan?

**GSI**

```text
Direct Lookup
Fast
Cheap
```

**Scan**

```text
Read Entire Table
Slow
Expensive
```

---

# What You Know Now

```text
Partition Key
```

Primary access pattern

```text
Sort Key
```

One-to-many relationships and range queries

```text
GSI
```

Alternative access patterns

---

At this point, you understand more DynamoDB than many developers who simply perform CRUD operations.

# Next Topic

The next major concept is:

```text
DynamoDB Streams + Lambda
```

This is where DynamoDB becomes event-driven.

Example:

```text
Insert Order
      ↓
DynamoDB
      ↓
Stream Event
      ↓
Lambda
      ↓
Send Notification
```

This pattern is used heavily in production systems and is very similar to Kafka-style event processing.