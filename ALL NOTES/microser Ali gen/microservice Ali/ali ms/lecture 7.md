---
notion_page_id: 3f5db6aa-17a8-81ab-9683-e0bc1b4cfec1
---
This is exactly the right question.

Most people learn DDD by memorizing terms like _Aggregate_, _Entity_, _Value Object_, _Repository_, etc. That almost never works. The real skill is learning **how to think** when designing a system.

The diagram is **not the goal**. It is the **result** of a design process.

---

# The crux of DDD

Forget all the terminology for a moment.

The fundamental question DDD asks is:

> **"How does this business actually work?"**

Not

> "How should my database tables look?"

Not

> "What classes should I create?"

Not

> "How do I use Spring Boot?"

DDD starts with **business behavior**.

---

# Traditional thinking

Suppose someone asks you to build an order system.

Most developers immediately think:

```text
Customer Table

Restaurant Table

Order Table

Product Table

OrderItem Table
```

This is **database-first thinking**.

---

DDD asks a different question.

Imagine you're the restaurant owner.

A customer places an order.

What actually happens?

You may answer:

```
Customer selects restaurant.

Customer selects products.

Restaurant verifies products exist.

Restaurant verifies it is open.

Order calculates total.

Payment happens.

Restaurant accepts order.

Kitchen prepares food.

Delivery starts.

Customer receives order.
```

Notice something.

You never mentioned

```
Table

Entity

Repository

DTO
```

You only described the **business process**.

That is the beginning of DDD.

---

# Step 1 — Discover the business

This is the most important step.

Suppose someone says

"We are building an online bookstore."

Don't open IntelliJ.

Instead ask questions like

```
Who uses the system?

What can they do?

What are the important business rules?

What should never happen?

What events happen?

What changes over time?
```

Example

```
Customer buys book.

Inventory decreases.

Payment succeeds.

Shipment starts.

Refund happens.
```

You're discovering the language of the business.

This is called the **Ubiquitous Language**.

---

# Step 2 — Find the nouns

Read the business description.

```
Customer places Order.

Restaurant accepts Order.

Product belongs to Restaurant.

Payment pays Order.

Delivery delivers Order.
```

Underline the nouns.

```
Customer

Order

Restaurant

Product

Payment

Delivery
```

These are candidates.

Some become

- Entity
    

Some become

- Value Object
    

Some become

- Aggregate
    

Don't decide immediately.

---

# Step 3 — Find the verbs

Now underline the actions.

```
Place Order

Pay Order

Approve Order

Cancel Order

Prepare Food

Deliver Order
```

These become

Business behaviors.

Notice

DDD loves verbs.

Because behavior belongs in the domain.

---

# Step 4 — Find the business rules

Now ask

"What rules must never be broken?"

Example

```
Cannot pay twice.

Cannot cancel delivered order.

Cannot order inactive restaurant.

Cannot order unavailable product.

Total price equals sum of order items.

Order must have at least one item.
```

These rules are called **invariants**.

Protecting these invariants is the main job of your design.

---

# Step 5 — Find what must stay consistent

This is the hardest part.

Ask

"When this thing changes, what else must change in the same transaction?"

Example

When placing an order

```
Order created

Items added

Price calculated

Status = PENDING
```

All four must happen together.

So they belong together.

That becomes

```
Order Aggregate
```

---

Restaurant

```
Restaurant

Products

Availability
```

These change together.

Different aggregate.

---

Customer

```
Customer

Reward points

Membership
```

Different aggregate.

---

Now your aggregates appear naturally.

Not because a book said so.

---

# Step 6 — Find the Aggregate Root

Inside every aggregate ask

"Who is in charge?"

Example

```
Order

OrderItem

Price

Tracking
```

Who should control everything?

Obviously

```
Order
```

So

```
Order
```

becomes Aggregate Root.

Nobody should modify OrderItem directly.

Everything goes through Order.

---

# Step 7 — Find Value Objects

Ask

"What has no lifecycle?"

Example

```
Money

Address

Email

PhoneNumber

Quantity

Percentage
```

These don't really exist independently.

Nobody says

"Delete Money #15"

Money is just a value.

Those become Value Objects.

---

# Step 8 — Find Domain Events

Ask

"What happened that other parts of the system care about?"

Example

```
OrderCreated

PaymentCompleted

OrderCancelled

ShipmentStarted

RefundCompleted
```

Past tense.

Always.

Because they describe facts.

---

# Step 9 — Find bounded contexts

Eventually you'll realize

```
Ordering

Payment

Inventory

Shipping

Customer
```

are different businesses.

These become

```
Order Service

Payment Service

Inventory Service

Shipping Service
```

Each owns its own model.

---

# Notice what happened

We never started by writing Java.

We started with conversations.

Then

```
Business

↓

Language

↓

Rules

↓

Behaviors

↓

Aggregates

↓

Entities

↓

Value Objects

↓

Repositories

↓

Code
```

That's the DDD flow.

---

# The mindset

Whenever someone gives you a problem, train yourself to think like this:

```
1. What business are we solving?

2. Who participates?

3. What actions happen?

4. What rules exist?

5. What data changes together?

6. Who owns those rules?

7. Which objects have identity?

8. Which objects are just values?

9. What events happen?

10. Which services communicate?
```

If you answer these ten questions, the class diagram almost draws itself.

---

# How I want us to practice

I don't want to teach you DDD by giving definitions like "an Aggregate is...". Instead, we'll design systems the way a senior architect would.

We'll use the same workflow every time:

1. **Read the business requirements** (ignore code completely).
    
2. **Extract the ubiquitous language** (nouns and verbs).
    
3. **Identify business rules and invariants**.
    
4. **Discover aggregates and aggregate roots**.
    
5. **Identify entities and value objects**.
    
6. **Identify domain events**.
    
7. **Draw the domain model**.
    
8. **Only then** write the Java classes.
    

We'll repeat this for different domains—food ordering, banking, library management, e-commerce, ride sharing, etc. After a few iterations, you'll stop thinking in terms of tables and start thinking in terms of business models. That's the shift DDD is trying to achieve, and it's the skill that makes designing systems much more natural.