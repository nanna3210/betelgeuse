---
notion_page_id: 3f5db6aa-17a8-81ea-b1e4-f047df0c0513
---
Excellent. Now we reach the point where **DDD starts making sense**.

Today I'm going to teach you something that I wish someone had taught me when I first learned DDD.

---

# The Golden Decision Framework

Every time you discover a business concept, ask these questions **in order**.

```text
                 New Business Concept
                         │
                         ▼
          Does it have its own identity?
                  /              \
                No                Yes
                │                  │
                ▼                  ▼
         Value Object      Can it live alone?
                               /      \
                             No        Yes
                             │          │
                             ▼          ▼
                    Entity inside    Aggregate Root
                     Aggregate
```

This one diagram can solve about **80% of DDD design decisions**.

Let's understand it.

---

# Step 1 - Does it have identity?

This is the first question.

Imagine I ask you.

## Money

```text
₹500
```

Suppose I throw away one ₹500 note and give you another ₹500 note.

Did anything change?

No.

Because you don't care **which** ₹500.

You only care about the value.

Therefore

```text
Money
```

is a

```text
Value Object
```

---

Another example

## Address

```text
MG Road

Bangalore

560001
```

Tomorrow I recreate another Address object with exactly the same values.

Business says

"It's the same address."

Therefore

```text
Address
```

is

```text
Value Object
```

---

Now

## Customer

Customer #101

Tomorrow another customer comes.

Same name.

Same phone.

Same address.

Same age.

Same everything.

Are they the same customer?

No.

Because identity matters.

Therefore

```text
Customer
```

is an Entity.

---

# Rule 1

> If identity matters, it is an Entity.

---

# Step 2 - Can it exist by itself?

Suppose

```text
OrderItem
```

has

```text
OrderItemId
```

Identity exists.

So

OrderItem is an Entity.

Now ask

Can OrderItem live independently?

Imagine

```text
OrderItem

Burger x2
```

No Order.

Does that make sense?

No.

An OrderItem without an Order is meaningless.

Therefore

OrderItem is **not** an Aggregate Root.

It is an Entity **inside** Order.

---

Another example

Product

Can Product exist without Restaurant?

Usually

Yes.

Restaurant manages products.

Product has its own lifecycle.

Therefore

Product may become an Aggregate Root **or** an Entity depending on the business.

This is why DDD has no universal answers.

Business decides.

---

# Rule 2

> If it has identity but cannot live independently, it's usually an Entity inside an Aggregate.

---

# Step 3 - Who protects it?

Suppose

OrderItem price changes.

Should OrderItem decide?

No.

Because changing the price affects

- total
    
- taxes
    
- discounts
    
- payment amount
    

Who knows all of that?

Order.

Therefore

Order protects OrderItem.

---

Think of it like a family.

```text
          Order
            │
      ┌─────┴─────┐
      │           │
 OrderItem    OrderItem
      │           │
 Product     Product
```

Children don't make family decisions.

Parent does.

The Aggregate Root is the parent.

---

# Now let's classify every object

This is how an architect thinks.

---

## Customer

Identity?

✅ Yes

Can live alone?

✅ Yes

Business manages it independently?

✅ Yes

Result

```text
Aggregate Root
```

---

## Restaurant

Identity?

✅ Yes

Can live alone?

✅ Yes

Result

```text
Aggregate Root
```

---

## Order

Identity?

✅ Yes

Independent?

✅ Yes

Result

```text
Aggregate Root
```

---

## Payment

Identity?

✅ Yes

Independent?

✅ Yes

Result

```text
Aggregate Root
```

---

## Delivery

Identity?

✅ Yes

Independent?

✅ Yes

Result

```text
Aggregate Root
```

---

## OrderItem

Identity?

✅ Yes

Independent?

❌ No

Result

```text
Entity
```

---

## Product Snapshot

Identity?

No.

We only copied

```text
Name

Price
```

Therefore

```text
Value Object
```

Notice

Restaurant Product

≠

Order Product

They represent different concepts.

---

## Address

Identity?

❌

Result

```text
Value Object
```

---

## Money

Identity?

❌

Result

```text
Value Object
```

---

## TrackingId

Interesting.

People often think

TrackingId

=

Entity.

Wrong.

TrackingId is simply a value.

The Order owns it.

Therefore

```text
TrackingId
```

is

```text
Value Object
```

---

# The Second Golden Rule

Every Aggregate Root answers one question.

## Customer

Responsible for

```text
Customer lifecycle
```

---

## Restaurant

Responsible for

```text
Restaurant rules
```

---

## Order

Responsible for

```text
Order rules
```

---

## Payment

Responsible for

```text
Payment rules
```

---

Notice

No overlap.

That's called **high cohesion**.

---

# Why Order stores only CustomerId

This confuses almost everyone.

Imagine Order contains

```java
Customer customer;
Restaurant restaurant;
```

Now imagine

```text
Restaurant changes address
```

Why should Order suddenly become dirty?

Or

Customer changes email.

Should Order now be updated?

No.

Order doesn't care.

It only needs

```text
Who placed me?
```

So

```java
CustomerId
```

is enough.

DDD tries to **reduce coupling** between aggregates.

---

# The Third Golden Rule

**One transaction should modify only one Aggregate whenever possible.**

Imagine

```java
order.pay();
```

If that method also changes

- Customer
    
- Restaurant
    
- Payment
    
- Delivery
    

then one transaction spans four aggregates.

That's risky and tightly coupled.

Instead:

```text
Order Paid
        │
        ▼
Publish OrderPaid Event
        │
        ├────────► Payment Context
        │
        ├────────► Delivery Context
        │
        └────────► Notification Context
```

The Order doesn't directly modify those aggregates. It publishes an event, and the other bounded contexts react. This keeps each aggregate focused on its own invariants and makes the system easier to evolve.

---

# The Mental Model I Want You to Keep

When you receive a new requirement, don't think:

```text
Which classes should I create?
```

Think:

```text
1. What business problem exists?

2. What are the important business concepts?

3. Does each concept have identity?

4. Can it exist independently?

5. What business rules must always hold true?

6. Who should protect those rules?

7. What happened that other parts of the business need to know?
```

If you answer those questions, your aggregates, entities, value objects, and domain events will usually emerge naturally.

---

# Our Next Lesson

Now that you know **how to classify domain objects**, we'll tackle what I consider the hardest and most valuable DDD skill:

> **How do you discover aggregate boundaries?**

This is where most developers struggle. We'll work through examples and learn a repeatable approach for deciding **what belongs inside an aggregate and what should stay outside**. Once you understand aggregate boundaries, your DDD designs become much cleaner and easier to maintain.