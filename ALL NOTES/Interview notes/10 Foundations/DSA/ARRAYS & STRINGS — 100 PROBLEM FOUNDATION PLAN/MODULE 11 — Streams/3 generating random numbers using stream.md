---
notion_page_id: 3f5db6aa-17a8-8110-b0b6-d0176e1a7cb4
---
Your code:

```java
Stream.generate(Math::random)
      .mapToInt(x -> x.intValue() * 100)
      .limit(10)
      .forEach(System.out::println);
```

prints **all zeros** because of **how `Double.intValue()` works**.

---

# 🔎 Step-by-Step What Happens

## 1️⃣ `Math.random()`

`Math.random()` returns a **double between 0.0 and 1.0**

Example values:

```
0.12
0.89
0.45
0.003
```

So the stream becomes:

```
Stream<Double>
```

---

## 2️⃣ `x.intValue()`

`Double.intValue()` **removes the decimal part**.

```
0.12  → 0
0.89  → 0
0.45  → 0
0.003 → 0
```

Because **all numbers are < 1**, they all become:

```
0
```

---

## 3️⃣ `x.intValue() * 100`

Now you multiply:

```
0 * 100 = 0
```

So the result is always:

```
0
0
0
0
```

---

# 📊 Visualization

```
Math.random()
     │
     ▼
0.34   0.78   0.11   0.92
     │
     ▼
intValue()
     │
     ▼
0      0      0      0
     │
     ▼
*100
     │
     ▼
0      0      0      0
```

---

# ✅ Correct Way

Multiply **before converting to int**.

```java
Stream.generate(Math::random)
      .mapToInt(x -> (int)(x * 100))
      .limit(10)
      .forEach(System.out::println);
```

Example output:

```
12
87
34
56
9
78
```

---

# ⚡ Even Better (Cleaner Stream API)

Use `map` first:

```java
Stream.generate(Math::random)
      .map(x -> (int)(x * 100))
      .limit(10)
      .forEach(System.out::println);
```

---

# 🚀 Best Approach in Java Streams

Instead of `Stream.generate`, use **`Random` stream APIs**:

```java
new Random()
      .ints(10, 0, 100)
      .forEach(System.out::println);
```

Cleaner and faster.

---

# 🎯 Key Concept (Important)

### Casting vs Conversion

|Expression|Result|
|---|---|
|`x.intValue()`|Converts **0.89 → 0**|
|`(int)(x * 100)`|Converts **0.89 → 89**|



In the method `new Random().ints(10, 0, 100)`, the three numbers define the **size**, the **minimum value**, and the **maximum value** of the stream.

Here is the exact breakdown:

### 1. `10` (streamSize)

This tells Java **how many** numbers to generate.

- In your case, it will produce exactly **10 random integers**.
    
- If you leave this out (e.g., `new Random().ints(0, 100)`), Java will create an **infinite** stream of numbers.
    

### 2. `0` (randomNumberOrigin)

This is the **Inclusive Lower Bound**.

- It is the smallest possible number that can be generated.
    
- The stream **can** include the number `0`.
    

### 3. `100` (randomNumberBound)

This is the **Exclusive Upper Bound**.

- It is the limit of the range.
    
- The stream will **never** include the number `100`. The highest possible number you will see is `99`.