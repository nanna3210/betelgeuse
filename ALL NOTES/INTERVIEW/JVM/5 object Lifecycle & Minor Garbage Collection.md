---
notion_page_id: 3f5db6aa-17a8-81a0-b74b-f5d993b3ddf9
---
Excellent. Now we're entering the chapter where most developers finally understand **why Young Generation, Eden, Survivor Spaces, and Old Generation exist.**

---

# Chapter 5 — Object Lifecycle & Minor Garbage Collection

## The Story of One Object

Instead of memorizing GC terminology, we'll follow a single object through its entire life.

Consider:

```java
Employee emp = new Employee();
```

The question is:

> Where is this object born?
> 
> Where does it move?
> 
> When does GC run?
> 
> When does it die?

---

# Big Picture

Every object follows roughly this journey:

```mermaid
flowchart LR

A[Eden]
--> B[Minor GC]

B --> C[Survivor Space]

C --> D[Old Generation]

D --> E[Major GC]

E --> F[Removed]
```

---

# Why JVM Doesn't Put New Objects Directly Into Old Generation

Imagine your Spring Boot application receives:

```text
1000 Requests Per Second
```

Each request creates:

```java
RequestDTO
ResponseDTO
ArrayList
String
```

Most of these objects live for only a few milliseconds.

Example:

```java
@GetMapping("/users")
public UserResponse getUsers() {

    UserResponse response =
            service.getUsers();

    return response;
}
```

Once the response is sent:

```text
Request Object → Dead

Response Object → Dead

Temporary Lists → Dead
```

Why store such short-lived objects in Old Generation?

That would make GC expensive.

Therefore JVM created:

```text
Young Generation
```

for newborn objects.

---

# Heap Layout

```text
+------------------------------------------------------+
|                      HEAP                            |
+------------------------------------------------------+

+------------------------------------------------------+
| Young Generation                                     |
|                                                      |
| +-----------+ +----------+ +----------+             |
| |   Eden    | |    S0    | |    S1    |             |
| +-----------+ +----------+ +----------+             |
+------------------------------------------------------+

+------------------------------------------------------+
| Old Generation                                       |
+------------------------------------------------------+
```

---

# Stage 1 — Object Birth

Suppose:

```java
Employee e1 = new Employee();
Employee e2 = new Employee();
Employee e3 = new Employee();
Employee e4 = new Employee();
```

All new objects enter:

```text
Eden Space
```

Visualization:

```text
Eden

+----+----+----+----+
| e1 | e2 | e3 | e4 |
+----+----+----+----+
```

---

# Why Is It Called Eden?

Think:

```text
Eden = Maternity Ward
```

Every object starts life here.

---

# Stage 2 — Eden Becomes Full

More requests arrive.

More objects get created.

```text
Eden

+----+----+----+----+
| e1 | e2 | e3 | e4 |
+----+----+----+----+

FULL
```

JVM needs space.

What does it do?

---

# First Minor GC

The JVM triggers:

```text
Minor Garbage Collection
```

A Minor GC only works on:

```text
Young Generation
```

It does NOT clean Old Generation.

This is important.

---

# What Does Minor GC Actually Check?

The JVM asks:

> Is anyone still using this object?

Let's assume:

```java
Employee e1 = new Employee();
Employee e2 = new Employee();
Employee e3 = new Employee();
Employee e4 = new Employee();

e2 = null;
e4 = null;
```

Memory:

```text
Eden

+----+----+----+----+
| e1 | e2 | e3 | e4 |
+----+----+----+----+
```

---

At GC time:

```text
e1 -> Alive

e2 -> Dead

e3 -> Alive

e4 -> Dead
```

---

# After Minor GC

Dead objects disappear.

Surviving objects move.

```text
Before GC

Eden

+----+----+----+----+
| e1 | e2 | e3 | e4 |
+----+----+----+----+
```

↓

```text
After GC

S0

+----+----+
| e1 | e3 |
+----+----+
```

Eden becomes empty.

---

# First Important Rule

A surviving object does NOT remain in Eden.

It gets copied to a Survivor Space.

Why?

Because JVM wants to separate:

```text
Objects likely to die

from

Objects proving they can survive
```

---

# Survivor Spaces

There are two Survivor Spaces:

```text
S0
S1
```

Also known as:

```text
From Space
To Space
```

Objects keep moving between them.

---

# Object Age

Every object contains:

```text
Age Counter
```

stored in its header.

Initially:

```text
Age = 0
```

After surviving one GC:

```text
Age = 1
```

After another GC:

