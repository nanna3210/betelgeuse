---
notion_page_id: 3f5db6aa-17a8-81e3-af96-ccf23d673e5d
---
This is actually a **good first attempt**. More importantly, you're thinking in terms of **business rules**, not database tables. That's exactly the mindset we want.

Now let's review it as if we were in an architecture design meeting.

---

# Restaurant Aggregate

## Aggregate Root

```text
Restaurant
```

Excellent. 👍

There should only be **one entry point** to modify the restaurant.

Nobody should directly modify a `Product`.

Instead,

```java
restaurant.addProduct(...);
restaurant.changeProductPrice(...);
restaurant.activate();
restaurant.deactivate();
```

Everything goes through `Restaurant`.

---

# Fields

You wrote

```text
restaurantId
name
active
products
```

I'd expand it a little.

```java
Restaurant
-----------
RestaurantId restaurantId
String name
boolean active
Address address
RestaurantStatus status
List<Product> products
```

You may later add

```java
OpeningHours openingHours
CuisineType cuisineType
Rating rating
```

Notice those are business concepts.

---

# Product

Now we need to decide:

Is Product

- Entity?
    
- Value Object?
    

This is an interesting discussion.

I'd say **Entity**.

Why?

Because this product exists over time.

Imagine

```text
Chicken Biryani
```

Tomorrow

price changes

↓

description changes

↓

availability changes

↓

image changes

↓

ingredients change

It is still the same Product.

Therefore

```java
Product
--------
ProductId
Name
Money price
boolean available
```

is an Entity.

---

# Business Rules

You wrote

```text
Restaurant cannot accept orders if inactive.
```

Excellent.

Let's keep adding.

---

### Rule 1

```text
Restaurant must be active before accepting orders.
```

---

### Rule 2

```text
Product must belong to this restaurant.
```

Example

Restaurant A

cannot sell

Restaurant B's Pizza.

---

### Rule 3

```text
Ordered product must exist.
```

Customer cannot order

```text
Pizza #999
```

if it doesn't exist.

---

### Rule 4

```text
Ordered quantity must be positive.
```

No

```text
-5 Burgers
```

---

### Rule 5

```text
Unavailable products cannot be ordered.
```

Example

```text
Ice Cream

available = false
```

Customer cannot buy it.

---

### Rule 6

```text
Product price cannot be negative.
```

Exactly what you wrote.

---

### Rule 7

```text
Restaurant cannot contain duplicate products.
```

No

```text
Chicken Burger

Chicken Burger
```

twice.

---

### Rule 8

```text
Removing a product that is currently being ordered
may not be allowed.
```

Business dependent.

---

### Rule 9

```text
Inactive restaurant cannot modify menu.
```

Maybe.

Depends on business.

---

# Behaviors

This is the part beginners usually forget.

DDD is about **behavior**, not data.

Instead of

```java
setPrice()
setName()
setActive()
```

think

```java
activate()

deactivate()

addProduct()

removeProduct()

changeProductPrice()

markProductUnavailable()

markProductAvailable()

validateOrder()

findProduct()
```

Notice these are verbs.

---

# Value Objects

Inside Restaurant

I'd expect

```text
RestaurantId

Money

Address
```

All Value Objects.

---

# Domain Events

Whenever something important happens.

```text
RestaurantActivated

RestaurantDeactivated

ProductAdded

ProductRemoved

ProductPriceChanged

ProductAvailabilityChanged
```

Notice

Everything is in the **past tense**.

---

# One important improvement

You wrote

> Restaurant aggregate root enforces invariants across products.

This sentence is **100% correct**, but let's make it more concrete.

Instead of saying:

> "Restaurant enforces invariants"

Ask:

> **"What methods should exist so nobody can violate those rules?"**

For example:

```java
restaurant.changeProductPrice(productId, newPrice);
```

Inside this method:

```java
if (!active)
    throw RestaurantInactiveException();

if (newPrice.isNegative())
    throw InvalidPriceException();

product.changePrice(newPrice);
```

See what happened?

The **business rules are protected by the Aggregate Root**.

That is exactly what "enforcing invariants" means.

---

# Overall Evaluation

If I were interviewing you for a backend/DDD role, I'd score this as:

|Area|Rating|Comments|
|---|---|---|
|Business thinking|⭐⭐⭐⭐☆|Good focus on rules rather than tables.|
|Aggregate identification|⭐⭐⭐⭐⭐|Correct choice of `Restaurant` as the Aggregate Root.|
|Business rules|⭐⭐⭐⭐☆|Solid start; more invariants can be discovered with experience.|
|Entity design|⭐⭐⭐⭐☆|Good foundation; adding `ProductId`, `Address`, and status would make it richer.|
|Behavior-first modeling|⭐⭐⭐☆☆|This is the next area to strengthen—think in terms of methods and business actions, not just fields.|

You're off to a strong start.

---

## Next challenge (this is where DDD becomes interesting)

So far we've designed things that are relatively straightforward.

Now let's design the **Order Aggregate**.

This is the heart of the food ordering system and where most of the business complexity lives.

I won't give you hints this time.

Design it from scratch using this template:

```text
Aggregate Root:
Order

Fields:

Entities:

Value Objects:

Business Rules (at least 10):

Behaviors (methods):

Domain Events:
```

When you're done, we'll review it together, refine it, and you'll see how a real DDD aggregate evolves from business rules rather than from a database schema.