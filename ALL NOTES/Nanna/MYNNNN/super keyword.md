---
notion_page_id: 3f5db6aa-17a8-815e-bd65-d9c16a68dae8
---
Absolutely! Let’s go **line by line** to explain your paragraph clearly and deeply:

---

### ✅ **Line 1:**

> **Variables and methods of superclass can be overridden in subclass.**

✔️ In Java, **methods** can be overridden (if not `final`, `static`, or `private`).  
🔸 **Variables**, however, are **hidden**, not technically overridden.

---

### ✅ **Line 2:**

> **In case of overriding, a subclass object calls its own variables and methods.**

✔️ If a method is overridden, the **child class's method** will be called at **runtime**, even when using a parent reference.

🔸 For variables, the **reference type** (not object type) determines which variable is accessed.

---

### ✅ **Line 3:**

> **Subclass cannot access the variables and methods of superclass because the overridden variables or methods hide the methods and variables of superclass.**

✔️ Yes, if a subclass defines a **method or variable** with the same name, it **hides** the superclass version.

But… 👇

---

### ✅ **Line 4:**

> **But still Java provides a way to access superclass members even if its members are overridden.**

✔️ True. Java provides the `super` keyword to access the hidden or overridden **methods** and **variables** of the parent class.

---

### ✅ **Line 5:**

> **`super` is used to access superclass variables, methods, constructors.**

✔️ Correct. The `super` keyword has **3 uses**:

1. Call superclass constructor: `super(...)`
    
2. Call superclass method: `super.methodName()`
    
3. Access superclass variable: `super.variableName`
    

---

### ✅ **Line 6:**

> **`super` can be used in two forms:**

✔️ You're introducing the two primary forms.

---

### ✅ **Line 7:**

> **1) First form is for calling superclass constructor.**

✔️ Example:

```java
class Parent {
    Parent(String msg) {
        System.out.println("Parent: " + msg);
    }
}

class Child extends Parent {
    Child() {
        super("Hello"); // ✅ Calls parent constructor
        System.out.println("Child constructor");
    }
}
```

---

### ✅ **Line 8:**

> **2) Second one is to call superclass variables, methods.**

✔️ Example:

```java
class Parent {
    String name = "Parent";

    void greet() {
        System.out.println("Hello from Parent");
    }
}

class Child extends Parent {
    String name = "Child";

    void greet() {
        System.out.println("Hello from Child");
        System.out.println(super.name);   // ✅ access parent variable
        super.greet();                    // ✅ call parent method
    }
}
```

---

### ✅ **Line 9:**

> **`super` if present must be the first statement.**

✔️ Important rule:

- Only applies when you're calling **constructor** using `super(...)`.
    
- It must be the **first line** in the child constructor.
    

❌ **Wrong:**

```java
class Child extends Parent {
    Child() {
        System.out.println("Something");  // ❌ Error: super() must be first
        super();
    }
}
```

✅ **Right:**

```java
Child() {
    super();  // ✅ First line
    System.out.println("Child constructor");
}
```

---

## 🧾 Summary:

|Feature|Description|
|---|---|
|Method overriding|Subclass provides new implementation for parent method|
|Variable hiding|Subclass variable hides parent variable (based on reference)|
|`super()`|Calls superclass constructor (must be first line)|
|`super.method()`|Calls overridden method of superclass|
|`super.variable`|Accesses hidden variable of superclass|

---

Let me know if you’d like a full working code demo that shows **method overriding + variable hiding + constructor chaining** using `super`.Absolutely! Let’s go **line by line** to explain your paragraph clearly and deeply:

---

### ✅ **Line 1:**

> **Variables and methods of superclass can be overridden in subclass.**

✔️ In Java, **methods** can be overridden (if not `final`, `static`, or `private`).  
🔸 **Variables**, however, are **hidden**, not technically overridden.

---

### ✅ **Line 2:**

> **In case of overriding, a subclass object calls its own variables and methods.**

✔️ If a method is overridden, the **child class's method** will be called at **runtime**, even when using a parent reference.

🔸 For variables, the **reference type** (not object type) determines which variable is accessed.

---

### ✅ **Line 3:**

> **Subclass cannot access the variables and methods of superclass because the overridden variables or methods hide the methods and variables of superclass.**

✔️ Yes, if a subclass defines a **method or variable** with the same name, it **hides** the superclass version.

But… 👇

---

### ✅ **Line 4:**

> **But still Java provides a way to access superclass members even if its members are overridden.**

✔️ True. Java provides the `super` keyword to access the hidden or overridden **methods** and **variables** of the parent class.

---

### ✅ **Line 5:**

> **`super` is used to access superclass variables, methods, constructors.**

✔️ Correct. The `super` keyword has **3 uses**:

1. Call superclass constructor: `super(...)`
    
2. Call superclass method: `super.methodName()`
    
3. Access superclass variable: `super.variableName`
    

---

### ✅ **Line 6:**

> **`super` can be used in two forms:**

✔️ You're introducing the two primary forms.

---

### ✅ **Line 7:**

> **1) First form is for calling superclass constructor.**

✔️ Example:

```java
class Parent {
    Parent(String msg) {
        System.out.println("Parent: " + msg);
    }
}

class Child extends Parent {
    Child() {
        super("Hello"); // ✅ Calls parent constructor
        System.out.println("Child constructor");
    }
}
```

---

### ✅ **Line 8:**

> **2) Second one is to call superclass variables, methods.**

✔️ Example:

```java
class Parent {
    String name = "Parent";

    void greet() {
        System.out.println("Hello from Parent");
    }
}

class Child extends Parent {
    String name = "Child";

    void greet() {
        System.out.println("Hello from Child");
        System.out.println(super.name);   // ✅ access parent variable
        super.greet();                    // ✅ call parent method
    }
}
```

---

### ✅ **Line 9:**

> **`super` if present must be the first statement.**

✔️ Important rule:

- Only applies when you're calling **constructor** using `super(...)`.
    
- It must be the **first line** in the child constructor.
    

❌ **Wrong:**

```java
class Child extends Parent {
    Child() {
        System.out.println("Something");  // ❌ Error: super() must be first
        super();
    }
}
```

✅ **Right:**

```java
Child() {
    super();  // ✅ First line
    System.out.println("Child constructor");
}
```

---

## 🧾 Summary:

|Feature|Description|
|---|---|
|Method overriding|Subclass provides new implementation for parent method|
|Variable hiding|Subclass variable hides parent variable (based on reference)|
|`super()`|Calls superclass constructor (must be first line)|
|`super.method()`|Calls overridden method of superclass|
|`super.variable`|Accesses hidden variable of superclass|

---

Let me know if you’d like a full working code demo that shows **method overriding + variable hiding + constructor chaining** using `super`.