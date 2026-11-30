---
notion_page_id: 3f5db6aa-17a8-8196-a62e-d137b9abde95
---
Excellent. Today we're going to learn what separates a **good Java developer** from a **DDD architect**.

# Lesson 4 — Aggregate Boundaries

If you master this lesson, almost every DDD diagram will suddenly make sense.

---

# The biggest mistake beginners make

Suppose someone gives you these classes:

```text
Customer

Order

Restaurant

Payment

Delivery

Product
```

A beginner thinks:

> "Great, six entities."

A DDD architect asks:

> **"Which of these should live together?"**

That single question defines your aggregates.

---

# What is an Aggregate?

Forget the textbook definition.

Imagine a **house**.

```
+----------------------------------+
|              House               |
|                                  |
|   Living Room                    |
|   Kitchen                        |
|   Bedroom                        |
|   Bathroom                       |
|                                  |
+----------------------------------+
```

The rooms belong together because they form **one house**.

You don't sell the kitchen independently.

You don't buy the bathroom separately.

The house owns everything.

Exactly the same idea.

```
+----------------------------------+
|             Order                |
|                                  |
| OrderItem                        |
| Product Snapshot                 |
| Tracking                         |
|                                  |
+----------------------------------+
```

Order owns everything.

---

# Aggregate = Consistency Boundary

This sentence is probably the most important in DDD.

> **An Aggregate is the boundary inside which all business rules must always be true.**

Let's unpack it.

Suppose this Order exists.

```
Order

Burger x2

Pizza x1

Total = ₹900
```

Can the total suddenly become

```
₹500
```

No.

That would violate the business.

So whenever anything changes inside the Order,

everything must remain consistent.

---

# Example

Customer changes quantity.

```
Burger x2

↓

Burger x5
```

Immediately

Order must update

```
Subtotal

↓

Total

↓

Tax

↓

Discount

↓

Final Amount
```

All of these belong together.

Therefore

they belong inside one Aggregate.

---

# Here's the secret question

When discovering aggregates, ask:

> **If X changes, what MUST change immediately?**

Example

```
OrderItem quantity changes
```

What changes?

```
Subtotal

↓

Total Price

↓

Discount

↓

Taxes
```

Since they change together,

they belong together.

---

Now another example.

Restaurant changes address.

Should Order total change?

No.

Should Payment change?

No.

Should Delivery history change?

No.

Therefore

Restaurant does NOT belong inside Order.

---

# Aggregate Boundary

Think of an aggregate like a fence.

```
           Outside

Customer

Restaurant

Payment

-------------------------
|                       |
|       Order           |
|                       |
|   OrderItem           |
|   Tracking            |
|   Total               |
|                       |
-------------------------

           Outside
```

Outside objects cannot randomly modify things inside.

Everything enters through

```
Order
```

the Aggregate Root.

---

# Let's test ourselves

## Example 1

Customer changes phone number.

Should Order change?

No.

So

Customer

↓

different Aggregate.

---

## Example 2

Restaurant changes menu.

Should existing Order change?

No.

Existing order already captured the menu snapshot.

Therefore

Restaurant

↓

different Aggregate.

---

## Example 3

Payment completed.

Should Order know?

Yes.

Order status changes.

But...

Should Payment object live inside Order?

No.

Because Payment has

- gateway
    
- transaction
    
- refund
    
- authorization
    
- settlement
    

Its lifecycle is much larger.

So

Payment

↓

different Aggregate.

They communicate using

```
OrderPaid Event
```

instead of direct object references.

---

# The Four Questions

Whenever you see a business object,

ask these four questions.

---

## Question 1

Does it always change together?

Example

```
Order

OrderItem

Total
```

Yes.

Same Aggregate.

---

Customer

Order

Do they always change together?

No.

Different Aggregate.

---

## Question 2

Can it survive alone?

OrderItem

without Order?

No.

Therefore

inside Order.

---

Restaurant

without Order?

Yes.

Separate Aggregate.

---

## Question 3

Who owns the business rules?

Example

```
Order total

Order status

Order validation
```

Who owns them?

Order.

Therefore

Order is Aggregate Root.

---

## Question 4

Would locking them together hurt performance?

Imagine

Restaurant

receives

```
10000 menu updates
```

Order receives

```
50000 orders
```

If Restaurant and Order were one Aggregate,

every order would lock restaurant data.

Terrible design.

Keep them separate.

---

# The Bank Example

Suppose we build a banking system.

Should

```
Customer

Account

Transaction
```

be one Aggregate?

Most beginners say

Yes.

Wrong.

Imagine

Customer changes email.

Should 20 million transactions become dirty?

Of course not.

Therefore

```
Customer
```

↓

Aggregate.

---

Account balance changes.

Should Transaction history change?

Yes.

Transaction is created.

Balance changes.

Everything stays consistent.

Therefore

```
Account

Transaction
```

may belong together,

depending on the business.

See?

Business decides.

---

# The Restaurant Example

Should Product belong to Restaurant?

Let's ask.

Can Product exist independently?

Maybe.

If products are shared globally

```
Coke

Pepsi

Sprite
```

then

Product

↓

Aggregate.

Restaurant merely references it.

---

If every restaurant owns its own menu

```
Restaurant A

Chicken Burger

Restaurant B

Chicken Burger
```

Those are different products.

Then Product belongs inside Restaurant.

Again,

business decides.

---

# The Rule That Changed My Thinking

Here's the sentence that many experienced DDD developers live by:

> **"Model transactions, not tables."**

Think about that.

Most people model

```
Database
```

DDD models

```
Business Transactions
```

Whatever must succeed or fail together

↓

belongs together.

---

# Final Mental Checklist

Whenever you start a new system, ask:

```
1. What business transaction is happening?

2. What must always remain consistent?

3. What changes together?

4. What has its own lifecycle?

5. What business rules must never be violated?

6. Who is responsible for protecting those rules?

7. Can this object exist independently?

8. If not, who owns it?
```

If you answer these eight questions, you can usually identify the correct aggregate boundaries.

---

# The Next Big Step

From here, we'll stop working with examples that I invent.

We'll take a **real business requirement document**, like one you might receive in a company, and design it together from scratch.

We'll go from:

- Requirement document
    
- Business analysis
    
- Ubiquitous language
    
- Event storming
    
- Aggregate discovery
    
- Entity/value object classification
    
- Domain events
    
- Repositories
    
- Module structure
    

By the end of that exercise, you'll see how a professional DDD model is built from a blank page. That's the closest experience to what software architects do in real projects.