---
notion_page_id: 3f5db6aa-17a8-81a7-8eed-e64099682c4f
---
Yes — that’s exactly the next step in idiomatic JPA/Hibernate usage.

When you write HQL like:

```java
Query query = session.createQuery("FROM User");
List<User> users = query.list();
```

you’re using the **untyped `Query` API**. This works, but it’s not type‑safe — the result is a raw `List` and you could accidentally cast it incorrectly.

---

## 🔎 Why `TypedQuery` Exists

- **TypedQuery** is the JPA standard way to make queries type‑safe.
- It ensures that the query result matches the entity type you expect.
- If you query `User.class`, the compiler knows the result is `List<User>`.
- This avoids runtime `ClassCastException`.

---

## 🧩 Example with `TypedQuery`

```java
TypedQuery<User> query = em.createQuery("SELECT u FROM User u", User.class);
List<User> users = query.getResultList();
```

- `"SELECT u FROM User u"` is JPQL (JPA’s query language, almost identical to HQL).
- `User.class` tells JPA/Hibernate the expected result type.
- The result is guaranteed to be `List<User>`.

---

## ⚡ Comparison

|Aspect|`Query` (Hibernate)|`TypedQuery` (JPA)|
|---|---|---|
|Type Safety|No (raw List)|Yes (`List<User>`)|
|API Origin|Hibernate specific|JPA standard|
|Usage in Spring JPA|Rare|Common|
|Risk of Errors|Higher|Lower|

---

## ✅ Key Takeaway

- In Hibernate you can use `Query` directly, but in JPA (and Spring Data JPA) you should prefer `TypedQuery`.
- It makes your code safer, cleaner, and more portable across JPA providers.
- So yes: after writing HQL/JPQL, the next natural step is to wrap it in a `TypedQuery` to avoid unsupported or unsafe types.

---

👉 Would you like me to show you a **side‑by‑side example of HQL with `Query` vs JPQL with `TypedQuery`** so you can see how the same query looks in Hibernate vs JPA style?