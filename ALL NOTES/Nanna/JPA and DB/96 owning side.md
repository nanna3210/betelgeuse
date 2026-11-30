---
notion_page_id: 3f5db6aa-17a8-81f8-8a69-e4ee2e61e842
---
Perfect example to explain the **owning side**. Let’s walk through your `User` ↔ `Profile` relationship:

---

### Code recap

```java
@Entity
public class User {
    @Id
    @GeneratedValue
    private Long id;

    private String name;

    @OneToOne
    @JoinColumn(name = "profile_id")   // Owning side
    private Profile profile;
}

@Entity
public class Profile {
    @Id
    @GeneratedValue
    private Long id;

    private String bio;
}
```

---

### Who is the owning side?

- **`User` is the owning side** because it has the `@JoinColumn(name = "profile_id")`.
- This means the `user` table will contain a column `profile_id` that points to the primary key of the `profile` table.
- `Profile` is the **inverse side** here (it doesn’t declare `mappedBy`, so it’s just a plain entity with no reference back).

---

### Database schema

- **User table**
    
    |id|name|profile_id|
    |---|---|---|
    |1|Nav|10|
    
- **Profile table**
    
    |id|bio|
    |---|---|
    |10|"Developer"|
    

The foreign key (`profile_id`) lives in the `user` table. That’s why `User` is the owning side.

---

### Why this matters

- When you persist a `User` with a `Profile`, Hibernate will update the `profile_id` column in the `user` table.
- If you only set the `Profile` object without setting it in `User`, the relationship won’t be saved because the owning side is responsible for writing the foreign key.

---

### Rule of thumb

- **Owning side = the one with `@JoinColumn`**.
- **Inverse side = the one with `mappedBy`** (if bidirectional).
- Always set the relationship on the owning side in your code to ensure persistence.

---

So in your example:  
**`User` owns the relationship because it holds the foreign key column (`profile_id`). `Profile` is just referenced.**

Would you like me to extend this into a **bidirectional version** (where `Profile` also has a `User` field with `mappedBy`), so you can see how owning vs inverse sides work together?

Let’s map out **all the possible persistence flows and table structures** for your `User` ↔ `Profile` one‑to‑one example.

---

### 1. Current setup (Owning side = `User`)

```java
@Entity
public class User {
    @OneToOne
    @JoinColumn(name = "profile_id") // owning side
    private Profile profile;
}
```

**Table structure:**

- `user` table → has a foreign key column `profile_id` referencing `profile.id`
- `profile` table → just has its own primary key and fields

**Persistence flow:**

- When you call `user.setProfile(profile)` and persist the `User`, Hibernate writes `profile_id` into the `user` table.
- If you only persist `Profile` without linking it in `User`, no relationship is stored (because `Profile` is not the owning side).

---

### 2. Inverse side added (Bidirectional)

```java
@Entity
public class User {
    @OneToOne
    @JoinColumn(name = "profile_id") // owning side
    private Profile profile;
}

@Entity
public class Profile {
    @OneToOne(mappedBy = "profile") // inverse side
    private User user;
}
```

**Table structure:**

- Still the same: `user` table has `profile_id` foreign key.
- `profile` table has no foreign key column.

**Persistence flow:**

- You must set the relationship on the owning side (`user.setProfile(profile)`).
- Setting only `profile.setUser(user)` won’t persist the link, because `Profile` is inverse.

---

### 3. Owning side flipped (Owning side = `Profile`)

```java
@Entity
public class User {
    @OneToOne(mappedBy = "user") // inverse side
    private Profile profile;
}

@Entity
public class Profile {
    @OneToOne
    @JoinColumn(name = "user_id") // owning side
    private User user;
}
```

**Table structure:**

- `profile` table → has foreign key column `user_id` referencing `user.id`
- `user` table → no foreign key column

**Persistence flow:**

- Now you must set `profile.setUser(user)` before persisting.
- Setting only `user.setProfile(profile)` won’t persist the link.

---

### 4. Shared primary key strategy (One-to-One with same PK)

```java
@Entity
public class User {
    @Id
    @GeneratedValue
    private Long id;

    @OneToOne(mappedBy = "user", cascade = CascadeType.ALL)
    private Profile profile;
}

@Entity
public class Profile {
    @Id
    private Long id;

    @OneToOne
    @MapsId // share PK with User
    @JoinColumn(name = "id")
    private User user;
}
```

**Table structure:**

- `user` table → primary key `id`
- `profile` table → primary key `id` that is also a foreign key to `user.id`

**Persistence flow:**

- When you persist `User`, the `Profile` gets the same ID.
- This is common when the profile is conceptually an extension of the user.

---

### Summary of persistence rules

- **Owning side = the one with `@JoinColumn` (or `@MapsId`)**.
- Only the owning side writes the foreign key to the database.
- In bidirectional relationships, always set the owning side in code.
- Table structure depends on which entity owns the relationship:
    - Owning side in `User` → FK in `user` table.
    - Owning side in `Profile` → FK in `profile` table.
    - Shared PK strategy → `profile.id` doubles as FK to `user.id`.

