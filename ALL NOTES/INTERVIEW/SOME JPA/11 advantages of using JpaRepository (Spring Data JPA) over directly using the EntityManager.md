---
notion_page_id: 3f5db6aa-17a8-8189-bf1a-d8fa4fc91078
---
Sure! Actually, **`findAll()`** **is provided by default** in `JpaRepository`. That’s one of the biggest conveniences of using Spring Data JPA.

Let me update the comparison table to explicitly mention `findAll()` and other common methods:

---

|Aspect|Using `EntityManager`|Using `JpaRepository` (Spring Data JPA)|
|---|---|---|
|**Basic CRUD methods**|You write `persist()`, `find()`, `remove()` manually|Built-in methods like `save()`, `findById()`, **`findAll()`**, `delete()`, `count()` provided out-of-the-box|
|**`findAll()` method**|You have to write a JPQL query like `em.createQuery("SELECT e FROM Entity e")` manually|**Comes built-in — just call `findAll()` to get all entities**|
|**Paging and Sorting**|Need to implement manually|Built-in support with `findAll(Pageable pageable)` and `findAll(Sort sort)`|
|**Custom queries**|Write JPQL or native queries manually|Method name conventions or `@Query` annotations make it easy|
|**Transaction management**|Must handle transactions yourself or via Spring|Automatically handled via Spring `@Transactional`|
|**Boilerplate code**|More verbose, repetitive|Minimal boilerplate; repository interfaces only|

---

### Example of `findAll()` usage

**With `EntityManager`:**

```java
List<User> users = entityManager.createQuery("SELECT u FROM User u", User.class).getResultList();
```

**With `JpaRepository`:**

```java
List<User> users = userRepository.findAll();
```

---

### Why is this important?

- `findAll()` is **the simplest way to fetch all records** without writing any query.
    
- Makes code **cleaner** and **less error-prone**.
    
- Saves you from manually writing and maintaining JPQL.
    

---

If you want, I can share a quick cheat-sheet listing the most commonly used methods provided by `JpaRepository` and their `EntityManager` equivalents!