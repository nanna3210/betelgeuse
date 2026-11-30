---
notion_page_id: 3f5db6aa-17a8-81f4-9300-c612f7f1374b
---
# AWS Lambda Mastery — Part 13: DynamoDB Partition Key + Sort Key (The Most Important DynamoDB Topic)

If you remember only one DynamoDB concept, remember this:

> **Your table design is driven by your access patterns.**

Most Spring Boot developers coming from MySQL struggle here because they think:

```text
Create Table
    ↓
Store Data
    ↓
Write Queries Later
```

DynamoDB does the opposite:

```text
Know Queries
    ↓
Design Keys
    ↓
Create Table
```

This mindset shift is critical.

---

# Review: Partition Key

Suppose we have:

```text
Employees Table
```

Partition Key:

```text
employeeId
```

Items:

```json
{
  "employeeId":"101",
  "name":"Nanna"
}
```

```json
{
  "employeeId":"102",
  "name":"John"
}
```

---

Lookup:

```text
employeeId = 101
```

Fast.

Because DynamoDB hashes:

```text
101
```

and immediately finds the correct partition.

---

# The Problem

Imagine an E-Commerce System.

Orders:

```json
{
  "orderId":"ORD-1",
  "customer":"Nanna"
}
```

```json
{
  "orderId":"ORD-2",
  "customer":"Nanna"
}
```

```json
{
  "orderId":"ORD-3",
  "customer":"Nanna"
}
```

---

Question:

How do we get:

```text
All orders of Nanna?
```

A single partition key isn't enough.

---

# Enter Sort Key

DynamoDB supports:

```text
Partition Key
      +
Sort Key
```

This is called a:

# Composite Primary Key

---

Visual

```text
PK                SK
-------------------------
CUSTOMER#101      ORDER#1
CUSTOMER#101      ORDER#2
CUSTOMER#101      ORDER#3
CUSTOMER#102      ORDER#1
CUSTOMER#102      ORDER#2
```

---

Now DynamoDB groups data.

For:

```text
CUSTOMER#101
```

all related items stay together.

---

# Real Example

Table:

```text
Orders
```

Partition Key:

```text
customerId
```

Sort Key:

```text
orderId
```

---

Data

|customerId|orderId|amount|
|---|---|---|
|101|ORD-1|500|
|101|ORD-2|700|
|101|ORD-3|900|
|102|ORD-1|200|

---

Now:

```text
customerId = 101
```

returns:

```text
ORD-1
ORD-2
ORD-3
```

---

# Why Is It Called Sort Key?

Because items are stored in sorted order.

Example:

```text
PK = CUSTOMER#101
```

Items:

```text
ORDER#001
ORDER#002
ORDER#003
ORDER#004
```

Already sorted.

---

This enables powerful queries.

---

# Query Example

Get all orders for customer.

```text
PK = CUSTOMER#101
```

Returns:

```text
ORDER#001
ORDER#002
ORDER#003
```

Very fast.

---

# Query By Range

Suppose:

Sort Key:

```text
2026-01
2026-02
2026-03
2026-04
```

Now query:

```text
January to March
```

Result:

```text
2026-01
2026-02
2026-03
```

Without scanning entire table.

---

# Query vs Scan

This is a favorite interview question.

---

## Query

Uses key.

```text
Partition Key
```

or

```text
Partition Key + Sort Key
```

Fast.

Cheap.

Recommended.

---

## Scan

Reads entire table.

Example:

```text
1 Million Records
```

Need:

```text
name = Nanna
```

DynamoDB:

```text
Read Record 1
Read Record 2
Read Record 3
...
Read Record 1,000,000
```

Expensive.

Slow.

---

Rule:

```text
Query Good
Scan Bad
```

(Almost always)

---

# Spring Boot Analogy

MySQL:

```sql
SELECT *
FROM orders
WHERE customer_id = 101;
```

Database optimizer helps.

Indexes help.

Joins help.

---

DynamoDB:

You must design for this query beforehand.

---

# Banking Example

Suppose:

```text
Account Transactions
```

Access pattern:

