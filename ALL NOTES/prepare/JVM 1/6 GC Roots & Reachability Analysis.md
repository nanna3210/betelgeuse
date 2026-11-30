---
notion_page_id: 3f5db6aa-17a8-8182-b92d-c181b78b9c9e
---
# Chapter 6 — GC Roots & Reachability Analysis

# How JVM Decides Whether An Object Is Alive Or Dead

Up to now we know:

```text
Object Created
     ↓
Eden
     ↓
Minor GC
     ↓
Survivor
     ↓
Old Generation
```

But we still don't know:

> How does JVM decide which objects survive and which objects die?

This chapter answers that question.

---

# The Most Important Question In Garbage Collection

Consider:

```java
Employee emp = new Employee();
```

Later:

```java
emp = null;
```

How does JVM know the object can be removed?

The JVM doesn't look at the variable name.

The JVM doesn't care that the variable was called:

```java
emp
```

or

```java
employee
```

or

```java
nanna
```

Instead, JVM asks:

> Can I still reach this object from somewhere important?

If the answer is:

```text
YES
```

the object survives.

If the answer is:

```text
NO
```

the object becomes garbage.

---

# The Concept Of GC Roots

Think of GC Roots as:

> Starting points from which JVM begins searching for live objects.

If an object can be reached from a GC Root, it is alive.

If it cannot be reached from any GC Root, it is garbage.

---

# Simple Visualization

```text
GC Root
   |
   |
   v

Employee Object
```

The object is reachable.

Therefore:

```text
Alive
```

---

# Reachability Analysis

This is the algorithm modern JVMs use.

Visualization:

```mermaid
flowchart TD

Root[GC Root]

Root --> A[Employee]

A --> B[Address]

B --> C[City]
```

JVM starts from:

```text
GC Root
```

and follows references.

Everything it can reach survives.

---

# Real Example

```java
Employee employee = new Employee();

Address address = new Address();

employee.setAddress(address);
```

Memory:

```text
GC Root
   |
   v

Employee
   |
   v

Address
```

During GC:

1. JVM finds Employee.
    
2. Employee references Address.
    
3. Address is also marked alive.
    

Result:

```text
Employee -> Alive

Address -> Alive
```

---

# What Happens If Root Disappears?

```java
employee = null;
```

Now:

```text
Employee ----> Address
```

but no GC Root points to Employee.

Visualization:

```text
GC Root


Employee ----> Address
```

Nothing connects them to the application anymore.

Result:

```text
Employee -> Garbage

Address -> Garbage
```

Both objects can be removed.

---

# Important Observation

Many developers think:

```text
Address is referenced by Employee
```

therefore:

```text
Address is alive
```

Wrong.

The question is NOT:

> Does another object reference it?

The question is:

> Can the JVM reach it from a GC Root?

---

# Real-Life Analogy

Imagine a city.

GC Root is the main highway.

```text
Highway
   |
   v

City A
   |
   v

City B
```

If the highway exists:

```text
Reachable
```

Now destroy the highway:

```text
City A -> City B
```

The cities still point to each other.

But nobody can get there anymore.

They become abandoned.

That's exactly how JVM thinks.

---

# What Are Actual GC Roots?

The JVM uses several kinds of GC Roots.

The important ones are:

### 1. Local Variables In Stack Frames

Example:

```java
public void test() {

    Employee emp = new Employee();
}
```

Memory:

```text
Stack Frame
    |
    v

Employee
```

The local variable:

```java
emp
```

acts as a GC Root.

---

# Visualization

```text
main()

Stack Frame

emp
 |
 v

Employee Object
```

As long as the method is running:

```text
Alive
```

---

# When Method Ends

```java
public void test() {

    Employee emp = new Employee();

}
```

After method returns:

```text
Stack Frame Destroyed
```

Visualization:

```text
Employee Object
```

No root remains.

Result:

```text
Eligible For GC
```

---

# 2. Static Variables

Example:

```java
public class Cache {

    static Employee employee =
            new Employee();
}
```

Memory:

```text
Static Variable
      |
      v

Employee
```

Static references are GC Roots.

---

# Why Static Leaks Happen

Consider:

```java
static List<Employee> cache =
          new ArrayList<>();
```

Now:

```java
cache.add(employee1);
cache.add(employee2);
cache.add(employee3);
```

Visualization:

```text
GC Root (Static List)
          |
          v

ArrayList
   |
   +--> Employee1
   |
   +--> Employee2
   |
   +--> Employee3
```

These objects remain alive forever unless removed.

This is one of the most common memory leak causes.

