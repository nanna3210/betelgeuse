---
notion_page_id: 3f5db6aa-17a8-8131-bd9b-c950b0256449
---
`@NoRepositoryBean` is a **Spring Data annotation** used to mark a repository interface as **not directly instantiable**.

### Why it exists

Spring Data automatically creates implementations for repository interfaces (like `JpaRepository`, `CrudRepository`, etc.). If you define a **base repository interface** that you only want to extend (not use directly), Spring would otherwise try to create a bean for it — which fails or is undesirable.

By annotating it with `@NoRepositoryBean`, you tell Spring:

> “This is just a base interface. Don’t create a repository bean for it.”

---

### Example

```java
import org.springframework.data.repository.NoRepositoryBean;
import org.springframework.data.jpa.repository.JpaRepository;

@NoRepositoryBean
public interface BaseRepository<T, ID> extends JpaRepository<T, ID> {
    // common methods for all repositories
    default void printEntityInfo(T entity) {
        System.out.println(entity.toString());
    }
}
```

Then you extend it:

```java
public interface UserRepository extends BaseRepository<User, Long> {
    // User-specific queries
}
```

Spring will create a bean for `UserRepository`, but **not** for `BaseRepository`.

---

### When to use

- When you want a **shared base repository** with custom methods for multiple entities.
- When you’re building a **framework-style project** where repositories inherit common behavior.
- When you want to avoid Spring trying to instantiate abstract or generic repository interfaces.

---

### Without `@NoRepositoryBean`

If you omit it, Spring will attempt to create a bean for the base interface, which can cause:

- Startup errors (because it doesn’t know what entity type to bind).
- Unnecessary beans that clutter the context.

---

So in enterprise apps, `@NoRepositoryBean` is mostly used in **base repository patterns** — not in everyday repositories.

Would you like me to show you a **full working example project** where we define a `BaseRepository` with `@NoRepositoryBean` and then extend it for multiple entities (e.g., `UserRepository`, `OrderRepository`)? That would make the use case crystal clear.