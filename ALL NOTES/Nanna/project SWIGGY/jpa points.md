---
notion_page_id: 3f5db6aa-17a8-81dd-b9a1-c57eb53cc697
---
Understanding how to use annotations like `@MappedBy`, `@JoinColumn`, `@JoinTable`, `@ElementCollection`, `@ManyToMany`, `@ManyToOne`, `@OneToMany`, `@OneToOne`, `@TargetEntity`, and their relationships in JPA is essential for defining and mapping entity relationships. Here's a detailed explanation of each concept, where to use it, and examples with corresponding table creation:

---

### **1. `@MappedBy`**

- **Purpose**: Used in bidirectional relationships to indicate that the current side is the **inverse side** (mapped by the other entity) and does not own the relationship.
- **Where to Use**: On the non-owning side of a relationship (`@OneToMany`, `@ManyToMany`).

#### Example: `@OneToMany` Bidirectional

```java
@Entity
public class User {
    @Id
    @GeneratedValue
    private Integer id;

    @OneToMany(mappedBy = "user") // "user" is the field in the Post class
    private List<Post> posts;
}

@Entity
public class Post {
    @Id
    @GeneratedValue
    private Integer id;

    @ManyToOne
    @JoinColumn(name = "user_id") // Owning side
    private User user;
}
```

- **Table Creation**:
    - `User`: `id`
    - `Post`: `id`, `user_id` (foreign key to `User`)

---

### **2. `@JoinColumn`**

- **Purpose**: Specifies the foreign key column in the owning side of the relationship.
- **Where to Use**: On the owning side of `@ManyToOne` or `@OneToOne`.

#### Example: `@ManyToOne`

```java
@Entity
public class Employee {
    @Id
    @GeneratedValue
    private Integer id;

    @ManyToOne
    @JoinColumn(name = "dept_id") // Foreign key column in Employee table
    private Department department;
}

@Entity
public class Department {
    @Id
    @GeneratedValue
    private Integer id;
}
```

- **Table Creation**:
    - `Employee`: `id`, `dept_id` (foreign key to `Department`)
    - `Department`: `id`

---

### **3. `@JoinTable` and `@JoinColumns`**

- **Purpose**: Defines a join table for `@ManyToMany` or complex mappings requiring a join table.
- **Where to Use**: In `@ManyToMany` relationships or when multiple join columns are needed.

#### Example: `@ManyToMany`

```java
@Entity
public class Student {
    @Id
    @GeneratedValue
    private Integer id;

    @ManyToMany
    @JoinTable(
        name = "student_course",
        joinColumns = @JoinColumn(name = "student_id"),
        inverseJoinColumns = @JoinColumn(name = "course_id")
    )
    private List<Course> courses;
}

@Entity
public class Course {
    @Id
    @GeneratedValue
    private Integer id;

    @ManyToMany(mappedBy = "courses") // Bidirectional relationship
    private List<Student> students;
}
```

- **Table Creation**:
    - `Student`: `id`
    - `Course`: `id`
    - `student_course`: `student_id`, `course_id` (join table)

---

### **4. `@ElementCollection`**

- **Purpose**: Maps a collection of basic types or embeddable objects.
- **Where to Use**: For collections of values (not entities).

#### Example:

```java
@Entity
public class User {
    @Id
    @GeneratedValue
    private Integer id;

    @ElementCollection
    @CollectionTable(name = "user_addresses", joinColumns = @JoinColumn(name = "user_id"))
    private List<String> addresses;
}
```

- **Table Creation**:
    - `User`: `id`
    - `user_addresses`: `user_id` (foreign key to `User`), `addresses`

---

### **5. `@ManyToMany`**

- **Purpose**: Models a many-to-many relationship.
- **Where to Use**: When both sides can have multiple relationships with each other.

#### Example:

```java
// Same as @JoinTable example above
```

---

### **6. `@ManyToOne`**

- **Purpose**: Models a many-to-one relationship.
- **Where to Use**: When multiple entities reference a single parent.

#### Example:

```java
// Same as @JoinColumn example above
```

---

### **7. `@OneToMany`**

- **Purpose**: Models a one-to-many relationship.
- **Where to Use**: When one entity references multiple child entities.

#### Example:

```java
// Same as @MappedBy example above
```

---

### **8. `@TargetEntity`**

- **Purpose**: Specifies the target entity class in generic collections.
- **Where to Use**: When using generic collections without type inference.

#### Example:

```java
@Entity
public class User {
    @Id
    @GeneratedValue
    private Integer id;

    @OneToMany(targetEntity = Post.class) // Explicit target class
    private List posts;
}
```

---

### **Summary of Table Creation**

|Annotation|Owning Side|Inverse Side|Join Table/Foreign Key|Table Creation Description|
|---|---|---|---|---|
|`@MappedBy`|No|Yes|Depends on owning side|Inverse side refers to the owning side's field.|
|`@JoinColumn`|Yes|No|Foreign Key|Adds a foreign key to the owning side's table.|
|`@JoinTable`|Yes|Yes|Join Table|Creates a separate table for many-to-many relations.|
|`@ElementCollection`|No|No|Foreign Key|Creates a collection table for basic types.|
|`@ManyToOne`|Yes|No|Foreign Key|Foreign key in the many-side table.|
|`@OneToMany`|No|Yes|Depends on `mappedBy`|Typically uses a foreign key in the child table.|
|`@ManyToMany`|Yes|Yes|Join Table|Creates a join table linking both entities.|

---

By choosing the appropriate annotations and configurations, you can model various database relationships effectively.