---

# 3. Active Threads

Suppose:

```java
Thread t = new Thread();
```

Running thread:

```text
GC Root
```

Objects referenced by that thread remain alive.

---

# Example

```java
Runnable task = new MyTask();
```

Memory:

```text
Thread
   |
   v

MyTask Object
```

The task survives because the thread references it.

---

# 4. JNI References

When Java interacts with C/C++ code:

```java
native void process();
```

Native code can hold references.

These references become GC Roots.

---

# Most Common GC Root

In day-to-day Spring Boot applications:

```text
Local Variables
Static Variables
Running Threads
```

are the roots you'll encounter most.

---

# Mark Phase Of Garbage Collection

When GC starts:

Step 1:

```text
Find All GC Roots
```

Step 2:

```text
Traverse References
```

Step 3:

```text
Mark Reachable Objects
```

Visualization:

```mermaid
flowchart TD

Root --> A

A --> B

A --> C

B --> D

C --> E
```

All marked:

```text
A
B
C
D
E
```

---

# Unreachable Objects

Visualization:

```text
GC Root
   |
   v

A ---> B


X ---> Y
```

JVM marks:

```text
A
B
```

But cannot reach:

```text
X
Y
```

Result:

```text
X,Y => Garbage
```

---

# Circular References

This is a famous interview question.

---

## Example

```java
class Employee {

    Department department;
}

class Department {

    Employee employee;
}
```

---

Memory:

```text
Employee
    |
    v

Department

    ^
    |
    |
Employee
```

They reference each other.

---

# Common Beginner Mistake

Many people think:

```text
Employee references Department

Department references Employee
```

Therefore:

```text
Never collected
```

Wrong.

---

# Scenario

```java
employee = null;
department = null;
```

Memory:

```text
Employee <----> Department
```

But:

```text
No GC Root
```

Visualization:

```text
GC Root



Employee <----> Department
```

Neither object is reachable.

Result:

```text
Both Removed
```

---

# Why Java Doesn't Use Reference Counting

Reference Counting works like:

```text
Object

Reference Count = 2
```

When count becomes:

```text
0
```

delete object.

---

# Problem

```text
Employee <----> Department
```

Both have reference count:

```text
1
```

forever.

Reference Counting would fail.

Memory leak.

---

# Reachability Analysis Solves This

JVM asks:

> Can I reach these objects from a GC Root?

Answer:

```text
No
```

Remove both.

This is why Java uses Reachability Analysis instead of Reference Counting.

---

# Spring Boot Example

Suppose:

```java
@GetMapping
public User getUser() {

    User user =
        repository.findById(1L);

    return user;
}
```

During execution:

```text
Stack Frame
    |
    v

User Object
```

The object is reachable.

---

Method finishes:

```text
Stack Frame Removed
```

If no other references exist:

```text
User Object
```

becomes garbage.

---

# Complete GC Decision Flow

```mermaid
flowchart TD

A[GC Starts]

--> B[Find GC Roots]

--> C[Traverse References]

--> D[Mark Reachable Objects]

--> E[Unreachable Objects]

--> F[Eligible For Collection]
```

---

# Mind Map

```text
GC Roots
│
├── Local Variables
├── Static Variables
├── Active Threads
├── JNI References
│
└── Reachability Analysis
     │
     ├── Reachable = Alive
     └── Unreachable = Garbage
```

---

# Interview Questions

### What is a GC Root?

A GC Root is a starting point used by the JVM to discover live objects.

Examples:

- Local variables in stack frames
    
- Static variables
    
- Running threads
    
- JNI references
    

---

### How does JVM determine whether an object is alive?

Using Reachability Analysis.

If an object can be reached from a GC Root, it survives.

---

### Why doesn't Java use Reference Counting?

Because circular references would never be collected.

---

### Can circular references be garbage collected?

Yes.

If they are not reachable from any GC Root, JVM removes them.

---

### Does `obj = null` immediately remove an object?

No.

It only removes one reference.

The object becomes eligible for GC if no reachable path from any GC Root remains.

---

# What Comes Next?

Now that you know **how JVM identifies garbage**, we can study the actual garbage collection algorithms:

# Chapter 7 — Garbage Collection Algorithms

We'll learn:

- Mark-Sweep
    
- Mark-Compact
    
- Copying Algorithm
    
- Generational Collection
    
- Why fragmentation happens
    
- Why Survivor Spaces exist
    
- How modern GCs are built from these algorithms
    

This chapter is where you'll finally understand the engineering behind G1, ZGC, and Shenandoah.