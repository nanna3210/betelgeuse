---
notion_page_id: 3f5db6aa-17a8-81ac-9938-c799c2c2ff44
---
## **ListCrudRepository in Spring Boot**

### **What is it?**

`ListCrudRepository` is a Spring Data interface introduced in **Spring Boot 3.0+**. It's a simplified version of `CrudRepository` that returns `List` instead of `Iterable`.

---

### **Quick Comparison**

|Feature|CrudRepository|ListCrudRepository|
|---|---|---|
|**Return Type**|`Iterable<T>`|`List<T>`|
|**Available Since**|Spring Boot 2.0|Spring Boot 3.0+|
|**Best For**|Flexible iteration|Direct list operations|

---

### **Basic Example**

```java
// Entity
@Entity
public class User {
    @Id
    private Long id;
    private String name;
    private String email;
}

// Repository (ListCrudRepository)
public interface UserRepository extends ListCrudRepository<User, Long> {
    List<User> findByName(String name);
}
```

---

### **Common Methods**

```java
// CRUD Operations
userRepository.save(user);                    // Create/Update
userRepository.saveAll(List<User>);           // Bulk insert
userRepository.findById(1L);                  // Read (Optional)
userRepository.findAll();                     // Get all as List ⭐
userRepository.delete(user);                  // Delete
userRepository.deleteById(1L);                // Delete by ID
userRepository.deleteAll();                   // Delete all
userRepository.count();                       // Count records
userRepository.existsById(1L);                // Check exists
```

---

### **Practical Example**

```java
@Service
public class UserService {
    @Autowired
    private UserRepository userRepository;

    // Get all users as List (easier than Iterable)
    public List<User> getAllUsers() {
        return userRepository.findAll();  // Returns List directly
    }

    // Custom query returning List
    public List<User> getUsersByCity(String city) {
        return userRepository.findByCity(city);
    }

    // Bulk operations
    public void saveMultipleUsers(List<User> users) {
        userRepository.saveAll(users);
    }
}
```

---

### **ListCrudRepository vs CrudRepository**

```java
// CrudRepository - Returns Iterable
public interface UserRepository extends CrudRepository<User, Long> {
    Iterable<User> findAll();  // Need to convert to List
}

// ListCrudRepository - Returns List directly
public interface UserRepository extends ListCrudRepository<User, Long> {
    List<User> findAll();  // Already a List ✅
}
```

---

### **When to Use?**

✅ **Use ListCrudRepository if:**

- Working with Spring Boot 3.0+
- Need `List` operations (`.size()`, `.get(index)`, etc.)
- Prefer cleaner API

❌ **Use CrudRepository if:**

- Working with Spring Boot 2.x
- Need lazy evaluation with `Iterable`

---

### **Hierarchy**

```
Repository (marker interface)
    ↓
CrudRepository (basic CRUD)
    ↓
ListCrudRepository (CRUD + List) ⭐ Spring Boot 3.0+
```

---

**TL;DR:** `ListCrudRepository` = `CrudRepository` but returns `List` instead of `Iterable`. Use it in Spring Boot 3.0+.