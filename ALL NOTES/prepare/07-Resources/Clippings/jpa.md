---
notion_page_id: 3f5db6aa-17a8-8103-981f-d1275a167ee3
---
JPA (Java Persistence API) entities don't _strictly_ need to be mutable, but they often are, and there are several reasons why mutability is commonly used in JPA entities:

**Reasons for Mutability in JPA Entities:**

1. **JPA's Default Behavior:**
    
    - JPA's default behavior relies on mutability. When JPA loads an entity from the database, it needs to be able to set the entity's fields to the values retrieved from the database.
    - Similarly, when JPA updates an entity, it needs to be able to change the entity's fields to the new values.
2. **Hibernate's Dirty Checking:**
    
    - Hibernate, a popular JPA implementation, uses "dirty checking" to detect changes to entities.1
    - Dirty checking relies on the ability to compare the current state of an entity with its original state.2
    - If the entity is immutable, Hibernate would have to create a new object instance for every change, which could be inefficient.
    - Instead, Hibernate tracks changes to mutable fields, which is more performant.
3. **Ease of Use:**
    
    - Mutability often simplifies the code required to update entities.
    - Developers can directly modify the entity's fields without creating new object instances.
    - This can lead to more concise and readable code.
4. **Data Binding:**
    
    - In web applications, JPA entities are often used with data binding frameworks.
    - Data binding frameworks typically rely on mutability to set the values of entity fields based on user input.

**However, Immutability is Possible (and Sometimes Desirable):**

- While JPA defaults to mutability, you _can_ create immutable JPA entities.3
- This requires more effort and careful design, as you need to provide methods for creating new instances with updated values.
- Immutability can offer benefits like thread safety and reduced risk of unintended side effects.

**How to Implement Immutable JPA Entities:**

1. **Use `final` fields:** Make the entity's fields `final`.
2. **Provide a constructor:** Create a constructor that initializes all the fields.
3. **Provide "with" methods:** Create methods that return new instances with updated values.
4. <mark style="background: #FFB86CA6;">**Use `@Immutable` (Hibernate specific):** Hibernate provides the `@Immutable` annotation, which tells Hibernate that the entity should not be modified</mark>.

**Example (Immutable Entity):**

Java

```
import javax.persistence.Entity;
import javax.persistence.Id;

@Entity
public class ImmutableUser {

    @Id
    private final Long id;
    private final String username;

    public ImmutableUser(Long id, String username) {
        this.id = id;
        this.username = username;
    }

    public Long getId() {
        return id;
    }

    public String getUsername() {
        return username;
    }

    public ImmutableUser withUsername(String username) {
        return new ImmutableUser(this.id, username);
    }
}
```

**In summary:**

- JPA entities are often mutable due to JPA's default behavior and Hibernate's dirty checking.
- Mutability can simplify code and improve performance.
- Immutability is possible but requires more effort.
- If you are using immutable entities, you will need to take extra care to make sure that changes to those entities are tracked correctly.

If you are working in a multithreaded environment, or if you are working on a very complex project, using immutable entities can be very helpful.