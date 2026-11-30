---
notion_page_id: 3f5db6aa-17a8-8118-9288-e11e8f74bd77
---

Ah, perfect, Nanna! Let’s dive deeper into **`@Modifying`** and its **flushing behavior** — these two often confuse people. I’ll break it down clearly.

---

## 🧩 1. `@Modifying` Recap

- **Purpose:** Marks a repository query as **data-changing** (UPDATE, DELETE, or INSERT in some databases).
    
- Without `@Modifying`, Spring treats queries as **read-only** and will throw a `TransactionRequiredException` when you try to update/delete.
    
- Often used **with `@Transactional`**, because data modification requires a transaction.
    

---

### Example:

```java
@Modifying
@Transactional
@Query("UPDATE Product p SET p.price = :price WHERE p.id = :id")
int updatePrice(@Param("id") Long id, @Param("price") Double price);
```

- Returns **int** = number of rows affected.
    
- Executes **directly in the database**.
    

---

## 🧩 2. Flushing in JPA / Hibernate

### What is Flushing?

> **Flushing** = the process where Hibernate **synchronizes the persistence context (first-level cache) with the database**.

- Normally, Hibernate does **auto-flush**:
    
    - Before a **query execution** that depends on pending changes.
        
    - At **transaction commit**.
        
- Without flushing, updates in memory (persistence context) might **not yet be visible in the DB**.
    

---

### How `@Modifying` interacts with flushing

By default:

```java
@Modifying(clearAutomatically = false)
```

- Hibernate **does not automatically clear the persistence context** after executing the update.
    
- If you later access the same entity in the same transaction, you might see **stale data** in memory because the first-level cache was **not updated**.
    

---

### Options for `@Modifying`

```java
@Modifying(clearAutomatically = true)
@Transactional
@Query("UPDATE Product p SET p.price = :price WHERE p.id = :id")
int updatePrice(@Param("id") Long id, @Param("price") Double price);
```

- `clearAutomatically = true` → after executing the update, Hibernate **clears the persistence context**.
    
- This ensures that subsequent fetches will get **fresh data from the database**.
    

---

### ⚡ Example Scenario

```java
@Transactional
public void updateAndFetchProduct(Long id, Double price) {
    productRepository.updatePrice(id, price);  // JPQL update
    Product p = productRepository.findById(id).get();  // Might get stale data if clearAutomatically=false
}
```

- Without `clearAutomatically = true`, `p.getPrice()` may **not reflect the updated price** because the persistence context still has the old entity.
    
- With `clearAutomatically = true`, Hibernate clears the cache, so `findById()` will fetch the **fresh data from the DB**.
    

---

### 🔑 Notes

1. `@Modifying` **does not automatically flush** pending changes **before** the query.
    
    - If you need it, you can **manually flush** using `entityManager.flush()`.
        
2. Use `clearAutomatically` **carefully**:
    
    - Clears all managed entities from the first-level cache.
        
    - After clearing, all unsaved changes in entities in memory are lost.
        
3. Always pair `@Modifying` with `@Transactional`.
    

---

### ✅ Summary Table

|Feature|Default Behavior|With `clearAutomatically=true`|
|---|---|---|
|Flush pending changes|Auto-flush at commit|Auto-flush still occurs, plus clears persistence context|
|Cache after update|Old entities stay in memory|Persistence context cleared → fresh fetch from DB|
|Recommended usage|For simple updates|For bulk updates where you fetch entities afterward|

---

💡 Pro Tip:

- For **bulk updates**, always consider `clearAutomatically = true` to avoid stale entities.
    
- If you just update a single entity and don’t read it afterward in the same transaction, you can skip it.
    

---

If you want, I can make a **diagram showing how `@Modifying` + flush + persistence context works** — visually showing what happens in memory vs DB.

Do you want me to do that?