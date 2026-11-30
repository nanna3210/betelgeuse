TY ## ClassLoader in the JVM

![Image](https://legacy-us-images.foundryco.app/images/article/2023/06/classloaders-fig1-100942398-large.jpg?auto=webp&quality=85%2C70)

![Image](https://docs.oracle.com/cd/E19501-01/819-3659/images/dgdeploy2.gif)

![Image](https://www.artima.com/insidejvm/ed2/images/fig7-1.gif)

![Image](https://www.freecodecamp.org/news/content/images/2021/01/image-40.png)

In the **Java Virtual Machine**, the **ClassLoader** is responsible for **loading `.class` files (bytecode) into memory so the JVM can execute them**.

When you run a Java program, the class loader **finds, loads, verifies, and prepares classes** before execution.

---

# 1️⃣ Simple Definition

> A **ClassLoader** loads compiled **Java bytecode (.class files)** into JVM memory at runtime.

Example:

```java
User user = new User();
```

When JVM sees `User`, it:

1. Searches for `User.class`
    
2. Loads it
    
3. Verifies it
    
4. Initializes it
    

All of this is done by the **ClassLoader subsystem**.

---

# 2️⃣ Where ClassLoader Fits in JVM

```mermaid
flowchart TD
A[Java Source Code .java] --> B[javac Compiler]
B --> C[Bytecode .class]
C --> D[ClassLoader Subsystem]
D --> E[Runtime Data Areas]
E --> F[Execution Engine]
F --> G[Program Output]
```

So the **ClassLoader is the entry point of JVM execution**.

---

# 3️⃣ Responsibilities of ClassLoader

The ClassLoader performs **three main steps**.

|Step|Purpose|
|---|---|
|Loading|Reads `.class` file|
|Linking|Verifies and prepares class|
|Initialization|Executes static blocks|

---

# 4️⃣ Step 1 — Loading

The ClassLoader **locates the class file and loads the bytecode into memory**.

Example search locations:

- `CLASSPATH`
    
- JAR files
    
- system libraries
    

Example:

```java
Class.forName("com.example.User");
```

This forces the JVM to **load the class dynamically**.

---

# 5️⃣ Step 2 — Linking

Linking prepares the class before execution.

It has **three substeps**.

|Step|Description|
|---|---|
|Verification|Checks bytecode validity|
|Preparation|Allocates memory for static variables|
|Resolution|Converts symbolic references to real references|

Example:

```java
static int count = 10;
```

During **preparation**, memory for `count` is allocated.

---

# 6️⃣ Step 3 — Initialization

This is the stage where:

- **static variables are assigned values**
    
- **static blocks are executed**
    

Example:

```java
class Demo {

    static int x = 10;

    static {
        System.out.println("Class initialized");
    }
}
```

When the class loads:

```text
Class initialized
```

runs automatically.

---

# 7️⃣ ClassLoader Hierarchy (Delegation Model)

JVM has **three main class loaders**.

```mermaid
flowchart TD
A[Bootstrap ClassLoader] --> B[Platform ClassLoader]
B --> C[Application ClassLoader]
```

---

## 1️⃣ Bootstrap ClassLoader

Loads **core Java classes**.

Examples:

- `java.lang`
    
- `java.util`
    
- `java.io`
    

Example class:

```java
String s = "Hello";
```

The class `String` is loaded by **Bootstrap ClassLoader**.

---

## 2️⃣ Platform ClassLoader

Loads Java **platform libraries**.

Examples:

- `java.sql`
    
- `java.xml`
    

---

## 3️⃣ Application ClassLoader

Loads classes from:

- your application
    
- classpath
    
- project files
    

Example:

```java
User user = new User();
```

The `User` class is loaded by **Application ClassLoader**.

---

# 8️⃣ Parent Delegation Model (Very Important)

ClassLoaders follow the **parent delegation model**.

Process:

```mermaid
flowchart TD
A[Request to load class] --> B[Application ClassLoader]
B --> C[Platform ClassLoader]
C --> D[Bootstrap ClassLoader]
D --> E{Class found?}
E -- Yes --> F[Load Class]
E -- No --> G[Return to Child Loader]
```

Meaning:

1. Child asks **parent first**
    
2. Parent tries to load
    
3. If parent cannot find it → child loads it
    

---

# 9️⃣ Why Parent Delegation Exists

Security and stability.

Example problem without delegation:

If a hacker creates:

```java
package java.lang;

class String {}
```

Without delegation, JVM might load the **fake String class**.

Parent delegation prevents this.

---

# 🔟 Real Example

Example code:

```java
public class Main {

    public static void main(String[] args) {

        System.out.println(String.class.getClassLoader());

    }
}
```

Output:

```
null
```

Because **Bootstrap ClassLoader loads String**, and it is implemented in **native code**.

---

# 1️⃣1️⃣ ClassLoader Flow Example

When JVM executes:

```java
new User();
```

Flow:

```mermaid
flowchart TD
A[new User()] --> B[Application ClassLoader]
B --> C[Check parent loader]
C --> D[Bootstrap Loader]
D --> E{Class exists?}
E -- No --> F[Return to App Loader]
F --> G[Load User.class]
G --> H[Verify + Prepare + Initialize]
H --> I[Object created]
```

---

# 1️⃣2️⃣ Real-World Use Cases

ClassLoaders are heavily used in:

|Technology|Purpose|
|---|---|
|Spring Boot|load beans dynamically|
|Tomcat|load web applications|
|OSGi|modular runtime|
|Plugin systems|dynamic loading|

---

# 1️⃣3️⃣ Interview-Ready Answer

**What does ClassLoader do in JVM?**

> ClassLoader is responsible for dynamically loading Java classes into JVM memory. It performs three major operations: loading the class bytecode, linking (verification, preparation, resolution), and initialization of static variables and blocks. JVM uses a hierarchical class loader system consisting of Bootstrap, Platform, and Application class loaders following the parent delegation model.

---

# 1️⃣4️⃣ Common & Tricky Interview Questions

### 1️⃣ Why does `String.class.getClassLoader()` return null?

Because `String` is loaded by the **Bootstrap ClassLoader**, which is implemented in **native code**.

---

### 2️⃣ Can we create our own ClassLoader?

Yes.

By extending:

```java
ClassLoader
```

Example:

```java
class MyLoader extends ClassLoader {
}
```

---

### 3️⃣ What is the parent delegation model?

A mechanism where **class loaders ask their parent first before loading a class**.

---

### 4️⃣ When does class initialization happen?

When:

- object created
    
- static method called
    
- static variable accessed
    

---

✅ If you want, I can also show you the **deep internal working**:

**“How JVM loads a class step-by-step internally (with bytecode verification process)”**

This concept is **very important for GraalVM and advanced JVM interviews**.