---

Would you like me to draw a **diagram showing all three table structures side by side** (FK in `user`, FK in `profile`, shared PK) so you can visually compare how the owning side changes the schema?

Let’s lay out the **possible table structures** for your `User` ↔ `Profile` one‑to‑one relationship depending on who owns the relationship.

---

### 1. Owning side = `User` (your current code)

```java
@Entity
public class User {
    @OneToOne
    @JoinColumn(name = "profile_id") // owning side
    private Profile profile;
}
```

**Tables:**

**user**

|id|name|profile_id|
|---|---|---|
|1|Nav|10|

**profile**

|id|bio|
|---|---|
|10|Developer|

- Foreign key lives in `user.profile_id` → points to `profile.id`.

---

### 2. Owning side = `Profile`

```java
@Entity
public class User {
    @OneToOne(mappedBy = "user") // inverse side
    private Profile profile;
}

@Entity
public class Profile {
    @OneToOne
    @JoinColumn(name = "user_id") // owning side
    private User user;
}
```

**Tables:**

**user**

|id|name|
|---|---|
|1|Nav|

**profile**

|id|bio|user_id|
|---|---|---|
|10|Developer|1|

- Foreign key lives in `profile.user_id` → points to `user.id`.

---

### 3. Shared Primary Key Strategy

```java
@Entity
public class User {
    @Id
    @GeneratedValue
    private Long id;

    @OneToOne(mappedBy = "user", cascade = CascadeType.ALL)
    private Profile profile;
}

@Entity
public class Profile {
    @Id
    private Long id;

    @OneToOne
    @MapsId // share PK with User
    @JoinColumn(name = "id")
    private User user;
}
```

**Tables:**

**user**

|id|name|
|---|---|
|1|Nav|

**profile**

|id|bio|
|---|---|
|1|Developer|

- `profile.id` is both the PK and FK → same as `user.id`.

---

### Persistence behavior

- **Case 1 (FK in `user`)**: You must set `user.setProfile(profile)` before persisting.
- **Case 2 (FK in `profile`)**: You must set `profile.setUser(user)` before persisting.
- **Case 3 (Shared PK)**: Persisting `User` cascades to `Profile`, and both share the same ID.

---

So the **owning side decides where the foreign key column lives**:

- Owning side in `User` → FK in `user` table.
- Owning side in `Profile` → FK in `profile` table.
- Shared PK → FK = PK in `profile`.

Would you like me to **draw a diagram showing these three table structures side by side** so you can visually compare how the owning side changes the schema?

Not quite — you can’t just drop `@MapsId @JoinColumn(name = "id")` on _any_ entity and expect it to have no effect. It’s a very specific mapping strategy in JPA/Hibernate, and it changes how the **primary key and foreign key relationship** is handled.

---

### What `@MapsId` does

- It tells JPA: _“This entity’s primary key is also a foreign key to another entity.”_
- In other words, the child entity shares the same ID value as the parent.
- Commonly used in **one-to-one relationships** where the dependent entity is conceptually an extension of the parent.

---

### Example

```java
@Entity
public class User {
    @Id
    @GeneratedValue
    private Long id;

    @OneToOne(mappedBy = "user", cascade = CascadeType.ALL)
    private Profile profile;
}

@Entity
public class Profile {
    @Id
    private Long id;

    @OneToOne
    @MapsId
    @JoinColumn(name = "id") // PK also acts as FK
    private User user;
}
```

**Effect:**

- `profile.id` is both the **primary key** and a **foreign key** to `user.id`.
- When you persist a `User`, the `Profile` gets the same ID.
- Table structure:
    - `user(id, name)`
    - `profile(id, bio)` where `id` = `user.id`.

---

### Why you can’t just put it anywhere

- If you put `@MapsId` on `User` instead of `Profile`, you’d be saying _“User’s primary key is also a foreign key to Profile”_. That flips the ownership and changes the schema.
- It’s not “no effect” — it completely changes which table holds the foreign key and how IDs are generated.
- If the relationship doesn’t logically fit (e.g., User shouldn’t depend on Profile for its identity), you’ll get schema mismatches or runtime errors.

---

### Rule of thumb

- Use `@MapsId` only when one entity’s identity is **dependent** on another.
- Typical case: `Profile` depends on `User` (Profile cannot exist without User).
- Don’t sprinkle `@MapsId` randomly — it’s a deliberate design choice.

---

So:  
**No, you can’t just write `@MapsId @JoinColumn(name = "id")` in any entity and expect no effect. It fundamentally changes the relationship by making the entity’s primary key also a foreign key.**

Would you like me to show a **side-by-side comparison** of the schema with and without `@MapsId`, so you can see exactly how the table structures differ?