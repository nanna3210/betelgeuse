---
notion_page_id: 3f5db6aa-17a8-819d-bf98-fec0c780182f
---
```java
package com.hunger.saviour.portal.entities;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;
import org.springframework.security.core.GrantedAuthority;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.userdetails.UserDetails;

import java.time.LocalDateTime;
import java.util.*;

@Entity
@Table(name="users")// users_seq
@Data
@AllArgsConstructor
@NoArgsConstructor
@Builder
public class UserEntity implements UserDetails {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;
    @Column(name="username", unique = true)
    private String username;
    @Column(name="password")
    private String password;
    @ManyToMany(fetch = FetchType.EAGER, cascade = CascadeType.ALL)
    @JoinTable(name="user_roles",
    joinColumns = @JoinColumn(name="user_id"),
    inverseJoinColumns = @JoinColumn(name="role_id"))
    private List<RoleEntity> roles=new ArrayList<>();
    @Column(name = "created_at")
    private LocalDateTime create_at;

    @Override
    public Collection<? extends GrantedAuthority> getAuthorities() {
        List<SimpleGrantedAuthority> authorities = new ArrayList<>();
        for(RoleEntity role: roles){
            authorities.add(new SimpleGrantedAuthority((role.getRoleName())));
        }
        return authorities;
    }

    @Override
    public boolean isAccountNonExpired() {
        return true;
    }

    @Override
    public boolean isAccountNonLocked() {
        return true;
    }

    @Override
    public boolean isCredentialsNonExpired() {
        return true;
    }

    @Override
    public boolean isEnabled() {
        return true;
    }
}


```
ROleentity
```java
package com.hunger.saviour.portal.entities;

import jakarta.persistence.*;
import lombok.*;

import java.util.List;

@Entity
@Table(name="roles")
@Data
@Getter
@Setter
@EqualsAndHashCode
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class RoleEntity {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;
    @Column(name = "role_name", unique = true)
    private String roleName;
    public RoleEntity(String roleName){
        this.roleName = roleName;
    }
}
```


This code defines two JPA entities, `RoleEntity` and `UserEntity`, for a user management system. The `UserEntity` implements Spring Security's `UserDetails` interface, allowing it to integrate seamlessly with Spring Security for authentication and authorization.

---

### **1. `RoleEntity` Class**

The `RoleEntity` class represents roles assigned to users (e.g., "ADMIN", "USER").

#### **Fields**

1. **`id`**:
    
    - Primary key of the `roles` table.
    - Uses auto-increment (`GenerationType.IDENTITY`).
2. **`roleName`**:
    
    - Name of the role (e.g., "ADMIN").
    - Enforced to be unique in the database via `@Column(unique = true)`.

#### **Constructors**

- **No-Arg Constructor**: For JPA.
- **All-Args Constructor**: To initialize all fields at once.
- **Role Name Constructor**: Simplified constructor for creating roles directly with just the name.

#### **Annotations**

- `@Entity`: Marks this class as a JPA entity for database mapping.
- `@Table(name="roles")`: Specifies the table name as `roles`.
- Lombok annotations (`@Data`, `@Getter`, `@Setter`, etc.): Automatically generate boilerplate code like getters, setters, `equals`, `hashCode`, and `toString`.

---

### **2. `UserEntity` Class**

The `UserEntity` class represents the users in the system.

#### **Fields**

1. **`id`**:
    
    - Primary key of the `users` table.
    - Uses auto-increment (`GenerationType.IDENTITY`).
2. **`username`**:
    
    - Unique username for the user.
3. **`password`**:
    
    - Password of the user (encrypted).
4. **`roles`**:
    
    - A `List<RoleEntity>` field representing the roles assigned to the user.
    - Mapped as a many-to-many relationship with a join table named `user_roles`.
        - `user_roles` table has two columns: `user_id` and `role_id`.
5. **`create_at`**:
    
    - Timestamp of when the user was created.

#### **Annotations**

- `@Entity` and `@Table(name="users")`: Map this class to the `users` table.
- `@ManyToMany(fetch = FetchType.EAGER, cascade = CascadeType.ALL)`:
    - Defines the many-to-many relationship with `RoleEntity`.
    - Fetches roles eagerly (always loaded with the user).
    - Cascade ensures changes to `UserEntity` propagate to `RoleEntity` when necessary.

#### **Integration with Spring Security**

The `UserEntity` implements `UserDetails`, making it usable as a principal (authenticated user) in Spring Security.

##### **Methods from `UserDetails`**

1. **`getAuthorities()`**:
    
    - Converts the user's roles into a collection of `GrantedAuthority` objects, which are used by Spring Security for role-based authorization.
    
    ```java
    @Override
    public Collection<? extends GrantedAuthority> getAuthorities() {
        List<SimpleGrantedAuthority> authorities = new ArrayList<>();
        for(RoleEntity role: roles){
            authorities.add(new SimpleGrantedAuthority(role.getRoleName()));
        }
        return authorities;
    }
    ```
    
    - Each `RoleEntity` is converted into a `SimpleGrantedAuthority` (e.g., "ROLE_ADMIN").
2. **`isAccountNonExpired()`**, **`isAccountNonLocked()`**, **`isCredentialsNonExpired()`**, **`isEnabled()`**:
    
    - These methods are part of `UserDetails` and define whether the user account is active and valid.
    - Currently, all methods return `true`, indicating no restrictions on the user's account.

---

### **3. Relationships**

- **`UserEntity` ↔ `RoleEntity`**:
    - **Type**: Many-to-Many.
    - **Implementation**:
        - `@JoinTable` specifies the intermediary table `user_roles`.
        - `joinColumns`: Maps `UserEntity` to `user_id`.
        - `inverseJoinColumns`: Maps `RoleEntity` to `role_id`.

---

### **4. Example Use Case**

#### **Database Tables**

##### `users` Table:

|id|username|password|created_at|
|---|---|---|---|
|1|john|hashed|2024-11-24T14:00|
|2|jane|hashed|2024-11-24T14:05|

##### `roles` Table:

|id|role_name|
|---|---|
|1|ADMIN|
|2|USER|

##### `user_roles` Table:

|user_id|role_id|
|---|---|
|1|1|
|1|2|
|2|2|

---

### **5. Advantages**

1. **Modular Design**:
    
    - Users and roles are separate, making it easy to add or remove roles without affecting users.
2. **Spring Security Integration**:
    
    - Implements `UserDetails`, directly compatible with Spring Security's authentication mechanism.
3. **Customizable Roles**:
    
    - Define roles dynamically in the database.

---

### **6. Sample Code**

#### Creating a User with Roles:

```java
RoleEntity adminRole = new RoleEntity("ADMIN");
RoleEntity userRole = new RoleEntity("USER");

UserEntity user = UserEntity.builder()
    .username("john")
    .password("hashed_password")
    .roles(Arrays.asList(adminRole, userRole))
    .create_at(LocalDateTime.now())
    .build();

userRepository.save(user);
```

---

This setup is ready for role-based access control in a Spring Security application.