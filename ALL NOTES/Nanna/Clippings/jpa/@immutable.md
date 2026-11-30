---
notion_page_id: 3f5db6aa-17a8-8104-b61e-cf6d6ffd8ad1
---
Excellent question. At first glance, immutable entities seem pointless because we often think of database rows as something we update. However, in many enterprise systems, there are tables that are **never supposed to be updated** by the application. For those, immutable entities are a perfect fit.

Let's look at real-world examples.

---

# What does `@Immutable` mean?

```java
@Entity
@Immutable
public class Country {
    ...
}
```

It means:

> "Hibernate, this entity is read-only. Load it if needed, but never generate `UPDATE` statements for it."

If someone does:

```java
Country country = countryRepository.findById(1L).get();

country.setName("Bharat");
```

Hibernate **will ignore the change** when the transaction commits.

---

# Use Case 1: Master Data ⭐⭐⭐⭐⭐

Almost every enterprise application has lookup tables.

```
country

id   name
---------------
1    India
2    USA
3    Japan
```

Or:

```
currency

id   code
----------------
1    INR
2    USD
3    EUR
```

Or:

```
gender

id   value
---------------
1    Male
2    Female
3    Other
```

The application only reads these values.

Customers should never be able to update them.

```java
@Entity
@Immutable
public class Country {

}
```

This is one of the most common uses.

---

# Use Case 2: Audit Tables ⭐⭐⭐⭐⭐

Suppose you have
```
customer_audit
id
customer_id
old_name
new_name
updated_by
updated_time
```
Once an audit record is written,
it should **never** change.

```
Customer updated
↓
Insert Audit Record
↓
Never modify again
```
Perfect candidate for `@Immutable`.

---

# Use Case 3: Transaction History (Banking)

Imagine:
```
transactions
txn_id
amount
date
status
```
Once a completed transaction is finalized,
you never update it.
Instead, you create another transaction for reversals or refunds.
Example:
```
TXN1001
Debit ₹1000
```
If a refund happens,
don't modify TXN1001.
Create
```
TXN1002
Credit ₹1000
```
The original transaction remains unchanged.
Many banking systems treat historical transaction records as immutable.

---

# Use Case 4: Event Store (Kafka/Event Sourcing)

Imagine your application stores events.

```
customer_events

id

event_type

payload

timestamp
```

Example:

```
CustomerCreated

CustomerAddressChanged

CustomerDeleted
```

Events represent facts that happened.

You don't change history.

You only append new events.

These entities are naturally immutable.

---

# Use Case 5: Database Views

Suppose your DBA creates

```sql
CREATE VIEW customer_summary
AS
SELECT ...
```

Your application only reads from it.

```java
@Entity
@Immutable
@Table(name="customer_summary")
public class CustomerSummary {

}
```

Perfect.

---

# Use Case 6: Product Catalog Snapshot

Suppose every night you receive

```
products_snapshot

product_id

price

brand

category
```

This is yesterday's snapshot.

Today's snapshot goes into another batch.

Nobody updates yesterday's data.

Immutable fits well here.

---

# Use Case 7: Regulatory Data

Government tax rates

```
tax_rate

year

percentage
```

Historical rates should not be edited.

You insert new rows for new years.

```
2023 -> 18%

2024 -> 20%
```

Never

```
UPDATE tax_rate
SET percentage=20
WHERE year=2023
```

Instead

```
INSERT

2025 -> 22%
```

---

# Why use `@Immutable` instead of "just don't call save()"?

Without `@Immutable`

```java
@Transactional
public void process() {

    Country c = repository.findById(1).get();

    c.setName("India123");   // accidental change
}
```

Hibernate sees:

```
Original

India

↓

Modified

India123
```

It generates:

```sql
UPDATE country
SET name='India123'
WHERE id=1;
```

Oops!

---

With `@Immutable`

Hibernate skips dirty checking for that entity.

```
Original

India

↓

Modified

India123

↓

Ignore changes
```

No update SQL.

This protects against accidental modifications.

---

# Performance Benefit

Because Hibernate knows the entity is read-only:

- No dirty checking
    
- No snapshot comparison
    
- Less memory usage in the persistence context
    
- Better performance when loading many read-only records
    

---

# Enterprise Example

Imagine an e-commerce system.

```
country
currency
state
city
language
tax_code
payment_type
shipping_method
```

These are configuration tables.

```
Customer
```

can change.

```
Order
```

can change.

```
Country
```

should not.

So:

```java
@Entity
@Immutable
public class Country {

}
```

```java
@Entity
public class Customer {

}
```

---

# Interview Answer

If an interviewer asks:

> **"Give me a real use case for Hibernate `@Immutable`."**

A strong answer is:

> "`@Immutable` is used for entities that are read-only from the application's perspective, such as master data (countries, currencies, tax codes), audit logs, historical transaction records, event-store tables, or database views. Marking these entities as immutable prevents accidental updates, avoids unnecessary dirty checking, and improves performance because Hibernate knows it never needs to generate `UPDATE` statements for those entities."

This is the kind of answer that demonstrates both Hibernate knowledge and an understanding of real enterprise system design.