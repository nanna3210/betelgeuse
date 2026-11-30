---
notion_page_id: 3f5db6aa-17a8-811f-ab86-ef2dc650b5fa
---
Great questions 👍 Let’s break them down one by one:

---

## 🔹 1. **What is a Factory Method?**

A **factory method** is a **method** that returns an object (instead of creating it directly using `new` keyword).

- It encapsulates object creation logic.
    
- Client doesn’t know the exact class being instantiated, only the method to call.
    

👉 Example:

```java
Connection con = DriverManager.getConnection("jdbc:mysql://localhost:3306/test", "root", "pass");
```

Here, `getConnection()` is a **factory method** because it decides whether to give you a `MySQLConnection`, `OracleConnection`, etc., depending on the URL.

---

## 🔹 2. **What is the difference between Factory Method and Factory Pattern?**

|**Aspect**|**Factory Method**|**Factory Pattern**|
|---|---|---|
|**Definition**|A method that creates and returns objects.|A design pattern (creational) where object creation logic is centralized in a separate class (factory).|
|**Scope**|Just a single method.|Entire pattern/architecture involving a factory class.|
|**Focus**|Provides an interface for creating objects.|Defines a framework for creating families of related objects.|
|**Example**|`DriverManager.getConnection()`|`CarFactory.createCar("luxury")` returns different subclasses like `LuxuryCar`, `BudgetCar`.|

👉 So **Factory Method** is usually part of the **Factory Pattern**.

---

## 🔹 3. **How many types of Factory Methods are there?**

In practice, factory methods can be of a few **types** (ways of implementing them):

1. **Static Factory Method**
    
    - Method is declared as `static`.
        
    - Example:
        
        ```java
        public static Car createCar(String type) {
            if (type.equals("luxury")) return new LuxuryCar();
            else if (type.equals("budget")) return new BudgetCar();
            else return null;
        }
        ```
        
        ✅ Example in JDK → `Integer.valueOf(int i)`
        
2. **Instance Factory Method**
    
    - Object of the factory class is created, and then you call its method to get products.
        
    - Example:
        
        ```java
        CarFactory factory = new CarFactory();
        Car car = factory.createCar("sports");
        ```
        
3. **Abstract Factory Method**
    
    - Factory produces **factories** (a super-factory).
        
    - Used when you want families of related objects.
        
    - Example in JDK → `DocumentBuilderFactory.newInstance()` (creates a factory which then creates builders).
        
4. **Parameterized Factory Method**
    
    - Factory method takes parameters to decide which object to return.
        
    - Example: `DriverManager.getConnection(String url, String user, String pass)`
        

---

✅ **Summary:**

- **Factory Method** → a single method creating objects.
    
- **Factory Pattern** → a design pattern (using multiple factory methods inside a factory class).
    
- **Types** → Static, Instance, Abstract Factory, Parameterized Factory.
    

---

Do you want me to show you a **banking-related Factory Method example** (like `LoanFactory` → `HomeLoan`, `CarLoan`, `PersonalLoan`) for better clarity?