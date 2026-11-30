---
notion_page_id: 3f5db6aa-17a8-81bd-9d5d-de8bb99c8099
---
Nice — this annotation combo is just telling Hibernate **exactly how to generate IDs using a database sequence**. Let’s decode it piece by piece.

```java
@GeneratedValue(strategy = GenerationType.SEQUENCE, generator = "book_seq")
@SequenceGenerator(name = "book_seq", sequenceName = "book_seq", allocationSize = 1)
```

---

## 🧠 Big Picture

You are saying:

> “Use a **database sequence** named `book_seq` to generate IDs for this entity, and fetch **one ID at a time**.”

This is commonly used with **PostgreSQL** and **Oracle Database**.

---

## 🔍 Line 1: `@GeneratedValue(...)`

```java
@GeneratedValue(strategy = GenerationType.SEQUENCE, generator = "book_seq")
```

|Part|Meaning|
|---|---|
|`SEQUENCE`|Use a DB sequence to generate IDs|
|`generator = "book_seq"`|Use the sequence generator defined below with this name|

This tells Hibernate:  
👉 “Don’t use AUTO_INCREMENT or IDENTITY — use a sequence.”

---

## 🔍 Line 2: `@SequenceGenerator(...)`

```java
@SequenceGenerator(
    name = "book_seq",
    sequenceName = "book_seq",
    allocationSize = 1
)
```

This defines the **sequence details**.

|Attribute|Meaning|
|---|---|
|`name`|Internal name Hibernate uses to refer to this generator|
|`sequenceName`|Actual sequence name in the database|
|`allocationSize = 1`|Hibernate fetches **1 ID at a time** from DB|

---

## 🔄 What Happens When You Insert a Row

Suppose table is empty.

### Step 1 – Hibernate asks DB for next ID

```sql
select nextval('book_seq');
```

DB returns → `1`

### Step 2 – Hibernate inserts row

```sql
insert into book (id, title) values (1, 'Spring Boot');
```

### Step 3 – Next insert

Hibernate again calls:

```sql
select nextval('book_seq');
```

DB returns → `2`

So IDs go: **1, 2, 3, 4…**

---

## ⚖️ Why `allocationSize = 1` Matters

Default is **50** (if not specified).

### With `allocationSize = 1`

✔ IDs increase one-by-one  
✔ No gaps  
❌ More DB calls → slower

### With default `allocationSize = 50`

Hibernate does:

```sql
select nextval('book_seq'); -- returns 1
```

Hibernate reserves IDs **1–50** in memory  
Next 49 inserts don’t hit DB

✔ Faster  
❌ You may see ID jumps (e.g., 1 → 51)

---

## 🧾 Simple Meaning in One Line

> “Use a database sequence named `book_seq` to generate IDs, and ask the database for a new ID every time an entity is inserted.”

---

## 🎯 Interview Answer

> “This configuration tells Hibernate to use a database sequence called `book_seq` for ID generation, and with `allocationSize = 1`, Hibernate fetches one ID per insert instead of preallocating blocks.”

---

Want next:  
👉 Why IDs sometimes jump from 1 to 51 when allocationSize is not 1

Perfect — this is one of the **most confusing but most asked Hibernate questions** 😄  
Let’s make the “ID jump” crystal clear.

---

# 🤯 Problem: Why Do IDs Jump From 1 → 51?

You insert **one record**, but the next ID suddenly becomes **51** instead of 2.

This happens when using:

```java
@SequenceGenerator(name="book_seq", sequenceName="book_seq")
```

👉 because the **default `allocationSize` = 50**

---

## 🧠 What Hibernate Is Trying To Do

Hibernate is optimizing performance.

Instead of asking the database for an ID every time, it says:

> “Hey DB, give me a **block of 50 IDs**. I’ll use them myself.”

---

## 🔄 Step-by-Step Example

### Database sequence starts at:

```
book_seq = 1
```

### First time Hibernate needs an ID

Hibernate runs:

```sql
SELECT nextval('book_seq');
```

Database returns: **1**

Hibernate now **reserves 50 IDs in memory**:

```
1 → 50
```

But **only one row is inserted**:

|ID|TITLE|
|---|---|
|1|Book A|

---

## 💥 Application Restarts

Hibernate forgets it had IDs 2–50 in memory.

Next time it starts, it asks DB again:

```sql
SELECT nextval('book_seq');
```

Database now returns **51**

Now Hibernate reserves:

```
51 → 100
```

So next inserted row becomes:

|ID|
|---|
|51|

And that’s why you see the jump.

---

## 📊 Visual Timeline

|Event|Sequence Value|Inserted ID|
|---|---|---|
|App start|DB gives 1|1|
|Hibernate reserves|1–50|(only 1 used)|
|App restarts|DB gives 51|51|
|Hibernate reserves|51–100||

---

## ⚖️ Why Hibernate Does This

Because DB calls are expensive.

|Without allocation|With allocation (50)|
|---|---|
|50 inserts → 50 DB calls|50 inserts → 1 DB call|
|Slower|Faster 🚀|

---

## 🛠 How To Avoid ID Jumps

If you want sequential IDs without gaps:

```java
@SequenceGenerator(
    name = "book_seq",
    sequenceName = "book_seq",
    allocationSize = 1
)
```

Now Hibernate asks DB **every time**, so IDs go:

```
1, 2, 3, 4…
```

But performance is slower.

---

## 🎯 Interview-Ready Explanation

> “Hibernate preallocates ID blocks using the sequence allocationSize (default 50) to reduce database round trips. If the application restarts before using all reserved IDs, the next request fetches the next block, causing ID jumps like 1 to 51.”

---

Want next?

👉 How this affects **clustered applications with multiple servers**