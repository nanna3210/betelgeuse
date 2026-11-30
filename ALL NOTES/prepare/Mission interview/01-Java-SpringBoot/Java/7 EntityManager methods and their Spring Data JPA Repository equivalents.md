---
notion_page_id: 3f5db6aa-17a8-8172-ac4f-eb2485cdda3b
---
Got it — you want a **comparison table** between common **`EntityManager`** methods and their **Spring Data JPA Repository** equivalents.

Here’s the mapping:

|**EntityManager Method**|**Spring Data JPA Repository Equivalent**|**Purpose**|
|---|---|---|
|`persist(entity)`|`save(entity)`|Insert a new entity (makes it _managed_)|
|`merge(entity)`|`save(entity)`|Insert if new, update if existing (returns managed entity)|
|`find(EntityClass.class, id)`|`findById(id)` / `getById(id)`|Fetch an entity by primary key|
|`remove(entity)`|`delete(entity)` / `deleteById(id)`|Delete an entity|
|`createQuery("JPQL", EntityClass.class)`|`@Query("JPQL")` or `findAll()`|Run JPQL queries|
|`createNativeQuery("SQL")`|`@Query(value = "SQL", nativeQuery = true)`|Run native SQL queries|
|`flush()`|`flush()` (from `JpaRepository`)|Synchronize persistence context changes to DB immediately|
|`clear()`|_(No direct Repository equivalent)_|Detach all managed entities from the persistence context|
|`detach(entity)`|_(No direct Repository equivalent)_|Remove a single entity from the persistence context|
|`refresh(entity)`|_(No direct Repository equivalent)_|Reload entity state from DB, overwriting local changes|
|`getReference(EntityClass.class, id)`|_(No direct Repository equivalent)_|Get a lazy proxy without fetching from DB immediately|

---

### **Key Notes**

- In **Spring Data JPA**, `save()` covers both `persist()` and `merge()` behavior — it decides based on whether the entity has an ID already.
    
- Some `EntityManager` methods (`detach`, `clear`, `refresh`) are **lower-level** and don’t exist in repository interfaces; you’d still use `EntityManager` directly for those.
    
- For **custom queries**, you can either:
    
    - Use `@Query` in a repository, or
        
    - Inject `EntityManager` and call `createQuery()` / `createNativeQuery()` manually.
        

---

If you want, I can also make you a **"cheat sheet" diagram** showing `EntityManager` vs `Spring Data JPA` flow, so you can visually see how repository calls wrap around JPA methods. That makes it crystal clear how Spring Data sits on top of JPA.