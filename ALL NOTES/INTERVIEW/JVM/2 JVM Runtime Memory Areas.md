---
notion_page_id: 3f5db6aa-17a8-8128-80d9-cab7a1f83306
---
# Chapter 2 — JVM Runtime Memory Areas

# The Foundation of Heap, Stack, and Garbage Collection

This chapter is arguably the **most important chapter in JVM**.

Why?

Because almost every JVM topic eventually comes back to memory:

- Garbage Collection → Heap
    
- Memory Leaks → Heap
    
- StackOverflowError → Stack
    
- OutOfMemoryError → Heap/Metaspace
    
- Thread Issues → Stack
    
- Class Loading → Metaspace
    

Before learning GC, we must know:

> **Where exactly does the JVM store things?**

---

# Big Picture

When a JVM starts:

```bash
java Main
```

it creates several memory regions.

Some are:

### Shared by all threads

```text
Heap
Metaspace
Code Cache
```

Some are:

### Private to each thread

```text
Java Stack
PC Register
Native Method Stack
```

---

# Complete JVM Memory Architecture

```text
+------------------------------------------------------+
|                      JVM                             |
+------------------------------------------------------+

       Thread-1                    Thread-2

 +----------------+         +----------------+
 |  PC Register   |         |  PC Register   |
 +----------------+         +----------------+

 +----------------+         +----------------+
 |  Java Stack    |         |  Java Stack    |
 +----------------+         +----------------+

 +----------------+         +----------------+
 | Native Stack   |         | Native Stack   |
 +----------------+         +----------------+

-------------------------------------------------------

                SHARED MEMORY

+------------------------------------------------------+
|                      HEAP                            |
+------------------------------------------------------+

+------------------------------------------------------+
|                    Metaspace                         |
+------------------------------------------------------+

+------------------------------------------------------+
|                    Code Cache                        |
+------------------------------------------------------+
```

---

# Mind Map

```text
JVM Memory
│
├── Thread Private
│   │
│   ├── PC Register
│   ├── Java Stack
│   └── Native Stack
│
└── Shared
    │
    ├── Heap
    ├── Metaspace
    └── Code Cache
```

---

# Mermaid Diagram

```mermaid
flowchart TD

JVM

JVM --> Thread1
JVM --> Thread2

Thread1 --> Stack1
Thread1 --> PC1
Thread1 --> Native1

Thread2 --> Stack2
Thread2 --> PC2
Thread2 --> Native2

JVM --> Heap
JVM --> Metaspace
JVM --> CodeCache
```

---

# Why Thread-Private Memory Exists

Imagine:

```java
public void calculate() {
    int x = 10;
}
```

Now 500 users hit your Spring Boot API simultaneously.

Question:

Should all threads share the variable `x`?

No.

Otherwise:

```text
User1 changes x

User2 sees changed value

Chaos
```

Each thread needs its own copy.

That's why:

```text
Stack
PC Register
Native Stack
```

are thread-private.

---

# Why Heap Is Shared

Suppose:

```java
Employee employee = employeeService.findById(1);
```

Thread A creates:

```java
Employee(1,"Nanna")
```

Now Thread B may also need access to the same object.

If objects were stored in Stack:

```text
Thread A Stack
```

other threads could never access them.

Therefore:

```text
Objects live in Heap
```

which is shared.

---

# Memory Ownership

```text
Thread Private

Stack
PC Register
Native Stack

----------------------

Shared

Heap
Metaspace
Code Cache
```

---

# Program Counter Register (PC Register)

Most developers ignore this.

But JVM cannot run without it.

---

## What is PC Register?

Think of it as:

```text
Current Instruction Pointer
```

It stores:

```text
Which instruction is executing right now?
```

---

## Example

```java
public void test() {

    int a = 10;

    int b = 20;

    int c = a + b;
}
```

Bytecode looks roughly like:

```text
0: iconst_10
1: istore_1

2: iconst_20
3: istore_2

4: iload_1
5: iload_2

6: iadd

7: istore_3
```

---

Current execution:

```text
PC Register = 4
```

means:

```text
Next instruction = iload_1
```

---

# Why Every Thread Has Its Own PC Register

Imagine:

```text
Thread A executing line 100

Thread B executing line 500
```

Both need different instruction positions.

Therefore:

```text
Each thread
      gets
its own PC Register
```

---

# Java Stack

This is where local method execution happens.

---

# Real Example

```java
public class Demo {

    public static void main(String[] args) {

        methodA();
    }

    static void methodA() {

        methodB();
    }

    static void methodB() {

        int x = 100;
    }
}
```

---

Execution:

```text
main()

  |
  v

methodA()

  |
  v

methodB()
```

