---
notion_page_id: 3f5db6aa-17a8-815b-b723-d4ea926727db
---
Alright, let’s make the **manual update vs dirty checking update** distinction crystal clear with side‑by‑side examples.

---

## 🧩 Manual Update (Without ORM Dirty Checking)

You explicitly write SQL or call update methods yourself:

```java
// JDBC style or manual Hibernate update
Connection conn = dataSource.getConnection();
PreparedStatement ps = conn.prepareStatement(
    "UPDATE users SET name = ? WHERE id = ?");
ps.setString(1, "Alice Updated");
ps.setLong(2, 1L);
ps.executeUpdate();
conn.close();
```

- You must write the SQL yourself.
- You must bind parameters.
- You must manage transactions and connections.
- Very verbose and error‑prone.

---

## 🧩 Dirty Checking Update (Hibernate/JPA)

Hibernate/JPA tracks changes automatically:

```java
EntityManager em = emf.createEntityManager();
em.getTransaction().begin();

User user = em.find(User.class, 1L);   // Managed entity in persistence context
user.setName("Alice Updated");         // Change tracked automatically

em.getTransaction().commit();          // Hibernate issues UPDATE for you
em.close();
```

- No SQL written manually.
- Hibernate compares the entity’s current state with its snapshot.
- At commit, it generates:
    
    ```sql
    UPDATE users SET name = 'Alice Updated' WHERE id = 1;
    ```
    

---

## 📊 Comparison Table

|Aspect|Manual Update|Dirty Checking|
|---|---|---|
|SQL Writing|Developer writes SQL|Hibernate auto‑generates|
|Change Detection|None (you decide what to update)|Automatic via snapshots|
|Boilerplate|High|Low|
|Risk of Errors|Higher (typos, missed fields)|Lower (ORM handles it)|
|Flexibility|Full control|Convention‑based, but can override|

---

## ✅ Why Dirty Checking Is Powerful

- Saves time and reduces boilerplate.
- Ensures consistency: all changes in persistence context are flushed together.
- Lets you think in **objects**, not SQL.

---

👉 So: **manual update = you tell the DB what changed; dirty checking = Hibernate figures it out for you.**

Would you like me to also show you a **sequence diagram of dirty checking in action** (entity modified → persistence context snapshot → flush → SQL update)? That would illustrate the runtime flow step by step.