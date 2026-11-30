---
notion_page_id: 3f5db6aa-17a8-8165-baa8-d9b6a838a40e
---
n Java Persistence API (JPA), `@MappedSuperclass` is an annotation used to designate a class as a base class for other entities. This annotation is part of the JPA specification and is used to indicate that the class should not be mapped to a database table itself but should be extended by other entity classes. The properties and mappings defined in a class annotated with `@MappedSuperclass` are inherited by its subclasses, allowing for code reuse and a more organized structure for entities that share common properties.

Here are some key points about `@MappedSuperclass`:

1. **Inheritance**: When you annotate a class with `@MappedSuperclass`, it can be extended by other entity classes. The subclasses inherit the mappings and properties defined in the superclass.

2. **No Table Generation**: Unlike `@Entity`, which maps to a database table, `@MappedSuperclass` does not generate a table for the annotated class. It's purely for inheritance purposes.

3. **Shared Properties**: It's useful for defining common properties and mappings that are shared across multiple entities. For example, you might have a `BaseEntity` class annotated with `@MappedSuperclass` that includes fields like `id`, `createdAt`, and `updatedAt`, which are common to all your entities.

4. **Usage**: You can use `@MappedSuperclass` to define a class that contains fields and mappings that are common to multiple entities. Then, you can extend this class in your entity classes to inherit these common properties.

Here's a simple example to illustrate its usage:
```java
import javax.persistence.MappedSuperclass;
import javax.persistence.Id;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;

@MappedSuperclass
public abstract class BaseEntity {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    // Other common fields and methods

    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }
}

@Entity
public class Student extends BaseEntity {
    private String name;
    private int age;

    // Getters and setters
}

```