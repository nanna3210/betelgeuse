---
notion_page_id: 3f5db6aa-17a8-81c3-a43d-d7dc319eb074
---
In **JPA (Java Persistence API)**, the `@Table` annotation is used to specify the table in the database that an entity should map to.  
It’s typically placed on top of the `@Entity` class.

Here’s the **full breakdown** of the `@Table` annotation and **all its attributes**:

---

## **Declaration**

```java
@Target(TYPE)
@Retention(RUNTIME)
public @interface Table {
    String name() default "";
    String catalog() default "";
    String schema() default "";
    UniqueConstraint[] uniqueConstraints() default {};
    Index[] indexes() default {};
}
```

---

## **Attributes**

### 1. **name**

- **Purpose**: Specifies the table name in the database.
    
- **Default**: The entity class name (if omitted).
    
- **Example**:
    

```java
@Table(name = "employees")
```

---

### 2. **catalog**

- **Purpose**: Specifies the database catalog where the table resides.
    
- **Usage**: Rarely used unless your DB organizes schemas into catalogs (e.g., MySQL).
    
- **Example**:
    

```java
@Table(name = "employees", catalog = "hr_db")
```

---

### 3. **schema**

- **Purpose**: Specifies the schema in which the table is found.
    
- **Usage**: Useful when the DB has multiple schemas (e.g., `public`, `sales`).
    
- **Example**:
    

```java
@Table(name = "employees", schema = "sales")
```

---

### 4. **uniqueConstraints**

- **Purpose**: Defines one or more **unique constraints** on columns.
    
- **Type**: Array of `@UniqueConstraint`
    
- **Example**:
    

```java
@Table(
    name = "employees",
    uniqueConstraints = {
        @UniqueConstraint(name = "UK_EMP_EMAIL", columnNames = {"email"})
    }
)
```

- **Notes**:
    
    - `name`: The name of the constraint in the database.
        
    - `columnNames`: Array of column names for uniqueness.
        

---

### 5. **indexes** _(JPA 2.1+)_

- **Purpose**: Defines one or more database indexes on columns.
    
- **Type**: Array of `@Index`
    
- **Example**:
    

```java
@Table(
    name = "employees",
    indexes = {
        @Index(name = "IDX_EMP_LASTNAME", columnList = "last_name"),
        @Index(name = "IDX_EMP_EMAIL", columnList = "email", unique = true)
    }
)
```

- **Notes**:
    
    - `name`: Index name in DB.
        
    - `columnList`: Comma-separated column names.
        
    - `unique`: Whether the index is unique.
        

---

## **Full Example**

```java
import jakarta.persistence.*;

@Entity
@Table(
    name = "employees",
    schema = "hr",
    catalog = "company_db",
    uniqueConstraints = {
        @UniqueConstraint(name = "UK_EMP_EMAIL", columnNames = {"email"})
    },
    indexes = {
        @Index(name = "IDX_EMP_LASTNAME", columnList = "last_name"),
        @Index(name = "IDX_EMP_EMAIL", columnList = "email", unique = true)
    }
)
public class Employee {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private String firstName;
    private String lastName;
    private String email;

    // getters & setters
}
```

---

If you want, I can also give you a **table summarizing all attributes of `@Table` with default values, data types, and JPA version availability** so it’s easy to remember. That would make it a quick reference guide.