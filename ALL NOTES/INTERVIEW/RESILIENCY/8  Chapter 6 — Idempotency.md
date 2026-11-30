---
notion_page_id: 3f5db6aa-17a8-81e7-8929-c8fd03a4d96c
---
Perfect.

This chapter is one of the **most important chapters in distributed systems**. If you truly understand it, you'll understand how companies like **Stripe**, **PayPal**, **Visa**, **Mastercard**, banks, and UPI providers avoid charging customers twice.

Many developers memorize the definition:

> **Idempotent means multiple executions produce the same result.**

That definition is correct—but it doesn't help you design real systems.

Let's understand it from first principles.

---

# Chapter 6 — Idempotency

> **Goal:** Understand why retries can be dangerous and how enterprise systems prevent duplicate operations.

---

# Imagine You're a Customer

You open your banking app.

You transfer:

```text
₹10,000
```

to your friend.

Architecture:

```text
                Mobile App
                     │
                     ▼
               API Gateway
                     │
                     ▼
             Payment Service
                     │
                     ▼
             Account Service
                     │
                     ▼
              PostgreSQL
```

Everything looks normal.

---

# Timeline

```text
0 ms

↓

Click Transfer

↓

Payment Service receives request

↓

Debit Sender

↓

Credit Receiver

↓

Commit Transaction

↓

Return Success
```

Everything is successful.

---

# But Suddenly...

The network fails **after** the database commit.

```text
                Payment Service

          Debit Account ✔

          Credit Account ✔

          Commit ✔

               │
               X

Network Failure

               │

Customer never receives the response
```

From the server's perspective:

```text
Payment Completed
```

From the customer's perspective:

```text
Payment Failed
```

Two completely different views of the same transaction.

---

# What Will the Customer Do?

Most people click the button again.

```text
Transfer

↓

No Response

↓

Transfer Again
```

Now the server receives **the same request twice**.

---

# Without Idempotency

### First Request

```text
Balance

₹50,000

↓

Transfer ₹10,000

↓

₹40,000
```

---

Second request

```text
₹40,000

↓

Transfer ₹10,000

↓

₹30,000
```

The customer just lost **₹20,000**.

Even though they intended to transfer only ₹10,000.

---

# The Root Cause

Did the retry cause the problem?

No.

The retry only exposed a deeper issue.

The real problem is:

> **The server cannot distinguish a new request from a duplicate request.**

---

# What is Idempotency?

An operation is **idempotent** if executing it multiple times has the same final effect as executing it once.

Notice the phrase:

**Final effect**

Not:

- Same response time
    
- Same logs
    
- Same database queries
    

Only the final business state matters.

---

# Example 1 — Light Switch

Imagine a light.

Current state:

```text
OFF
```

Command:

```text
Turn OFF
```

Execute once.

```text
OFF
```

Execute again.

```text
OFF
```

Execute 100 times.

```text
OFF
```

Final state doesn't change.

This is idempotent.

---

# Example 2 — Addition

Current balance

```text
₹100
```

Operation

```text
Add ₹50
```

Once

```text
₹150
```

Twice

```text
₹200
```

Three times

```text
₹250
```

Different final state every time.

Not idempotent.

---

# HTTP Methods and Idempotency

This is why HTTP defines idempotent methods.

---

## GET

```http
GET /customers/10
```

Read data.

Execute 1000 times.

Customer remains the same.

Idempotent.

---

## DELETE

Suppose

```text
Customer Exists
```

DELETE

↓

Customer Removed

DELETE again

↓

Still removed

Final state

```text
Deleted
```

Idempotent.

---

## PUT

```http
PUT /customer/10
```

Body

```json
{
  "name":"John"
}
```

Run once.

```text
John
```

Run again.

```text
John
```

Run 100 times.

```text
John
```

Idempotent.

---

## POST

```http
POST /payments
```

Run once.

```text
Payment Created
```

Run again.

```text
Another Payment Created
```

Run again.

```text
Third Payment Created
```

Not idempotent.

---

# Why Payments Are Dangerous

Suppose

```http
POST /transfer
```

Customer retries.

Without protection

```text
Request 1

↓

Debit ₹10,000

↓

Success
```

Request 2

↓

Debit ₹10,000

↓

Success

Now

```text
₹20,000
```

gone.

---

# Enterprise Solution

The client generates

```text
Idempotency Key
```

Example

```text
TXN-839274982347
```

Every retry sends

```http
POST /payments

Idempotency-Key:

TXN-839274982347
```

Notice

Even retries send **the same key**.

---

# Server Flow

