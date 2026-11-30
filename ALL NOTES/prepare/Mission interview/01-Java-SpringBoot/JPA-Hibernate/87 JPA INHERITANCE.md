---
notion_page_id: 3f5db6aa-17a8-81d1-9acb-e39bbc83be0c
---
Excellent 🔥  
**JPA Inheritance** is a classic interview + architecture topic.

We’ll cover:

- Why inheritance is needed in JPA
    
- The 3 inheritance strategies
    
- Table structure for each
    
- Performance trade-offs
    
- When to use what
    
- Real code examples
    

No specs. Pure JPA.

---

# 🧠 Why JPA Inheritance Exists

Suppose you have:

- `Employee`
    
- `Manager`
    
- `Developer`
    

All share:

- `id`
    
- `name`
    
- `salary`
    

Instead of duplicating fields, we model:

```text
Employee (base class)
   ↑
Manager
Developer
```

JPA supports mapping this OOP inheritance to relational tables.

---

# 🧩 Step 1: Base Class

## 📄 `Employee.java`

```java
@Entity
@Inheritance(strategy = InheritanceType.SINGLE_TABLE)
@DiscriminatorColumn(name = "employee_type")
public abstract class Employee {

    @Id
    @GeneratedValue
    private Long id;

    private String name;
    private Double salary;
}
```

---

# 🧩 Step 2: Subclasses

## 📄 `Manager.java`

```java
@Entity
@DiscriminatorValue("MANAGER")
public class Manager extends Employee {

    private Double bonus;
}
```

---

## 📄 `Developer.java`

```java
@Entity
@DiscriminatorValue("DEVELOPER")
public class Developer extends Employee {

    private String programmingLanguage;
}
```

---

# 🔥 There Are 3 Inheritance Strategies

```text
1️⃣ SINGLE_TABLE
2️⃣ JOINED
3️⃣ TABLE_PER_CLASS
```

Let’s break each.

---

# 1️⃣ SINGLE_TABLE (Default & Most Used)

```java
@Inheritance(strategy = InheritanceType.SINGLE_TABLE)
```

---

## 📊 Database Structure

One table:

```sql
employee
----------------------------------------
id | name | salary | bonus | language | employee_type
```

### Example Row

|id|name|salary|bonus|language|employee_type|
|---|---|---|---|---|---|
|1|John|50000|5000|NULL|MANAGER|
|2|Sam|40000|NULL|Java|DEVELOPER|

---

## ✅ Advantages

- Fast queries
    
- No joins
    
- Simple structure
    
- Best performance
    

---

## ❌ Disadvantages

- Many NULL columns
    
- Schema not normalized
    

---

## 📌 When to Use

✔ Most real-world cases  
✔ Large data volume  
✔ Performance-sensitive apps

---

# 2️⃣ JOINED Strategy

```java
@Inheritance(strategy = InheritanceType.JOINED)
```

---

## 📊 Database Structure

### employee table

```sql
id | name | salary
```

### manager table

```sql
id | bonus
```

### developer table

```sql
id | programmingLanguage
```

---

## 🔍 Query Example

To fetch a Manager:

```sql
SELECT *
FROM employee e
JOIN manager m ON e.id = m.id
```

---

## ✅ Advantages

- Normalized schema
    
- No NULL columns
    
- Clean design
    

---

## ❌ Disadvantages

- JOIN required
    
- Slower queries
    
- More complex SQL
    

---

## 📌 When to Use

✔ Strict database design rules  
✔ Moderate data size  
✔ When normalization matters

---

# 3️⃣ TABLE_PER_CLASS (Rarely Used)

```java
@Inheritance(strategy = InheritanceType.TABLE_PER_CLASS)
```

---

## 📊 Database Structure

Separate tables:

### manager

```sql
id | name | salary | bonus
```

### developer

```sql
id | name | salary | language
```

---

## ❌ Major Problem

Polymorphic query:

```java
List<Employee> employees = employeeRepository.findAll();
```

Generates:

```sql
SELECT ... FROM manager
UNION
SELECT ... FROM developer
```

💥 Very slow  
💥 Hard to scale

---

## 📌 When to Use

Almost never.

---

# 📊 Strategy Comparison

|Feature|SINGLE_TABLE|JOINED|TABLE_PER_CLASS|
|---|---|---|---|
|Performance|⭐⭐⭐|⭐⭐|⭐|
|Normalized|❌|✅|✅|
|Null columns|Yes|No|No|
|Polymorphic query|Fast|Medium|Slow|
|Real-world usage|⭐⭐⭐|⭐⭐|Rare|

---

# 🧠 How Discriminator Works

For SINGLE_TABLE:

```java
@DiscriminatorColumn(name = "employee_type")
```

Stores:

```text
MANAGER
DEVELOPER
```

JPA reads this value to decide which subclass to instantiate.

---

# 🧠 Polymorphic Query Example

```java
List<Employee> employees = employeeRepository.findAll();
```

JPA automatically:

- Reads discriminator
    
- Creates correct subclass object
    

No casting needed.

---

# 🎯 Interview-Ready Answer

> JPA supports inheritance using three strategies: SINGLE_TABLE, JOINED, and TABLE_PER_CLASS. SINGLE_TABLE is the most performant and commonly used, JOINED provides normalization at the cost of joins, and TABLE_PER_CLASS is rarely used due to poor performance in polymorphic queries.

---

# 📌 Common & Tricky Interview Questions

### ❓ Which inheritance strategy is fastest?

➡️ SINGLE_TABLE

### ❓ Which is most normalized?

➡️ JOINED

### ❓ Why is TABLE_PER_CLASS slow?

➡️ Requires UNION queries

### ❓ Can we query base class?

➡️ Yes, polymorphic queries supported.

### ❓ Is discriminator required?

➡️ For SINGLE_TABLE, yes.

---

# 🚀 What’s Next?

Great advanced topics from here:

1️⃣ **MappedSuperclass vs Inheritance**  
2️⃣ **@Embeddable vs Inheritance**  
3️⃣ **Polymorphic JPQL queries deep dive**

Say `next 1`, `next 2`, or `next 3` 🔥