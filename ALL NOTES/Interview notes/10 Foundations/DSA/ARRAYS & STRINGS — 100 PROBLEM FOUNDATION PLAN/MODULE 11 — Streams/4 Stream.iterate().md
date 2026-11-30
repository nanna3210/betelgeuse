---
notion_page_id: 3f5db6aa-17a8-8156-98ba-fc7e14e8f3e3
---
`Stream.iterate()` is one of the **most powerful stream creation APIs** because it lets you create a **sequence where each element depends on the previous one**.

It is basically the **functional version of a loop**.

---

# 1️⃣ What is `Stream.iterate()`

It generates elements **by repeatedly applying a function**.

Think of it like:

```
start value → apply function → next value → apply function → next value ...
```

Example sequence:

```
1 → 2 → 3 → 4 → 5
```

---

# 2️⃣ Method Signatures

Java has **two versions**.

## Java 8 Version

```java
Stream.iterate(T seed, UnaryOperator<T> f)
```

### Parameters

|Parameter|Meaning|
|---|---|
|`seed`|Starting value|
|`UnaryOperator<T>`|Function to generate next element|

---

## Java 9 Version (Improved)

```java
Stream.iterate(T seed,
               Predicate<? super T> hasNext,
               UnaryOperator<T> next)
```

### Parameters

|Parameter|Meaning|
|---|---|
|`seed`|Starting value|
|`Predicate`|Condition to stop|
|`UnaryOperator`|Next element logic|

---

# 3️⃣ Basic Example

### Generate numbers 1 → 10

```java
Stream.iterate(1, n -> n + 1)
      .limit(10)
      .forEach(System.out::println);
```

Output

```
1
2
3
4
5
6
7
8
9
10
```

---

# 4️⃣ Visualization

```
Seed = 1

1
│
▼
1 + 1 = 2
│
▼
2 + 1 = 3
│
▼
3 + 1 = 4
│
▼
4 + 1 = 5
```

---

# 5️⃣ Java 9 Version (Better)

Now we don't need `limit()`.

```java
Stream.iterate(1, n -> n <= 10, n -> n + 1)
      .forEach(System.out::println);
```

Execution flow:

```
start = 1
check 1 <= 10 → true
generate 2
check 2 <= 10 → true
generate 3
...
```

---

# 6️⃣ Real Example — Even Numbers

```java
Stream.iterate(2, n -> n + 2)
      .limit(5)
      .forEach(System.out::println);
```

Output

```
2
4
6
8
10
```

---

# 7️⃣ Real Example — Powers of 2

```java
Stream.iterate(1, n -> n * 2)
      .limit(6)
      .forEach(System.out::println);
```

Output

```
1
2
4
8
16
32
```

---

# 8️⃣ Fibonacci Using `iterate()`

```java
Stream.iterate(new int[]{0,1},
               f -> new int[]{f[1], f[0] + f[1]})
      .limit(10)
      .map(f -> f[0])
      .forEach(System.out::println);
```

Output

```
0
1
1
2
3
5
8
13
21
34
```

---

# 9️⃣ Philosophy Behind `iterate()`

Normal loop:

```java
for(int i = 1; i <= 10; i++)
```

Stream version:

```
seed = 1
next = i + 1
```

So `iterate()` converts **imperative loops → functional pipelines**.

---

# 🔟 Internal Idea

```
Seed value
   │
   ▼
UnaryOperator (next function)
   │
   ▼
next element generated
   │
   ▼
again apply function
```

Flow:

```
seed → f(seed) → f(f(seed)) → f(f(f(seed)))
```

---

# 1️⃣1️⃣ Comparison of Stream Creation APIs

|Method|Type|Infinite|Source|
|---|---|---|---|
|`Stream.of()`|Fixed elements|❌|Provided|
|`Stream.generate()`|Supplier|✅|Random/constant|
|`Stream.iterate()`|Sequence|✅|Previous element|

---

# 1️⃣2️⃣ Real World Use Cases

### Generate IDs

```
1001
1002
1003
1004
```

```java
Stream.iterate(1001, id -> id + 1)
      .limit(4)
```

---

### Pagination logic

```
page 1
page 2
page 3
```

---

### Time sequences

```
10:00
10:05
10:10
10:15
```

---

# 1️⃣3️⃣ Interview Ready Answer

`Stream.iterate()` creates a stream where **each element is generated from the previous element using a function**.

- It takes a **seed value** and **UnaryOperator**
    
- It usually produces an **infinite stream**
    
- It is used to generate **sequences like numbers, Fibonacci, powers, etc.**
    

---

# 1️⃣4️⃣ Common & Tricky Interview Questions

### ❓ Difference between `generate()` and `iterate()`?

|generate|iterate|
|---|---|
|Uses `Supplier`|Uses `UnaryOperator`|
|Elements independent|Elements depend on previous|
|Random values|Sequences|

---

### ❓ Why is `limit()` needed?

Because `iterate()` produces **infinite streams**.

---

### ❓ Which is faster loop or iterate?

Loops are slightly faster because streams involve **lambda overhead**.

---

# 📚 Important Next Topics (To Master Streams)

You already covered:

```
Stream.of()
Stream.generate()
Stream.iterate()
```

Next **very important topics**:

1️⃣ `map()` vs `flatMap()`  
2️⃣ `filter()`  
3️⃣ `reduce()`  
4️⃣ `Collectors.groupingBy()` ⭐  
5️⃣ `Collectors.mapping()`  
6️⃣ `Collectors.partitioningBy()`

---

If you want to **truly master Java Streams**, the **next concept you must learn is `map()` vs `flatMap()`** — it is **one of the most asked stream interview questions.**