```text
Incoming Request

↓

Read Idempotency Key

↓

Already Exists?

      │
Yes   │   No
      ▼
Return Old Result

          OR

Process Payment
```

This is the heart of idempotency.

---

# Database Design

Enterprise applications usually have an `idempotency` table.

```text
+----------------------------------------------+
| idempotency_key | status | response |
+----------------------------------------------+
| TXN12345        | SUCCESS| Payment OK |
| TXN98765        | FAILED | Timeout    |
+----------------------------------------------+
```

---

# Request Flow

Customer

↓

Transfer

↓

Check Table

↓

Key Exists?

↓

No

↓

Process Payment

↓

Save Key

↓

Return Success

---

Second request

↓

Same Key

↓

Found

↓

Return Existing Response

No money is transferred again.

---

# Spring Boot Entity

```java
@Entity
public class IdempotencyRecord {

    @Id
    private String idempotencyKey;

    private String response;

    private String status;

}
```

---

# Service Logic

```java
public PaymentResponse transfer(
        PaymentRequest request,
        String idempotencyKey) {

    Optional<IdempotencyRecord> record =
            repository.findById(idempotencyKey);

    if(record.isPresent()){

        return deserialize(record.get().getResponse());

    }

    PaymentResponse response =
            processPayment(request);

    repository.save(
        new IdempotencyRecord(
            idempotencyKey,
            serialize(response),
            "SUCCESS"));

    return response;
}
```

This is the core idea used in many payment platforms.

---

# Sequence Diagram

```text
Client
   │
   │ POST /payment
   │ Idempotency-Key: ABC123
   ▼
Payment Service
   │
   ▼
Check Database
   │
   ├──────────────┐
   │              │
Key Exists?       │
   │              │
 No              Yes
   │              │
   ▼              ▼
Process      Return Stored
Payment      Response
   │
   ▼
Save Key
   │
   ▼
Return Response
```

---

# But There Is a Problem...

Imagine two identical requests arrive at exactly the same time.

```text
Request A

↓

Check Key

↓

Not Found
```

At the same time:

```text
Request B

↓

Check Key

↓

Not Found
```

Now both proceed to process the payment.

Congratulations!

You have just charged the customer twice.

This is called a **race condition**.

---

# Enterprise Solution

Never rely only on:

```java
findById()
```

Use:

- Database **UNIQUE** constraint on the idempotency key.
    
- A transaction.
    
- Insert the key atomically.
    
- If another request already inserted it, catch the duplicate-key exception and return the stored response.
    

For example:

```sql
CREATE TABLE idempotency_record (
    idempotency_key VARCHAR(100) PRIMARY KEY,
    status VARCHAR(20),
    response JSONB
);
```

The primary key guarantees that only one row can exist for a given idempotency key.

---

# Where Does the Idempotency Key Come From?

Usually the **client generates it**, because only the client knows which retries belong to the same logical operation.

Examples:

```text
Mobile App

↓

UUID

↓

550e8400-e29b-41d4-a716-446655440000
```

or

```text
Checkout Page

↓

Order UUID

↓

Retry uses the same UUID
```

If the server generated a new key for every request, retries would not be recognized as duplicates.

---

# Interview Question

### Why is Retry dangerous for POST APIs?

Because POST usually creates or changes state. If the first request succeeds but the response is lost, retrying without idempotency can perform the operation multiple times, leading to duplicate payments, orders, or other side effects.

---

# Interview Question

### Is POST always non-idempotent?

By HTTP semantics, **POST is not guaranteed to be idempotent**. However, you can **design** a POST endpoint to behave idempotently by requiring an idempotency key and ensuring duplicate requests return the original result instead of executing again.

---

# What We Learned

- Retry is safe only when the operation can tolerate repeated execution.
    
- Idempotency is a property of the **business operation**, not just the HTTP method.
    
- Payment systems rely on idempotency keys to safely retry requests.
    
- Database constraints and transactions are essential to prevent race conditions.
    
- Idempotency is one of the core building blocks of reliable distributed systems.
    

---

# Next Chapter — Exponential Backoff

So far, our retries look like this:

```text
Attempt 1
   │
Fail
   │
Attempt 2 (immediately)
   │
Fail
   │
Attempt 3 (immediately)
```

This creates sudden bursts of traffic.

In the next chapter, we'll answer:

- Why immediate retries make outages worse.
    
- What **Exponential Backoff** is.
    
- How companies like Amazon and Google spread retries over time.
    
- How to configure exponential backoff with **Resilience4j**.
    
- Why **Jitter** is added on top of exponential backoff to prevent synchronized retry storms.