```text
Get all transactions
for account 123
```

Design:

|PK|SK|
|---|---|
|ACCOUNT#123|TXN#001|
|ACCOUNT#123|TXN#002|
|ACCOUNT#123|TXN#003|

---

Now query:

```text
PK = ACCOUNT#123
```

Returns all transactions.

---

# Time-Based Data

Very common.

Partition Key:

```text
ACCOUNT#123
```

Sort Key:

```text
2026-01-01
2026-01-02
2026-01-03
```

---

Query:

```text
Transactions
between Jan 1 and Jan 31
```

Easy.

---

# Logistics Application Example

Your future logistics platform.

Requirement:

```text
Get all orders
for a merchant
```

Design:

|PK|SK|
|---|---|
|MERCHANT#101|ORDER#001|
|MERCHANT#101|ORDER#002|
|MERCHANT#101|ORDER#003|

---

Requirement:

```text
Latest Order
```

Sort key helps.

---

Requirement:

```text
Orders Between Dates
```

Sort key helps.

---

# Single Table Design Foundation

This is where advanced DynamoDB starts.

Many companies use:

```text
One Table
```

instead of:

```text
Users Table
Orders Table
Payments Table
```

---

Example:

|PK|SK|
|---|---|
|USER#101|PROFILE|
|USER#101|ORDER#1|
|USER#101|ORDER#2|
|USER#101|PAYMENT#1|

---

Query:

```text
PK = USER#101
```

Returns:

```text
Profile
Orders
Payments
```

in one query.

Very powerful.

---

# Common DynamoDB Key Pattern

You'll see this everywhere:

```text
PK                SK
--------------------------------
USER#101          PROFILE
USER#101          ORDER#1001
USER#101          ORDER#1002
USER#101          PAYMENT#1
```

---

This pattern allows:

```text
One User
Many Related Records
```

without joins.

---

# Real Enterprise Architecture

```text
API Gateway
      ↓
Order Lambda
      ↓
DynamoDB

PK = CUSTOMER#101
SK = ORDER#1001
```

---

Query:

```text
Get Customer Orders
```

Lambda:

```text
Query PK = CUSTOMER#101
```

Fast.

Scalable.

Cheap.

---

# Mermaid Diagram

```mermaid
flowchart TD

A[API Gateway]
--> B[Order Lambda]

B --> C[DynamoDB]

C --> D[PK: CUSTOMER#101]

D --> E[ORDER#1]
D --> F[ORDER#2]
D --> G[ORDER#3]
```

---

# What Spring Developers Usually Do Wrong

Coming from MySQL:

```text
Table:
Orders

Columns:
id
customer
status
amount
date
```

Then later:

```text
Need Query A
Need Query B
Need Query C
```

---

In DynamoDB:

You must first ask:

```text
What queries do I need?
```

Examples:

```text
Get Order By ID
Get Orders By Customer
Get Orders By Date
Get Orders By Status
```

Then design keys accordingly.

---

# Interview-Ready Answer

### Why is the Sort Key important in DynamoDB?

The sort key allows multiple items to share the same partition key and enables efficient range-based queries, ordering, and one-to-many relationships.

---

# Common & Tricky Interview Questions

### Q1: Difference between Query and Scan?

**Query**

- Uses keys
    
- Fast
    
- Cheap
    

**Scan**

- Reads entire table
    
- Slow
    
- Expensive
    

---

### Q2: Can Query work without Partition Key?

No.

A Query operation requires the partition key.

---

### Q3: Why is Scan discouraged?

Because it reads every item in the table regardless of whether the item matches the filter.

---

### Q4: What does Partition Key determine?

The partition where data is stored.

---

### Q5: What does Sort Key determine?

The order of items within the same partition and enables range queries.

---

# Next Topic (Critical for Real Projects)

Now we move to:

```text
Global Secondary Index (GSI)
```

Because eventually you'll ask:

> "What if I designed my table using customerId as the partition key, but now I need to search by email, status, or department?"

That's exactly the problem GSIs solve, and they're one of the most frequently discussed DynamoDB topics in senior backend and AWS interviews.