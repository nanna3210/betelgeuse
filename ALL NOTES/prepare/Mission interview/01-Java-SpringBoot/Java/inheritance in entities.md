---
notion_page_id: 3f5db6aa-17a8-8132-8177-d84d0a2cf5ea
---
Perfect 👍 this is related to **JPA (Java Persistence API)** and how we handle **inheritance in entities** when storing them in a database.

Let’s break it down step by step.

---

# 🔹 Problem

In Java, you can have inheritance like:

```java
class Payment { ... }
class CreditCardPayment extends Payment { ... }
class UpiPayment extends Payment { ... }
```

But in a **relational database (SQL)**, there’s no direct concept of inheritance.  
👉 JPA gives us `@Inheritance` and `@DiscriminatorValue` to map this hierarchy into tables.

---

# 🔹 `@Inheritance`

This annotation goes on the **base entity class**.  
It tells JPA **how to map the inheritance hierarchy** into tables.

There are 3 strategies:

### 1. `SINGLE_TABLE` (default)

- All subclasses go into **one single table**.
    
- A special column (discriminator column) decides which type it is.
    

```java
@Entity
@Inheritance(strategy = InheritanceType.SINGLE_TABLE)
@DiscriminatorColumn(name = "payment_type", discriminatorType = DiscriminatorType.STRING)
public abstract class Payment {
    @Id
    private Long id;
    private double amount;
}
```

```java
@Entity
@DiscriminatorValue("CARD")
public class CreditCardPayment extends Payment {
    private String cardNumber;
}
```

```java
@Entity
@DiscriminatorValue("UPI")
public class UpiPayment extends Payment {
    private String upiId;
}
```

📌 Database table (`Payment`):

|id|amount|payment_type|cardNumber|upiId|
|---|---|---|---|---|
|1|1000|CARD|1234-5678|NULL|
|2|500|UPI|NULL|xyz@upi|

---

### 2. `JOINED`

- Base class fields in one table.
    
- Subclass fields in separate tables, joined by foreign key.
    

```java
@Entity
@Inheritance(strategy = InheritanceType.JOINED)
public abstract class Payment {
    @Id
    private Long id;
    private double amount;
}
```

📌 Database tables:

**Payment**

|id|amount|
|---|---|
|1|1000|
|2|500|

**CreditCardPayment**

|id|cardNumber|
|---|---|
|1|1234-5678|

**UpiPayment**

|id|upiId|
|---|---|
|2|xyz@upi|

---

### 3. `TABLE_PER_CLASS`

- Each subclass has its own table (duplicate columns for base fields).
    
- No shared table.
    

```java
@Entity
@Inheritance(strategy = InheritanceType.TABLE_PER_CLASS)
public abstract class Payment {
    @Id
    private Long id;
    private double amount;
}
```

📌 Database tables:

**CreditCardPayment**

|id|amount|cardNumber|
|---|---|---|

**UpiPayment**

|id|amount|upiId|
|---|---|---|

---

# 🔹 `@DiscriminatorValue`

Used only in **SINGLE_TABLE** strategy.  
It sets the value stored in the discriminator column to identify the subclass.

```java
@Entity
@DiscriminatorValue("CARD")
public class CreditCardPayment extends Payment { ... }

@Entity
@DiscriminatorValue("UPI")
public class UpiPayment extends Payment { ... }
```

So in the database, `payment_type` column will contain `"CARD"` or `"UPI"`.

---

# ✅ Summary

- `@Inheritance` → defines how inheritance hierarchy is mapped in DB.
    
    - `SINGLE_TABLE` (one table, fastest, but many nulls)
        
    - `JOINED` (normalized, more joins)
        
    - `TABLE_PER_CLASS` (separate tables, duplicates)
        
- `@DiscriminatorValue` → tells JPA what value to store in the discriminator column (only for SINGLE_TABLE).
    

---

Would you like me to also show you a **real Spring Boot example** (entity + repository + sample insert) so you can see how `@DiscriminatorValue` actually works in practice?