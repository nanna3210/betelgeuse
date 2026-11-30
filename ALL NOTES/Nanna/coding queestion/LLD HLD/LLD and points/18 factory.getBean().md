---
notion_page_id: 3f5db6aa-17a8-813f-8aa3-e12655a32e15
---
Exactly 👍 you got it right.

When we say methods like `createStatement()`, `executeQuery()`, or `factory.getBean()` are **factory methods**, we mean:

- They **hide the object creation logic**.
    
- You don’t call `new SomeObject()` yourself.
    
- Instead, you call a method (like `createStatement()` or `getBean()`), and that method **decides which specific object to return**, possibly based on configuration, parameters, or runtime conditions.
    

---

### Examples:

1. **JDBC**
    

```java
Connection con = DriverManager.getConnection("jdbc:mysql://localhost:3306/test", "root", "pass");

// Factory method
Statement stmt = con.createStatement();  
// It gives you a Statement object, but you don’t know/care whether it’s MySQLStatement, OracleStatement, etc.
```

Here `createStatement()` is a **factory method** because it **creates and returns an object** (a `Statement`) without the caller using `new`.

---

2. **Spring**
    

```java
ApplicationContext context = new ClassPathXmlApplicationContext("beans.xml");

// Factory method
MyService service = context.getBean(MyService.class);
```

Here, `getBean()` is a **factory method** because it **returns an instance** of your bean. You don’t create it directly with `new`.

---

✅ **Definition in simple words**:  
A **factory method** is a method that **returns objects instead of creating them directly with `new`**, often based on input or configuration.

---

Do you want me to show **the difference between `new` vs Factory method (`getBean()` or `createStatement()`) with a small code example**?