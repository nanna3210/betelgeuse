---
notion_page_id: 3f5db6aa-17a8-8156-b9ed-fa3abc1eb736
---
# Chapter 4 — Heap Memory Deep Dive

# Where Objects Actually Live

This is the chapter where most JVM misconceptions disappear.

Many developers say:

> "Objects are stored in Heap."

That's true, but it's only 5% of the story.

To understand Garbage Collection, Memory Leaks, OutOfMemoryError, and JVM Tuning, you must understand exactly:

- How objects are created
    
- Where references are stored
    
- What lives in Heap
    
- How objects move inside Heap
    
- Why JVM divides Heap into generations
    

---

# Learning Objectives

After this chapter you will understand:

✅ Reference vs Object

✅ Stack vs Heap relationship

✅ Object Creation Process

✅ Object Header

✅ Heap Structure

✅ Young Generation

✅ Eden Space

✅ Survivor Spaces

✅ Old Generation

✅ Object Lifecycle

---

# First Big Misconception

Consider:

```java
Employee emp = new Employee();
```

Most beginners think:

```text
emp = Employee Object
```

Wrong.

There are actually two things created.

### 1. Reference Variable

```java
emp
```

### 2. Actual Object

```java
new Employee()
```

---

# Visual Representation

```text
Stack                         Heap

emp -----------------------> Employee Object
```

The variable `emp` is NOT the object.

It only stores the address/reference of the object.

---

# Real World Analogy

Imagine your friend lives in a house.

```text
Friend = Employee Object

House Address = Reference
```

When you write:

```java
Employee emp = new Employee();
```

You're storing the address, not the entire house.

---

# Memory Diagram

```text
Stack

+------------------+
| emp = 0x100      |
+------------------+

         |
         |
         v

Heap

+------------------+
| Employee Object  |
+------------------+
```

---

# More Than One Reference

```java
Employee e1 = new Employee();

Employee e2 = e1;
```

Memory:

```text
Stack

e1 ----+
       |
       |
e2 ----+

       |
       v

Heap

+------------------+
| Employee Object  |
+------------------+
```

Both references point to the same object.

---

# Proof

```java
e1.name = "Nanna";

System.out.println(e2.name);
```

Output:

```text
Nanna
```

Because there is only one object.

---

# Heap Is Shared Memory

Remember from Chapter 2:

Every thread has its own Stack.

But there is only one Heap.

```mermaid
flowchart TD

Thread1 --> Heap

Thread2 --> Heap

Thread3 --> Heap

Thread4 --> Heap
```

---

# Why Objects Must Live In Heap

Imagine:

```java
Employee employee =
      employeeService.findById(1);
```

If objects were stored in Stack:

```text
Thread A Stack
```

Thread B could never access the same object.

Shared access would be impossible.

That's why objects live in Heap.

---

# What Happens During Object Creation?

Consider:

```java
Employee emp =
       new Employee();
```

A lot happens behind the scenes.

---

# Step 1

JVM checks:

```text
Is Employee.class loaded?
```

If not:

```text
Class Loader loads it.
```

---

# Step 2

JVM determines:

```text
How much memory does this object need?
```

Example:

```java
class Employee {

    int id;

    String name;
}
```

The JVM calculates required memory.

---

# Step 3

Heap memory is allocated.

---

# Step 4

Fields get default values.

```java
id = 0

name = null
```

---

# Step 5

Constructor executes.

```java
new Employee();
```

---

# Final Object

```text
Employee

id = 0

name = null
```

is ready.

---

# Complete Creation Flow

```mermaid
flowchart TD
    A[New Employee]
    B[Class Loaded]
    C[Memory Allocated]
    D[Default Values]
    E[Constructor Execution]
    F[Object Ready]

    A --> B
    B --> C
    C --> D
    D --> E
    E --> F

```

---

# What Is Inside An Object?

Many developers imagine:

```text
Object

id
name
salary
```

Actually every object contains additional JVM information.

---

# Object Structure

```text
+------------------------+
| Object Header          |
+------------------------+
| Instance Data          |
+------------------------+
| Padding                |
+------------------------+
```

---

# Object Header

Contains JVM metadata.

Think of it as the object's identity card.

Stores information such as:

- HashCode
    
- Lock Information
    
- GC Information
    
- Object Age
    

---

# Instance Data

Actual fields.

```java
class Employee {

    int id;

    String name;
}
```

Stored here:

```text
id

name reference
```

---

# Padding

Added for memory alignment.

The CPU accesses aligned memory faster.

---

# Heap Layout

Now let's understand the most important JVM memory structure.

Modern JVM Heap is divided into generations.

