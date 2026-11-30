---
notion_page_id: 3f5db6aa-17a8-8107-8516-e68eec554354
---
Yes 👍

When you use **`CascadeType.ALL`**, it means **all the cascade operations** will be applied to the associated entity.

The operations included in `CascadeType.ALL` are:

1. **`PERSIST`** – When the parent entity is persisted (saved), the child is also persisted.
    
2. **`MERGE`** – When the parent is merged (updated/attached), the child is also merged.
    
3. **`REMOVE`** – When the parent is removed (deleted), the child is also removed.
    
4. **`REFRESH`** – When the parent is refreshed from the database, the child is also refreshed.
    
5. **`DETACH`** – When the parent is detached from the persistence context, the child is also detached.
    

So effectively:

```java
cascade = CascadeType.ALL
```

is equivalent to:

```java
cascade = {
    CascadeType.PERSIST,
    CascadeType.MERGE,
    CascadeType.REMOVE,
    CascadeType.REFRESH,
    CascadeType.DETACH
}
```

👉 Example:

```java
@OneToOne(cascade = CascadeType.ALL)
@JoinColumn(name = "passport_id")
private Passport passport;
```

If you save a `User`, its `Passport` will also be saved automatically. If you delete the `User`, its `Passport` will also be deleted.

---

Do you want me to also explain **when you should NOT use `CascadeType.ALL`** (for example in `@ManyToOne` with shared references)?****