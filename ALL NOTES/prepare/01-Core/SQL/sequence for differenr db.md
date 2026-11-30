---
notion_page_id: 3f5db6aa-17a8-810c-b59e-ee8500a8b4f8
---
Great question 👍 — **Yes, mostly — but with a small nuance.**

## 🧠 Short Answer

In **PostgreSQL** and **Oracle Database**, Hibernate will use a **sequence-based strategy by default** when you use:

```java
@GeneratedValue(strategy = GenerationType.AUTO)
```

So you usually **don’t need to explicitly write `SEQUENCE`** — Hibernate chooses it.

---

## 🔍 What Happens Behind the Scenes

### If you write:

```java
@Id
@GeneratedValue(strategy = GenerationType.AUTO)
private Long id;
```

Hibernate checks the database dialect:

|Database|What AUTO becomes|
|---|---|
|PostgreSQL|SEQUENCE ✅|
|Oracle|SEQUENCE ✅|
|MySQL|IDENTITY|
|SQL Server|IDENTITY|

So for PostgreSQL/Oracle → Hibernate automatically creates and uses a sequence.

---

## 🏗 Example (PostgreSQL)

Hibernate might create:

```sql
create sequence hibernate_sequence start 1 increment 50;
```

and use it to generate IDs.

---

## 🧩 When Should You Explicitly Use `SEQUENCE`?

You should define it manually when you want:

- A **custom sequence name**
    
- A specific **allocation size**
    
- Control over **multiple sequences per entity**
    

Example:

```java
@Id
@GeneratedValue(strategy = GenerationType.SEQUENCE, generator = "book_seq")
@SequenceGenerator(name = "book_seq", sequenceName = "book_seq", allocationSize = 1)
private Long id;
```

---

## ⚠️ Small but Important Note

If you use `AUTO`, Hibernate may use a **global default sequence** like:

```
hibernate_sequence
```

If you want one sequence per table → define your own with `@SequenceGenerator`.

---

## 🎯 Interview-Ready Answer

> “In PostgreSQL and Oracle, `GenerationType.AUTO` defaults to a sequence-based strategy, so Hibernate uses sequences automatically. We explicitly define `GenerationType.SEQUENCE` only when we need custom sequence names or allocation settings.”

---

Want next:  
👉 Difference between `allocationSize=1` vs default 50 and why IDs sometimes jump?