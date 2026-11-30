---
notion_page_id: 3f5db6aa-17a8-8128-9fa1-c3b7b88195ab
---
Ah, this is a **classic Spring Data JPA design question**, Nanna 😄. Let’s go deep and clear all confusion about `@Transactional`.

---

## 🧩 1. What does `@Transactional` do?

- Starts a **database transaction** before method execution.
    
- Commits the transaction if the method succeeds.
    
- Rolls back the transaction if an **unchecked exception** occurs (`RuntimeException`).
    
- Works with **service layer or repository layer** methods.
    

---

## 🧠 2. Where should you put `@Transactional`?

### ✅ Recommended: **Service Layer**

**Why service layer?**

1. **Business logic boundaries**
    
    - Service layer defines **business transactions** (like “create order + decrease stock + send notification”).
        
    - Transactions should wrap **entire business operation**, not just a single DB call.
        
2. **Multiple repositories**
    
    ```java
    @Transactional
    public void placeOrder(Order order) {
        orderRepository.save(order);
        inventoryRepository.decreaseStock(order.getProductId(), order.getQuantity());
    }
    ```
    
    - Both `save` and `decreaseStock` are part of **one transaction**.
        
    - If something fails, everything rolls back.
        
3. **Consistency**
    
    - Keeps transaction scope clear.
        
    - Easier to manage rollback rules.
        

---

### ⚠️ When NOT to put `@Transactional` on repository methods

- Spring Data JPA **repositories already have transactional support** for CRUD methods:
    
    - `save`, `delete`, `findById`, etc.
        
    - **Read-only methods**: `findAll`, `findById` are `@Transactional(readOnly = true)` by default.
        
- Adding `@Transactional` to every repository method is **redundant** and can cause confusion.
    

---

### ✅ Exceptions: `@Modifying` Queries

If your repository has a **custom update/delete query**, you **must annotate with `@Transactional`** (or call it inside a service method that has a transaction):

```java
public interface ProductRepository extends JpaRepository<Product, Long> {

    @Modifying
    @Transactional
    @Query("UPDATE Product p SET p.price = :price WHERE p.id = :id")
    int updatePrice(@Param("id") Long id, @Param("price") Double price);
}
```

💡 But the best practice is **call this from a service method** that already has `@Transactional`:

```java
@Service
public class ProductService {

    @Autowired
    private ProductRepository productRepository;

    @Transactional
    public void updateProductPrice(Long id, Double price) {
        productRepository.updatePrice(id, price);
    }
}
```

---

## 🧩 3. Rules of Thumb

|Scenario|Where to put `@Transactional`|
|---|---|
|Business operation involving multiple repositories|**Service layer**|
|Single CRUD repository method (save, delete)|**No need** (already transactional)|
|Custom update/delete JPQL query|**Repository method** if no service layer transaction OR **service method preferred**|
|Read-only queries|Optional (`@Transactional(readOnly = true)` on service layer)|

---

### ⚡ Summary

1. **Service layer = best place** for transactions.
    
2. Repository layer is only used for:
    
    - Custom update/delete JPQL queries **if you don’t call them inside a service**.
        
3. **CRUD methods** in repositories are already transactional by Spring Data JPA.
    
4. Always prefer **single transactional boundary per business operation** → makes rollback predictable.
    

---

💡 Pro Tip:

- Use `@Transactional(readOnly = true)` for queries that **only read** data — improves performance (no flush, hints to Hibernate).
    

---

If you want, I can make a **diagram showing Service Layer + Repository Layer with @Transactional** to visually see where transactions start, commit, and rollback — it makes it super clear.

Do you want me to do that?