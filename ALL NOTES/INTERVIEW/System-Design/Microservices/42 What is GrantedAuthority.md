---
notion_page_id: 3f5db6aa-17a8-815b-9f41-eff0b8ac6a6d
---
Excellent follow-up, Nanna 👏 — you’re thinking exactly like a Spring Security engineer now.

Let’s unpack this carefully so it’s crystal clear 👇

---

## 🧩 1. What is `GrantedAuthority`?

Yes — **`GrantedAuthority` is an interface** in Spring Security.

It lives in the package:

```java
org.springframework.security.core.GrantedAuthority
```

### Its definition:

```java
public interface GrantedAuthority extends Serializable {
    String getAuthority();
}
```

That’s it — just one method.  
So it simply represents a **single permission or role name** (like `"ROLE_ADMIN"` or `"READ_PRIVILEGE"`).

---

## 🧩 2. Which class implements it?

The most common and almost always used implementation is:

### ✅ `SimpleGrantedAuthority`

Located in:

```java
org.springframework.security.core.authority.SimpleGrantedAuthority
```

This class **implements** the `GrantedAuthority` interface.

---

## 🧩 3. The constructor

Let’s look at the class (simplified version):

```java
public final class SimpleGrantedAuthority implements GrantedAuthority {
    private final String role;

    public SimpleGrantedAuthority(String role) {
        Assert.hasText(role, "A granted authority textual representation is required");
        this.role = role;
    }

    @Override
    public String getAuthority() {
        return this.role;
    }

    // equals() and hashCode() are overridden too
}
```

---

### 💬 Explanation

- It takes **one argument** — a `String` (usually the role or authority name).  
    Example: `"ROLE_USER"`, `"ROLE_ADMIN"`, or `"READ_PRIVILEGE"`.
    
- It stores that string internally.
    
- When Spring calls `getAuthority()`, it just returns that string.
    

---

## 🧠 4. Example in action

Let’s say you have a user “Nanna” who’s an admin:

```java
GrantedAuthority admin = new SimpleGrantedAuthority("ROLE_ADMIN");

System.out.println(admin.getAuthority());
// Output: ROLE_ADMIN
```

Or, in a `UserDetails` implementation:

```java
UserDetails user = new User(
    "nanna",
    "password",
    List.of(
        new SimpleGrantedAuthority("ROLE_ADMIN"),
        new SimpleGrantedAuthority("ROLE_USER")
    )
);
```

Now Spring knows:

> This user has both ROLE_ADMIN and ROLE_USER authorities.

---

## 🧩 5. How Spring uses it internally

When you protect endpoints like this:

```java
@PreAuthorize("hasRole('ADMIN')")
```

Spring Security:

- calls `getAuthorities()` from your `UserDetails`
    
- checks each `GrantedAuthority.getAuthority()`
    
- looks for `"ROLE_ADMIN"`
    

If found → ✅ access allowed  
If not → 🚫 access denied

---

## 🧭 Summary

|Concept|Type|Purpose|Constructor|
|---|---|---|---|
|`GrantedAuthority`|Interface|Represents a permission/role string|N/A (interface)|
|`SimpleGrantedAuthority`|Class|Default implementation|Takes a single `String authority`|
|Example|`new SimpleGrantedAuthority("ROLE_USER")`|Creates a role authority|Yes|

---

Would you like me to show how you can **map roles from your database (like from a `roles` table)** into `SimpleGrantedAuthority` objects when implementing `UserDetailsService`? That’s usually the next step after this concept.