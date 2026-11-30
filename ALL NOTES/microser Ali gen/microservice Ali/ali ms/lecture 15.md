---
notion_page_id: 3f5db6aa-17a8-81db-ae74-eaa18c89d22b
---
Good question. This is where **DDD's domain model and the database model are different things**.

Given:

```java
public class Payment extends AggregateRoot<PaymentId> {

    private final OrderId orderId;
    private final CustomerId customerId;
    private final Money price;
}
```

**the database does NOT store `OrderId`, `CustomerId`, and `Money` as Java objects.**

It stores their underlying values.

---

# 1. First understand what these types probably are

In DDD, you probably have something like:

```java
public class OrderId {
    private final UUID value;
}
```

```java
public class CustomerId {
    private final UUID value;
}
```

```java
public class PaymentId {
    private final UUID value;
}
```

And:

```java
public class Money {
    private final BigDecimal amount;
}
```

Possibly:

```java
public class Money {
    private final BigDecimal amount;
    private final Currency currency;
}
```

So your domain model is:

```text
Payment
│
├── PaymentId
│      └── UUID
│
├── OrderId
│      └── UUID
│
├── CustomerId
│      └── UUID
│
└── Money
       └── BigDecimal
```

The domain model uses **rich types**.

---

# 2. What gets stored in the database?

Suppose:

```text
PaymentId  =  P100
OrderId    =  O500
CustomerId =  C200
Money      =  1499.50
```

Your database could simply have:

```text
payment
------------------------------------------------
id          order_id       customer_id    price
P100        O500           C200           1499.50
```

So:

```java
PaymentId paymentId
```

becomes:

```sql
id UUID
```

and:

```java
OrderId orderId
```

becomes:

```sql
order_id UUID
```

and:

```java
CustomerId customerId
```

becomes:

```sql
customer_id UUID
```

and:

```java
Money price
```

might become:

```sql
price NUMERIC(10,2)
```

---

# 3. The important part: JPA needs to know how to map them

This:

```java
private final OrderId orderId;
```

**doesn't automatically tell JPA how to store `OrderId`.**

JPA needs mapping information.

If `OrderId` is a value object, you might use `@Embeddable`.

For example:

```java
@Embeddable
public class OrderId {

    private UUID value;
}
```

Then:

```java
@Embedded
private OrderId orderId;
```

JPA can map the value inside `OrderId`.

You could end up with:

```text
payment
---------------------------------
id
order_id
customer_id
price
```

---

# 4. Another common DDD approach

You could make the domain ID a wrapper:

```java
public record OrderId(UUID value) {
}
```

and then create a persistence entity separately:

```java
@Entity
@Table(name = "payments")
public class PaymentEntity {

    @Id
    private UUID id;

    private UUID orderId;

    private UUID customerId;

    private BigDecimal price;
}
```

Then you have:

```text
                 DOMAIN

Payment
│
├── PaymentId
├── OrderId
├── CustomerId
└── Money


                 DATABASE

PaymentEntity
│
├── UUID id
├── UUID orderId
├── UUID customerId
└── BigDecimal price
```

The persistence layer translates between them.

This is actually a very common approach in **DDD + Hexagonal/Clean Architecture**.

---

# 5. What about `AggregateRoot<PaymentId>`?

This:

```java
public class Payment extends AggregateRoot<PaymentId>
```

probably means your base class contains:

```java
public abstract class AggregateRoot<ID> {

    private ID id;

    // domain event handling...
}
```

Therefore:

```java
Payment extends AggregateRoot<PaymentId>
```

means:

```text
Payment
   │
   └── id : PaymentId
```

And eventually the database stores the underlying ID:

```sql
id UUID PRIMARY KEY
```

It doesn't store something like:

```text
PaymentId object
```

because databases don't understand Java objects.

---

# 6. So your payment table could be

For example:

```sql
CREATE TABLE payment.payments
(
    id UUID PRIMARY KEY,
    order_id UUID NOT NULL,
    customer_id UUID NOT NULL,
    price NUMERIC(10,2) NOT NULL
);
```

Then:

```text
Java                                      Database

Payment
│
├── PaymentId ────────────────→ id
│                               UUID
│
├── OrderId ──────────────────→ order_id
│                               UUID
│
├── CustomerId ───────────────→ customer_id
│                               UUID
│
└── Money ────────────────────→ price
                                NUMERIC
```

---

# 7. Very important: `OrderId` does NOT mean a database relationship

This is where DDD can initially be confusing.

You have:

```java
private final OrderId orderId;
```

That **does not mean**:

```java
@OneToOne
private OrderEntity order;
```

It can simply mean:

> "The Payment aggregate knows the identity of the Order aggregate."

So:

```text
Order Aggregate
     │
     │ ID = O100
     │
     ↓
Payment Aggregate
     │
     │ orderId = O100
     ↓
```

The Payment doesn't need to contain an `Order` object.

This is actually a very important DDD principle:

```text
Payment
   │
   └── OrderId
```

rather than:

```text
Payment
   │
   └── Order
        │
        ├── OrderItems
        ├── Address
        └── ...
```

The payment aggregate references the **identity** of another aggregate, not the other aggregate itself.

---

# 8. Think about your Food Ordering system

You might have:

```text
Order Aggregate
────────────────────────
OrderId
CustomerId
RestaurantId
Money
OrderItems
Address
...
```

and:

```text
Payment Aggregate
────────────────────────
PaymentId
OrderId
CustomerId
Money
...
```

The database might be:

```text
orders
────────────────────────
id
customer_id
restaurant_id
price
...


payments
────────────────────────
id
order_id
customer_id
price
...
```

There is no requirement for:

```java
Payment
   ↓
OrderEntity
```

Instead:

```java
Payment
   ↓
OrderId
```

That's **much closer to the DDD aggregate-boundary idea**.

---

## The key idea

Your domain model:

```java
private final OrderId orderId;
private final CustomerId customerId;
private final Money price;
```

is expressing **business concepts**.

The database ultimately stores their primitive/persistable values:

```text
OrderId    → UUID
CustomerId → UUID
Money      → NUMERIC
PaymentId  → UUID
```

So **DDD gives you rich types in the domain**, while the persistence layer decides how those types are flattened into database columns.