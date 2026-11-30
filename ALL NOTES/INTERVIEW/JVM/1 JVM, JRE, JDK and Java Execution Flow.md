---
notion_page_id: 3f5db6aa-17a8-8164-afe0-f9b51a04ca18
---
# JVM Mastery Program — Chapter 1

# JVM, JRE, JDK and Java Execution Flow

Before we discuss Heap, Stack, GC, or Memory Management, we must answer:

> When you execute:

```java
public class Main {
    public static void main(String[] args) {
        System.out.println("Hello Nanna");
    }
}
```

What exactly happens from source code to machine code?

---

# Learning Objectives

After this chapter, you will understand:

✅ What is JVM

✅ What is JRE

✅ What is JDK

✅ How Java code executes

✅ Why Java is platform independent

✅ What bytecode is

✅ Where JVM fits into the picture

✅ Interview questions around JVM/JDK/JRE

---

# Big Picture Mind Map

```text
JAVA ECOSYSTEM

Java
│
├── JDK
│   │
│   ├── JRE
│   │   │
│   │   └── JVM
│   │
│   ├── javac
│   ├── javadoc
│   ├── jdb
│   └── jconsole
│
└── Java Source Code
```

---

# The Most Common Interview Question

### What is the difference between JVM, JRE and JDK?

Most people memorize:

```text
JDK > JRE > JVM
```

But they don't understand it.

Let's understand with a real analogy.

---

# Real World Example

Imagine you want to drive a car.

## Driver

You

## Engine

JVM

## Car

JRE

## Complete Factory

JDK

```text
JDK
 |
 +---- JRE
          |
          +---- JVM
```

---

# JDK (Java Development Kit)

JDK is used to develop Java applications.

Contains:

```text
JDK
│
├── JRE
│
├── javac
├── jdb
├── javadoc
├── jar
├── jconsole
├── jps
├── jstack
└── jmap
```

---

### Why Developers Need JDK

When you write:

```java
System.out.println("Hello");
```

Java source code cannot execute directly.

It must first be compiled.

The compiler is:

```text
javac
```

which exists inside JDK.

---

# JRE (Java Runtime Environment)

Suppose you already have:

```text
Main.class
```

compiled.

Now you only want to run it.

You don't need:

```text
javac
```

anymore.

You only need:

```text
JRE
```

which contains:

```text
JRE
│
├── JVM
│
└── Java Libraries
```

---

# JVM (Java Virtual Machine)

This is the heart of Java.

JVM is responsible for:

```text
Loading Classes

Managing Memory

Creating Objects

Garbage Collection

Executing Bytecode

Thread Management

Exception Handling
```

---

# Visual Relationship

```mermaid
flowchart TD

A[JDK]

A --> B[JRE]

B --> C[JVM]
```

---

# Java Execution Flow

Let's use:

```java
public class Main {

    public static void main(String[] args) {

        System.out.println("Hello Nanna");
    }
}
```

---

# Step 1 — Write Source Code

File:

```text
Main.java
```

Contains:

```java
public class Main {
    public static void main(String[] args) {
        System.out.println("Hello");
    }
}
```

Human-readable.

---

# Step 2 — Compile

Command:

```bash
javac Main.java
```

Compiler converts:

```text
Main.java
```

into:

```text
Main.class
```

---

# Visual

```mermaid
flowchart LR

A[Main.java]

--> B[javac]

--> C[Main.class]
```

---

# What is Main.class?

It contains:

```text
Bytecode
```

not machine code.

Example:

```text
0:aload_0
1:invokespecial
4:return
```

Humans don't normally write this.

JVM understands it.

---

# Why Bytecode?

Suppose you compile on Windows.

Can Linux execute the same class file?

Yes.

Because:

```text
.class file
```

contains platform-independent bytecode.

---

# Platform Independence

```text
Compile Once

Run Anywhere
```

---

# Visual

```mermaid
flowchart TD

A[Main.class]

--> B[Windows JVM]

A --> C[Linux JVM]

A --> D[Mac JVM]
```

Same bytecode.

Different JVMs.

---

# Important Interview Question

### If Java is platform independent, why do we need different JVMs?

Because:

```text
Bytecode
```

is platform independent.

But:

```text
Machine Code
```

is platform dependent.

---

Example:

Windows CPU instructions:

```text
Machine Code A
```

Linux CPU instructions:

```text
Machine Code B
```

Mac CPU instructions:

```text
Machine Code C
```

Each JVM converts bytecode into machine code suitable for that OS.

---

# Full Execution Flow

This is one of the most important diagrams in JVM.

```mermaid
flowchart LR

A[Java Source Code]

--> B[javac Compiler]

--> C[Bytecode .class]

--> D[JVM]

--> E[Machine Code]

--> F[CPU]
```

---

# What Happens Inside JVM?

Most beginners think:

```text
.class
   |
   v
 JVM
   |
   v
 Output
```

Actually JVM itself is huge.

```text
JVM
│
├── Class Loader
│
├── Runtime Memory
│
├── Execution Engine
│
├── Garbage Collector
│
└── JIT Compiler
```

These are the topics we'll study in the next chapters.

---

# JVM High Level Architecture

```mermaid
flowchart TD

A[Bytecode]

--> B[Class Loader]

--> C[Runtime Memory Areas]

--> D[Execution Engine]

D --> E[JIT Compiler]

D --> F[Garbage Collector]

E --> G[Machine Code]
```

---

# Why JVM Became Popular

Before Java:

```text
C Program

Windows Compile
     |
     X
Linux Run
```

Impossible.

Need recompilation.

---

With Java:

```text
Compile Once

Run Anywhere
```

because of JVM.

---

# Real Spring Boot Example

When you start:

```bash
java -jar booking-service.jar
```

The JVM:

1. Starts
    
2. Loads classes
    
3. Creates memory areas
    
4. Loads Spring classes
    
5. Creates Spring Beans
    
6. Starts Tomcat
    
7. Opens port 8080
    

All of that is performed inside JVM.

---

# Quick Revision Mind Map

```text
Java Program
│
├── Source Code
│
├── javac
│
├── Bytecode
│
├── JVM
│   ├── Class Loader
│   ├── Runtime Memory
│   ├── GC
│   └── Execution Engine
│
└── Machine Code
```

---

# Common & Tricky Interview Questions

### Q1: Difference between JDK, JRE and JVM?

```text
JDK = Development

JRE = Runtime

JVM = Execution Engine
```

---

### Q2: Why Java is platform independent?

Because compiled code becomes:

```text
Bytecode
```

which can run on any JVM.

---

### Q3: Does JVM understand Java code?

No.

JVM understands:

```text
Bytecode (.class)
```

---

### Q4: Who converts Java source code to bytecode?

```text
javac
```

Compiler.

---

### Q5: Who converts bytecode to machine code?

```text
JVM
```

(using the Execution Engine and JIT Compiler).

---

# What's Next?

The next chapter is where JVM memory actually begins:

# Chapter 2 — JVM Runtime Memory Areas

We'll draw the complete JVM memory architecture and start exploring:

- Heap
    
- Stack
    
- Program Counter Register
    
- Native Method Stack
    
- Metaspace
    
- Thread-private vs Shared memory
    

This chapter is the foundation for understanding Garbage Collection and memory management.