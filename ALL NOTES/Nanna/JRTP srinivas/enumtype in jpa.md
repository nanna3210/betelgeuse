Yes, that's correct! In JPA, there are **two types** of enum mapping strategies, controlled by the `@Enumerated` annotation:

1. **`EnumType.STRING`**:
   - Stores the **name** of the enum constant (e.g., `ACTIVE`, `INACTIVE`, `SUSPENDED`).
   - It is the safer option because it is independent of the order of enum constants, making it more **readable** and **robust** in case of future changes to the enum.

   ```java
   @Enumerated(EnumType.STRING)
   private Status status;
   ```

   Example storage in the database:

   | id  | name     | status    |
   |-----|----------|-----------|
   | 1   | John Doe | ACTIVE    |
   | 2   | Jane Doe | SUSPENDED |

2. **`EnumType.ORDINAL`**:
   - Stores the **ordinal position** of the enum constant (e.g., `ACTIVE` = `0`, `INACTIVE` = `1`, `SUSPENDED` = `2`).
   - It uses less storage (because it stores integers) but can be **risky** if you later reorder or add new constants to the enum, as it may cause data inconsistency.

   ```java
   @Enumerated(EnumType.ORDINAL)
   private Status status;
   ```

   Example storage in the database:

   | id  | name     | status |
   |-----|----------|--------|
   | 1   | John Doe | 0      |
   | 2   | Jane Doe | 2      |

### Which One to Use?

- **`EnumType.STRING`**: Recommended for most cases because it's more **human-readable** and **future-proof** (you can safely change the order of enums without breaking the data).
  
- **`EnumType.ORDINAL`**: Use it if you need to **optimize for storage** or performance and you are confident that the enum order won't change.

### Example:

Here's a quick example with both strategies:

```java
public enum Status {
    ACTIVE,
    INACTIVE,
    SUSPENDED
}

@Entity
public class User {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private String name;

    @Enumerated(EnumType.STRING)  // Stores 'ACTIVE', 'INACTIVE', 'SUSPENDED'
    private Status status;

    // Getters and setters
}
```

So, yes, the two options are `EnumType.STRING` and `EnumType.ORDINAL` in JPA.