---

# Stack Growth

```text
Top

+--------------------+
| methodB Frame      |
+--------------------+

| methodA Frame      |
+--------------------+

| main Frame         |
+--------------------+

Bottom
```

---

# Method Call = Stack Frame

Every method call creates:

```text
Stack Frame
```

---

# Stack Frame Structure

```text
+-----------------------+
| Local Variables       |
+-----------------------+

| Operand Stack         |
+-----------------------+

| Return Information    |
+-----------------------+
```

---

# Local Variables Example

```java
void test() {

    int age = 25;

    String name = "Nanna";
}
```

Stored in:

```text
Stack Frame
  |
  +--> Local Variables
```

---

# Operand Stack

This is JVM's working area.

---

Example:

```java
int c = a + b;
```

Suppose:

```java
a = 10
b = 20
```

JVM performs:

```text
Push 10

Push 20

Add

Store Result
```

Visualization:

```text
Operand Stack

+------+
| 20   |
+------+

| 10   |
+------+
```

After addition:

```text
Operand Stack

+------+
| 30   |
+------+
```

---

# Stack Frame Lifecycle

Method starts:

```text
Frame Created
```

Method returns:

```text
Frame Destroyed
```

Automatically.

No GC required.

---

# Stack Memory Characteristics

```text
Very Fast

Thread Safe

Automatically Cleaned

No Garbage Collection
```

---

# Native Method Stack

Used when JVM calls:

```java
native
```

methods.

Example:

```java
System.currentTimeMillis();
```

Internally:

```text
Java
  |
  v
C/C++
  |
  v
Operating System
```

Native calls use:

```text
Native Method Stack
```

---

# Metaspace

Many developers still think:

```text
PermGen
```

exists.

Not anymore.

Since Java 8:

```text
Metaspace
```

replaced PermGen.

---

# What Is Stored In Metaspace?

Not objects.

Instead:

```text
Class Metadata

Method Metadata

Field Information

Annotations

ClassLoader Information
```

---

Example

```java
class Employee {
    int id;
}
```

Object:

```text
Heap
```

Class definition:

```text
Metaspace
```

---

Visualization

```text
Metaspace

Employee.class metadata

Department.class metadata

Customer.class metadata
```

---

# Heap

The most important area.

Everything GC cares about is here.

---

Example

```java
Employee employee =
       new Employee();
```

Reference:

```text
Stack
```

Object:

```text
Heap
```

Visualization:

```text
Stack

employee
   |
   |
   v

Heap

+----------------+
| Employee       |
+----------------+
```

---

# Code Cache

When JVM's JIT compiler converts bytecode into machine code:

```text
Bytecode
      |
      v
Machine Code
```

Generated machine code is stored in:

```text
Code Cache
```

so JVM doesn't need to regenerate it repeatedly.

---

# Memory Areas Summary

|Area|Shared?|Stores|
|---|---|---|
|Heap|Yes|Objects|
|Stack|No|Method execution|
|PC Register|No|Current instruction|
|Native Stack|No|Native calls|
|Metaspace|Yes|Class metadata|
|Code Cache|Yes|Compiled machine code|

---

# Real Spring Boot Example

When your Booking Service starts:

```bash
java -jar booking-service.jar
```

### Metaspace

Stores:

```text
BookingController

BookingService

BookingRepository

Spring Classes

Tomcat Classes
```

---

### Heap

Stores:

```text
Beans

Objects

Requests

Responses

DTOs

Entities
```

---

### Stack

For every incoming request:

```text
Thread

    |
    v

Controller()

    |
    v

Service()

    |
    v

Repository()
```

Frames are created.

---

# Common & Tricky Interview Questions

### Q1

Where are objects stored?

```text
Heap
```

---

### Q2

Where are local variables stored?

```text
Stack Frame
```

---

### Q3

Why is Stack thread-safe?

Because:

```text
Each thread
has its own stack
```

---

### Q4

Which memory area is managed by GC?

Primarily:

```text
Heap
```

---

### Q5

What replaced PermGen?

```text
Metaspace
```

---

### Q6

What causes StackOverflowError?

```text
Infinite recursion

or

Very deep recursion
```

creating too many stack frames.

---

# What Comes Next?

### Chapter 3 — Java Stack Deep Dive

There we'll go much deeper:

- Stack Frames Internals
    
- Local Variable Table
    
- Operand Stack
    
- Method Invocation Process
    
- Recursive Calls
    
- StackOverflowError Internals
    
- Why local variables are thread-safe
    
- Real bytecode walkthroughs
    

That chapter is where you'll finally understand **exactly what happens during a method call inside the JVM**.