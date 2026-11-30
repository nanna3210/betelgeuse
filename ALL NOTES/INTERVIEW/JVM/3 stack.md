
I
**Metaspace (introduced in Java 8) replaced PermGen and stores class metadata such as class definitions, method information, field details, annotations, and class loader data.**

Or even simpler:

✅

**Before Java 8, class metadata was stored in PermGen. Starting from Java 8, PermGen was removed and replaced by Metaspace because it manages memory more efficiently and can grow dynamically.**

This style tells you:

- What it is
    
- Why it exists
    
- What problem it solved
    

without unnecessary line breaks.

For the remaining JVM course, I'll use:

- Paragraph explanations
    
- Diagrams
    
- Memory visualizations
    
- Real examples
    
- Mermaid diagrams
    
- Interview notes
    

instead of fragmented sentences.

---

# Chapter 3 — Java Stack Deep Dive

Most developers know:

> "Methods are stored in Stack"

This statement is actually wrong.

Let's understand what really happens.

---

# Learning Objectives

After this chapter you will understand:

- What is a Stack Frame?
    
- What is stored inside a Stack Frame?
    
- Local Variable Table
    
- Operand Stack
    
- Return Information
    
- Method Invocation Lifecycle
    
- Why local variables are thread-safe
    
- Why recursion causes StackOverflowError
    
- How JVM executes method calls
    

---

# Real Example

Consider:

```java
public class StackDemo {

    public static void main(String[] args) {

        int x = 10;

        methodA();
    }

    static void methodA() {

        int y = 20;

        methodB();
    }

    static void methodB() {

        int z = 30;
    }
}
```

Most developers imagine:

```text
Stack
 |
 +-- main()
 +-- methodA()
 +-- methodB()
```

That's incomplete.

The JVM actually creates **Stack Frames**.

---

# What Is A Stack Frame?

Whenever a method is called, JVM creates a small memory block called a **Stack Frame**.

Think of it as:

> A temporary workspace for executing one method.

Every method gets its own frame.

---

# Method Call Flow

```mermaid
sequenceDiagram

participant Main
participant MethodA
participant MethodB

Main->>MethodA: Call
MethodA->>MethodB: Call

MethodB-->>MethodA: Return
MethodA-->>Main: Return
```

---

# Stack Growth

When `main()` starts:

```text
Stack

+----------------+
| main() Frame   |
+----------------+
```

When `methodA()` is called:

```text
Stack

+----------------+
| methodA()      |
+----------------+
| main()         |
+----------------+
```

When `methodB()` is called:

```text
Stack

+----------------+
| methodB()      |
+----------------+
| methodA()      |
+----------------+
| main()         |
+----------------+
```

---

# What Happens When methodB Finishes?

The frame is removed immediately.

```text
Stack

+----------------+
| methodA()      |
+----------------+
| main()         |
+----------------+
```

When `methodA()` finishes:

```text
Stack

+----------------+
| main()         |
+----------------+
```

When `main()` finishes:

```text
Stack Empty
```

---

# Important Observation

Notice something.

The JVM never runs Garbage Collection here.

Why?

Because Stack Memory uses:

```text
LIFO
(Last In First Out)
```

When a method completes, its frame is removed automatically.

This makes Stack extremely fast.

---

# What's Inside A Stack Frame?

Every frame contains three major sections:

```text
+--------------------------------+
| Local Variable Table           |
+--------------------------------+
| Operand Stack                  |
+--------------------------------+
| Return Information             |
+--------------------------------+
```

Let's understand each one.

---

# 1. Local Variable Table

Stores:

- Method parameters
    
- Local variables
    
- Object references
    

Example:

```java
public void calculate() {

    int age = 25;

    String name = "Nanna";
}
```

The frame may look like:

```text
Local Variable Table

Slot 0 -> this

Slot 1 -> age = 25

Slot 2 -> reference to "Nanna"
```

---

# Why "Slot"?

JVM doesn't think like humans.

We see:

```java
int age = 25;
```

JVM sees:

```text
Store value 25 in Slot 1
```

Everything is stored in numbered slots.

---

# Example With Parameters

```java
public int add(int a, int b) {

    int result = a + b;

    return result;
}
```

Frame:

```text
Local Variable Table

Slot 0 -> this

Slot 1 -> a

Slot 2 -> b

Slot 3 -> result
```

---

# 2. Operand Stack

This is the part most developers never learn.

The JVM is a **stack-based machine**.

It performs calculations using the Operand Stack.

---

Example:

```java
int c = 10 + 20;
```

We humans see:

```text
10 + 20
```

The JVM performs:

```text
Push 10

Push 20

Add

Store Result
```

---

# Visualization

Before Addition:

```text
Operand Stack

+------+
| 20   |
+------+
| 10   |
+------+
```

---

Execute ADD

```text
20 popped

10 popped

Result 30 pushed
```

---

After Addition:

```text
Operand Stack

+------+
| 30   |
+------+
```

---

# Real Bytecode

For:

```java
int c = 10 + 20;
```

JVM generates instructions similar to:

