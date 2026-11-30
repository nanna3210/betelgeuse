---
notion_page_id: 3f5db6aa-17a8-812a-a50a-d5071a6d5ea0
---
Ah, Nanna — `@Modifying` is **key** when working with Spring Data JPA for **update and delete queries**. Let’s go step by step and make it crystal clear.

---

## 🧩 1. What is `@Modifying`?

- `@Modifying` is an annotation from **Spring Data JPA**.
    
- It tells Spring that the **JPQL or SQL query modifies data** (not just reads it).
    
- It is **required** for queries like `UPDATE` or `DELETE`.
    

Without `@Modifying`, Spring thinks your query is a **select query**, and will throw an exception if you try to update or delete.

---

### ❌ What happens without `@Modifying`

```java
@Query("UPDATE Product p SET p.price = :price WHERE p.id = :id")
void updatePrice(@Param("id") Long id, @Param("price") Double price);
```

Trying to call this will throw:

```
javax.persistence.TransactionRequiredException: Executing an update/delete query
```

Because Spring thinks it’s a **read query**.

---

## ✅ 2. How to use `@Modifying`

### Step 1: Add `@Modifying` to the repository query

```java
public interface ProductRepository extends JpaRepository<Product, Long> {

    @Modifying
    @Query("UPDATE Product p SET p.price = :price WHERE p.id = :id")
    int updatePrice(@Param("id") Long id, @Param("price") Double price);
}
```

- The method can return `int` (number of rows affected) — optional.
    
- Can also return `void`.
    

---

### Step 2: Wrap in a transaction

`UPDATE` and `DELETE` need a **transaction**.

```java
@Transactional
public void increasePrice(Long productId, Double newPrice) {
    productRepository.updatePrice(productId, newPrice);
}
```

⚠️ If your **service method is already annotated with `@Transactional`**, you don’t need `@Transactional` on the repository method.

---

## 🧩 3. Example: Delete Query

```java
@Modifying
@Transactional
@Query("DELETE FROM Product p WHERE p.stock = 0")
void deleteOutOfStockProducts();
```

- Deletes all products with `stock = 0`.
    
- Must use `@Modifying` + `@Transactional`.
    

---

## 🧩 4. Notes / Best Practices

1. **Always use `@Transactional`**
    
    - Without a transaction, `@Modifying` queries fail.
        
2. **Return type**
    
    - Can be `void` or `int` (number of rows affected).
        
3. **Works with native queries** too:
    

```java
@Modifying
@Transactional
@Query(value = "UPDATE product SET price = :price WHERE id = :id", nativeQuery = true)
int updatePriceNative(@Param("id") Long id, @Param("price") Double price);
```

4. **Batch updates**
    
    - `@Modifying` + JPQL can handle bulk updates efficiently (better than looping `save()` calls).
        

---

## 🧠 5. Summary

|Annotation|Purpose|
|---|---|
|`@Query`|Defines JPQL/SQL query|
|`@Modifying`|Marks the query as update/delete (data-changing)|
|`@Transactional`|Ensures the query runs inside a transaction|

**Example Combined:**

```java
@Modifying
@Transactional
@Query("UPDATE Product p SET p.price = :price WHERE p.id = :id")
int updatePrice(@Param("id") Long id, @Param("price") Double price);
```

---

💡 **Pro Tip:**

- **Never forget `@Modifying`** when doing bulk updates/deletes.
    
- For **read-only queries**, do NOT use `@Modifying`.
    

---

If you want, I can make a **visual flow diagram** showing exactly how Spring executes a `@Modifying` query internally — from method call to SQL execution — so you can see why `@Transactional` is mandatory.

Do you want me to do that?