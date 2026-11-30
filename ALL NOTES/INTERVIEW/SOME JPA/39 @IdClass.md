---
notion_page_id: 3f5db6aa-17a8-81bd-a482-cf22bcbdbbdb
---
Yes 👍 you’ve got the idea!

When you annotate an entity with **`@IdClass(UserAddressId.class)`**, it means:

- The **`UserAddressId`** class is a **composite primary key class**.
    
- All the fields inside **`UserAddressId`** must match (by name and type) to fields in the entity that are annotated with **`@Id`**.
    
- Together, those fields form the **composite primary key** of the entity.
    

### Example

```java
@Entity
@IdClass(UserAddressId.class)
public class UserAddress {
    
    @Id
    private Long userId;

    @Id
    private Long addressId;

    private String street;
}
```

Composite key class:

```java
public class UserAddressId implements Serializable {
    private Long userId;
    private Long addressId;

    // must implement equals() and hashCode()
}
```

👉 Here both `userId` and `addressId` together form the **primary key** for `UserAddress`.  
👉 If you try to insert another row with the same `userId` **and** `addressId`, it will violate the primary key constraint.

---

Do you want me to also compare **`@IdClass` vs `@EmbeddedId`** (another way of defining composite keys)?