```text
bipush 10

bipush 20

iadd

istore
```

Meaning:

```text
Push 10

Push 20

Add Integers

Store Result
```

---

# 3. Return Information

Suppose:

```java
main()
   |
   v
methodA()
```

When `methodA()` finishes, JVM must know:

> Where should execution continue?

The return section stores this information.

---

Visualization

```text
main()

Line 20:
methodA();

Line 21:
System.out.println("Done");
```

When JVM enters `methodA()`, it remembers:

```text
Return To:

main()
Line 21
```

---

# Complete Frame Example

```java
public int add(int a, int b) {

    int result = a + b;

    return result;
}
```

Frame:

```text
+--------------------------------+
| Local Variables                |
|--------------------------------|
| a = 10                         |
| b = 20                         |
| result = 30                    |
+--------------------------------+

| Operand Stack                  |
|--------------------------------|
| 30                             |
+--------------------------------+

| Return Address                 |
|--------------------------------|
| main() line 15                 |
+--------------------------------+
```

---

# Why Local Variables Are Thread Safe

Interviewers love this question.

Suppose:

```java
public void process() {

    int count = 0;
}
```

1000 users call this method.

Do they share the same `count`?

No.

Because every thread has:

```text
Its Own Stack
```

And every method call creates:

```text
Its Own Stack Frame
```

Therefore:

```text
Thread 1 -> count = 0

Thread 2 -> count = 0

Thread 3 -> count = 0
```

No sharing.

No race condition.

---

# Then What Causes Race Conditions?

Not Stack.

Race conditions happen when threads share Heap objects.

Example:

```java
private int counter = 0;
```

inside a singleton Spring bean.

Now multiple threads update the same Heap object.

That is where synchronization becomes necessary.

---

# Recursion And StackOverflowError

Consider:

```java
public void test() {

    test();
}
```

What happens?

Frame 1:

```text
test()
```

calls

Frame 2:

```text
test()
```

calls

Frame 3:

```text
test()
```

calls

Frame 4:

```text
test()
```

continues forever.

---

Visualization

```text
+----------------+
| test()         |
+----------------+
| test()         |
+----------------+
| test()         |
+----------------+
| test()         |
+----------------+
| test()         |
+----------------+
| test()         |
+----------------+
```

Eventually:

```text
Stack Memory Full
```

Result:

```java
StackOverflowError
```

---

# Mind Map

```text
Java Stack
│
├── Stack Frames
│
├── Local Variable Table
│
├── Operand Stack
│
├── Return Address
│
├── Method Calls
│
├── Method Returns
│
└── StackOverflowError
```

---

# Interview Questions

### What is stored in Stack?

Not objects.

Stack stores:

- Stack Frames
    
- Local Variables
    
- Method Parameters
    
- Object References
    

The actual objects usually live in Heap.

---
![Employee object shared heap with different stack values](https://copilot.microsoft.com/th/id/BCO.d6959a17-a5ca-40cf-b24b-633c0948fe17.png?h=384)

![Employee object shared heap with different stack values](https://copilot.microsoft.com/th/id/BCO.d6959a17-a5ca-40cf-b24b-633c0948fe17.png)

Here’s the image showing how **different stacks** can hold **references** to the same **Employee object** in the heap — yet each stack’s local variable may temporarily hold **different field values** due to thread‑local copies or unsynchronized updates.

Imagine this scenario:

- The **heap** contains one shared `Employee` object: `{ id: 100, name: "Shared Data", dept: "HR" }`.
    
- Each **thread stack** has a local variable `empRef` pointing to that same object.
    
- But inside each stack frame, the thread might cache or modify its own **local copy** of fields (like `emp.name`) before synchronization.
    

So you’ll see:

- Thread 1: `emp.name = "John"`
    
- Thread 2: `emp.name = "Alice"`
    
- Thread 3: `emp.name = "Bob"`
    
- Thread 4: `emp.name = "Mary"`
    

All four arrows still point to the same heap object — the shared memory region — but their **views** differ because of timing or isolation in local variables.

This is how **shared heap + per‑thread stack** coexist: stacks hold **references**, not the actual object. Would you like me to show a **code example** next, illustrating this with Java threads and the shared `Employee` instance? You could explore shared_object_in_heap or thread_local_variables to go deeper.

### Why is Stack faster than Heap?

Because Stack uses:

```text
Push
Pop
```

operations only.

No Garbage Collection is needed.

---

### Why are local variables thread-safe?

Because each thread owns its own Stack and Stack Frames.

---

### What causes StackOverflowError?

Too many Stack Frames, usually due to infinite recursion or extremely deep recursion.

---

# Next Chapter

**Chapter 4 — Heap Memory Deep Dive**

This is where JVM becomes really interesting.

We'll learn:

- Where objects actually live
    
- References vs Objects
    
- Object Headers
    
- Heap Layout
    
- Young Generation
    
- Old Generation
    
- Eden Space
    
- Survivor Spaces
    
- Object Creation Lifecycle
    

This chapter is the foundation for Garbage Collection.