```text
Age = 2
```

and so on.

---

# Second Minor GC

More objects arrive.

```text
Eden

n1 n2 n3 n4
```

Existing survivors:

```text
S0

e1 e3
```

Now JVM performs another Minor GC.

Suppose:

```text
e1 alive
e3 alive

n1 alive
n2 dead
n3 alive
n4 dead
```

---

# Object Movement

Before GC:

```text
Eden

n1 n2 n3 n4

S0

e1 e3
```

After GC:

```text
S1

e1(age=2)

e3(age=2)

n1(age=1)

n3(age=1)
```

Notice:

```text
S0 -> S1
```

Objects moved.

---

# Why Two Survivor Spaces?

Many developers ask:

> Why not just one Survivor Space?

Because JVM uses a Copying Algorithm.

Imagine:

```text
S0

e1
e2
e3
```

After GC:

```text
Copy live objects

from S0

to S1
```

Now S0 becomes completely empty.

This eliminates memory fragmentation.

---

# Visualization

```mermaid
flowchart LR

Eden --> S0

S0 --> S1

S1 --> S0

S0 --> OldGen

S1 --> OldGen
```

---

# Promotion To Old Generation

An object that survives many GCs becomes:

```text
Long-Lived
```

The JVM says:

> This object clearly isn't temporary.

Move it to:

```text
Old Generation
```

---

Example:

```text
Age = 1

Age = 2

Age = 3

Age = 4

Age = 5

...

Age = 15
```

Eventually:

```text
Promoted To Old Generation
```

---

# Full Lifecycle Example

```text
Step 1

Eden

+------+
| User |
+------+
```

↓

```text
Minor GC
```

↓

```text
S0

Age=1
```

↓

```text
Minor GC
```

↓

```text
S1

Age=2
```

↓

```text
Minor GC
```

↓

```text
S0

Age=3
```

↓

```text
Promotion
```

↓

```text
Old Generation
```

---

# Real Spring Boot Example

Suppose your application has:

```java
ConcurrentHashMap<Long, User> cache;
```

Objects inside the cache may stay alive for hours.

Lifecycle:

```text
Eden

↓

S0

↓

S1

↓

S0

↓

S1

↓

Old Generation
```

Eventually:

```text
Old Generation
```

contains the cached object.

---

# What Usually Dies In Eden?

Most Spring Boot request-related objects:

```java
RequestDTO

ResponseDTO

StringBuilder

ArrayList

Stream Objects

Lambda Objects
```

Lifecycle:

```text
Created

Used

Dead
```

before even reaching Survivor Space.

---

# Generational Hypothesis

The entire JVM GC design is based on one observation:

> Most objects die young.

Think about:

```java
String temp = user.getName();
```

or

```java
new ArrayList<>();
```

inside a method.

Most of these objects disappear almost immediately.

---

# Why Minor GC Is Fast

Imagine:

```text
Heap = 8 GB
```

Old Generation:

```text
7 GB
```

Young Generation:

```text
1 GB
```

Instead of scanning:

```text
8 GB
```

every time,

Minor GC scans only:

```text
Young Generation
```

This is why it's much faster.

---

# Real Interview Question

### What happens during Minor GC?

A good answer:

> Minor GC runs in the Young Generation. Dead objects in Eden are removed, surviving objects are copied to Survivor Spaces, their age increases, and long-lived objects may eventually be promoted to the Old Generation.

---

# Mind Map

```text
Object Lifecycle
│
├── Eden
│
├── Minor GC
│
├── Survivor S0
│
├── Survivor S1
│
├── Object Age
│
├── Promotion
│
└── Old Generation
```

---

# Common Mistakes

### Mistake 1

Thinking GC removes objects immediately after:

```java
obj = null;
```

Wrong.

The object becomes **eligible** for GC.

Removal happens only when GC runs.

---

### Mistake 2

Thinking all objects go directly to Old Generation.

Wrong.

Almost all objects start in Eden.

---

### Mistake 3

Thinking Minor GC scans the entire Heap.

Wrong.

Minor GC primarily works on the Young Generation.

---

# What Comes Next?

Next is the chapter that makes Garbage Collection truly click:

# Chapter 6 — GC Roots & Reachability Analysis

We'll answer the most important GC question:

> How does the JVM know whether an object is alive or dead?

We'll learn:

- GC Roots
    
- Reachability Analysis
    
- Reference Graphs
    
- Why `obj = null` matters
    
- Circular References
    
- Why Java doesn't use Reference Counting
    

After that, you'll understand the actual decision-making process behind garbage collection.