---

# Why Divide Heap?

Imagine a Spring Boot application.

Some objects live:

```text
Few milliseconds
```

Example:

```java
RequestDTO
ResponseDTO
```

Some objects live:

```text
Hours
```

Example:

```java
Cache Objects
```

Some live:

```text
Entire Application Lifetime
```

Example:

```java
Singleton Beans
```

Treating all objects the same would be inefficient.

---

# JVM Observation

Most objects die very quickly.

Studies show:

```text
80%–95% of objects
die young
```

Examples:

- Request objects
    
- Response objects
    
- Temporary Strings
    
- Stream operations
    
- Lambda objects
    

This observation led to Generational GC.

---

# Heap Structure

```text
+--------------------------------+
|           Heap                 |
+--------------------------------+

+-------------------------------+
| Young Generation              |
+-------------------------------+

+-------------------------------+
| Old Generation                |
+-------------------------------+
```

---

# Young Generation

New objects are created here.

Contains:

```text
Eden Space

Survivor 0

Survivor 1
```

Visualization:

```text
+----------------------------------+
| Young Generation                 |
|                                  |
| +---------+ +------+ +------+    |
| | Eden    | | S0   | | S1   |    |
| +---------+ +------+ +------+    |
+----------------------------------+
```

---

# Eden Space

Every new object starts here.

```java
new Employee()
```

↓

```text
Eden
```

Think of Eden as:

> Delivery room for newborn objects.

---

# Survivor Spaces

Two survivor spaces exist:

```text
S0

S1
```

Also called:

```text
From Space

To Space
```

Objects move between them during GC.

We'll see this in detail later.

---

# Old Generation

Objects that survive many GCs get promoted.

```text
Young Generation

      |
      |
      v

Old Generation
```

---

# Real Example

Spring Boot Request:

```java
@GetMapping
public User getUser() {
   return service.findUser();
}
```

Request object:

```text
Created

Used

Destroyed
```

Usually dies inside Eden.

Never reaches Old Generation.

---

# Cache Example

```java
ConcurrentHashMap<Long, User>
```

Objects remain for hours.

Eventually move to:

```text
Old Generation
```

---

# Complete Heap Diagram

```text
+--------------------------------------------------+
|                     Heap                         |
+--------------------------------------------------+

+--------------------------------------------------+
| Young Generation                                 |
|                                                  |
| +-----------+ +--------+ +--------+             |
| |   Eden    | |   S0   | |   S1   |             |
| +-----------+ +--------+ +--------+             |
+--------------------------------------------------+

+--------------------------------------------------+
| Old Generation                                   |
+--------------------------------------------------+
```

---

# Object Lifecycle (High Level)

This is the most important diagram for future GC chapters.

```mermaid
flowchart LR

A[Eden]

--> B[Survivor]

--> C[Old Generation]

--> D[Garbage Collection]
```

---

# Real Spring Boot Example

Suppose 1000 requests hit:

```java
@GetMapping("/users")
```

For each request JVM creates:

```java
RequestDTO

ResponseDTO

ArrayList

String
```

Most of these objects:

```text
Created in Eden

Used briefly

Removed during Minor GC
```

They never reach Old Generation.

---

# Why This Design Is Brilliant

Without generations:

```text
GC scans entire heap every time
```

Very slow.

With generations:

```text
Young objects

checked frequently
```

because most garbage is there.

This dramatically improves performance.

---

# Mind Map

```text
Heap
│
├── Objects
│
├── Object Header
│
├── Instance Data
│
├── Padding
│
├── Young Generation
│   ├── Eden
│   ├── Survivor 0
│   └── Survivor 1
│
└── Old Generation
```

---

# Interview Questions

### Where are objects stored?

Usually in Heap.

---

### Where is the reference variable stored?

If local:

```text
Stack
```

If instance variable:

```text
Heap
```

---

### Why is Heap shared?

Because multiple threads may need access to the same objects.

---

### Why does JVM divide Heap into generations?

Because most objects die very quickly, so checking young objects frequently is much more efficient.

---

### What is Eden Space?

The place where every newly created object starts its life.

---

### What are Survivor Spaces?

Temporary holding areas for objects that survive garbage collection.

---

# What Comes Next?

Now we have enough knowledge to understand the first truly magical JVM topic:

# Chapter 5 — Object Lifecycle & Minor Garbage Collection

There we'll literally follow one object from:

```java
new Employee()
```

all the way through:

```text
Eden
↓
Minor GC
↓
Survivor
↓
Promotion
↓
Old Generation
↓
Collected
```

That chapter is where Garbage Collection finally starts making sense.