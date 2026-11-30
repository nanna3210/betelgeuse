---
notion_page_id: 3f5db6aa-17a8-81f8-94c3-d3ef953fc9f2
---
## `forEachOrdered()` in Java Streams

When working with streams, especially **parallel streams**, the order of processing can become unpredictable.  
`forEachOrdered()` ensures that **elements are processed in the encounter order of the stream source**.

---

# 1️⃣ What is `forEachOrdered()`?

**Definition**

`forEachOrdered()` is a terminal operation that performs an action for each element **while preserving the stream’s encounter order**.

```java
stream.forEachOrdered(action);
```

### Key Point

- Guarantees **order**
    
- Mainly useful in **parallel streams**
    

---

# 2️⃣ Why do we need it?

In **parallel streams**, `forEach()` may process elements **in any order** for performance reasons.

`forEachOrdered()` forces the **original order** to be respected.

---

# 3️⃣ Example — Sequential Stream

```java
List<Integer> nums = List.of(1,2,3,4,5);

nums.stream()
    .forEachOrdered(System.out::print);
```

Output

```
12345
```

Here it behaves the **same as `forEach()`** because sequential streams already maintain order.

---

# 4️⃣ Example — Parallel Stream (Important)

```java
List<Integer> nums = List.of(1,2,3,4,5);

nums.parallelStream()
    .forEach(System.out::print);
```

Possible Output

```
23154
```

Order **is not guaranteed**.

---

### Using `forEachOrdered()`

```java
nums.parallelStream()
    .forEachOrdered(System.out::print);
```

Output

```
12345
```

Now the **original order is preserved**.

---

# 5️⃣ Visual Idea

```mermaid
flowchart LR
A[List 1,2,3,4,5]

A --> B1[Thread 1]
A --> B2[Thread 2]
A --> B3[Thread 3]

B1 --> C[forEach -> random order]
B2 --> C
B3 --> C

C --> D[2 1 4 3 5]

A --> E[forEachOrdered]

E --> F[1 2 3 4 5]
```

---

# 6️⃣ Example with Strings

```java
List<String> names = List.of("A","B","C","D");

names.parallelStream()
     .forEachOrdered(System.out::print);
```

Output

```
ABCD
```

---

# 7️⃣ Real-World Example

Imagine processing **bank transactions** in order.

```java
transactions.parallelStream()
            .forEachOrdered(tx -> process(tx));
```

If order matters (like **time sequence of transactions**), use `forEachOrdered()`.

---

# 8️⃣ Performance Consideration ⚠️

|Method|Order|Performance|
|---|---|---|
|`forEach()`|Not guaranteed|Faster|
|`forEachOrdered()`|Guaranteed|Slightly slower|

Why slower?  
Because threads must **coordinate to maintain order**.

---

# 9️⃣ When Should You Use It?

Use `forEachOrdered()` when:

- Using **parallel streams**
    
- **Order matters**
    
- Example:
    
    - logs
        
    - transactions
        
    - time-series processing
        
    - ordered output
        

---

# 🔟 Example Combining Stream Operations

```java
List<Integer> nums = List.of(5,3,8,1,9);

nums.parallelStream()
    .sorted()
    .forEachOrdered(System.out::print);
```

Output

```
13589
```

---

# 🎯 Interview-Ready Answer

**What is the difference between `forEach()` and `forEachOrdered()` in Java Streams?**

|Feature|forEach()|forEachOrdered()|
|---|---|---|
|Order guarantee|❌ No|✅ Yes|
|Parallel streams|Unordered execution|Maintains encounter order|
|Performance|Faster|Slightly slower|

**Summary**

> `forEachOrdered()` ensures elements are processed in the original encounter order, especially when using parallel streams.

---

# ⚠️ Tricky Interview Question

### Does `forEachOrdered()` matter in sequential streams?

👉 No.  
Sequential streams already process elements **in order**.

---

✅ Since you're mastering **Java Streams**, the **next extremely important concept** is:

**`peek()` vs `forEach()` (many developers confuse these)**

or

**`map()` vs `flatMap()` deep interview questions**

Both appear **very often in interviews.**