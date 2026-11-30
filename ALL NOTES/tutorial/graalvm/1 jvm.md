---
notionPageId: 3f6db6aa-17a8-8158-8ec9-e7980f5e12f2
notionPageUrl: https://app.notion.com/p/1-jvm-3f6db6aa17a881588ec9e7980f5e12f2
notionLastEditedTime: 2026-10-11T13:18:00.000Z
obsidianLastSyncedAt: 2026-10-11T13:18:39.330Z
---
## Architecture of a Traditional JVM

![Image](https://www.tutorialspoint.com/java/images/architecture.jpg)

![Image](https://miro.medium.com/0%2AfdCB5GSyCqVXUx0E.jpg)

![Image](https://miro.medium.com/1%2AsG2wIZg7SqyhKMKD1jxM9A.png)

![Image](https://miro.medium.com/v2/resize%3Afit%3A1400/1%2ANUx1aUOazaHRFp_PLwE9cg.jpeg)

The **Java Virtual Machine** is the runtime environment that executes **Java bytecode** produced by the Java compiler.

A traditional JVM architecture mainly consists of **three major subsystems**:

1. **Class Loader Subsystem**
    
2. **Runtime Data Areas (Memory)**
    
3. **Execution Engine**
    

---

# 1️⃣ High-Level JVM Architecture

```
Java Source Code (.java)
        ↓
Java Compiler (javac)
        ↓
Bytecode (.class)
        ↓
     JVM
 ┌───────────────────────┐
 │ Class Loader Subsystem│
 ├───────────────────────┤
 │ Runtime Data Areas    │
 │  Heap                 │
 │  Stack                │
 │  Method Area          │
 │  PC Register          │
 │  Native Stack         │
 ├───────────────────────┤
 │ Execution Engine      │
 │  Interpreter          │
 │  JIT Compiler         │
 │  Garbage Collector    │
 └───────────────────────┘
        ↓
   Native Machine Code
```

---

# 2️⃣ Class Loader Subsystem

The **Class Loader** loads `.class` files into JVM memory.

### Responsibilities

1. **Loading**
    
2. **Linking**
    
3. **Initialization**
    

### Loading

Loads bytecode into JVM memory.

Example:

```java
Class.forName("com.example.User");
```

### Linking

Linking has three steps:

|Step|Purpose|
|---|---|
|Verification|Check bytecode safety|
|Preparation|Allocate memory for static variables|
|Resolution|Replace symbolic references|

### Initialization

Static variables and static blocks are executed.

```java
static {
    System.out.println("Class initialized");
}
```

---

# 3️⃣ Runtime Data Areas (JVM Memory)

This is the **memory structure of JVM**.

### Thread-Shared Areas

|Memory|Purpose|
|---|---|
|Heap|Stores objects|
|Method Area|Class metadata|

### Thread-Private Areas

|Memory|Purpose|
|---|---|
|Stack|Method calls|
|PC Register|Instruction pointer|
|Native Method Stack|Native code execution|

---

## Heap Memory

- Stores **objects and arrays**
    
- Managed by **Garbage Collector**
    

Example:

```java
User user = new User();
```

The `user` object is stored in **heap memory**.

---

## Stack Memory

Each thread has its own **stack**.

Stores:

- local variables
    
- method calls
    
- partial results
    

Example stack frame:

```
main()
 ├── methodA()
 │    ├── methodB()
```

Each method creates a **stack frame**.

---

## Method Area

Stores:

- class metadata
    
- method definitions
    
- static variables
    
- constant pool
    

Example:

```java
static int count = 10;
```

Stored in **method area**.

---

## PC Register

Each thread has its own **Program Counter Register**.

It stores:

```
current instruction address
```

Used by JVM to track execution.

---

## Native Method Stack

Used when JVM executes **native methods**.

Example:

```java
System.currentTimeMillis();
```

This calls native **C/C++ code**.

---

# 4️⃣ Execution Engine

The **Execution Engine** runs the bytecode.

Components:

1. Interpreter
    
2. JIT Compiler
    
3. Garbage Collector
    

---

## Interpreter

Reads bytecode **line by line** and executes it.

Problem:

```
Slower performance
```

---

## JIT Compiler (Just-In-Time)

The **JIT compiler** converts bytecode into **native machine code**.

Advantages:

- faster execution
    
- optimized code
    

Example flow:

```
Bytecode → JIT → Native Code
```

---

## Garbage Collector

Automatically deletes unused objects.

Example:

```java
User u = new User();
u = null;
```

The object becomes **eligible for GC**.

Common collectors:

- Serial GC
    
- Parallel GC
    
- G1 GC
    
- ZGC
    

---

# 5️⃣ Native Interface (JNI)

JVM can interact with native libraries using **Java Native Interface**.

Example:

Java calling C code.

---

# 6️⃣ End-to-End Execution Flow

```
Java Program
     ↓
javac Compiler
     ↓
Bytecode (.class)
     ↓
Class Loader loads classes
     ↓
Runtime Memory allocation
     ↓
Execution Engine executes bytecode
     ↓
JIT converts hot code to native
     ↓
Program runs faster
```

---

# 7️⃣ Real-World Example

Example code:

```java
public class Main {
    public static void main(String[] args) {
        int a = 10;
        int b = 20;
        int sum = a + b;
        System.out.println(sum);
    }
}
```

Execution inside JVM:

1. ClassLoader loads `Main.class`
    
2. Stack frame created for `main()`
    
3. Variables stored in stack
    
4. JIT compiles frequently used code
    
5. GC manages memory
    

---

# 8️⃣ Interview-Ready Answer

**What is the architecture of JVM?**

> JVM architecture consists of the Class Loader Subsystem, Runtime Data Areas, and Execution Engine. The Class Loader loads bytecode, Runtime Data Areas manage memory (heap, stack, method area), and the Execution Engine executes bytecode using an interpreter and JIT compiler while the garbage collector manages memory.

---

# 9️⃣ Common & Tricky Interview Questions

### 1️⃣ Difference between Heap and Stack

|Heap|Stack|
|---|---|
|Stores objects|Stores method calls|
|Shared across threads|Thread-specific|
|GC managed|Automatically cleaned|

---

### 2️⃣ What is Method Area?

Stores:

- class metadata
    
- static variables
    
- constant pool
    

---

### 3️⃣ Why is JVM platform independent?

Because Java compiles to **bytecode**, which runs on any JVM.

---

### 4️⃣ What is JIT compiler?

A runtime compiler that converts bytecode into optimized machine code.

---

💡 If you want, I can also show you the **next concept that connects directly to GraalVM**:

### **HotSpot JVM Architecture (C1 + C2 compiler)**

Understanding this is **extremely important**, because **GraalVM replaces the C2 compiler**.