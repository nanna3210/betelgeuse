---
notion_page_id: 3f5db6aa-17a8-81c0-9e02-cda83882a158
---
`Stream.of()` and `Stream.generate()` are **two different ways to create a Stream in Java**.  
The main difference is **where the elements come from**.

|Method|Type of Stream|Source of Elements|Finite / Infinite|
|---|---|---|---|
|`Stream.of()`|Fixed elements|You provide elements directly|Usually **finite**|
|`Stream.generate()`|Generated elements|Uses a **Supplier function**|**Infinite stream**|

---

# 1️⃣ `Stream.of()`

## What it is

Creates a **stream from given values**.

## Method Signature

```java
static <T> Stream<T> of(T... values)
```

### Parameters

- `T... values` → **Varargs (variable arguments)**
    
- You can pass **one or many elements**
    

---

## Example

```java
Stream<Integer> stream = Stream.of(10, 20, 30, 40);
stream.forEach(System.out::println);
```

### Output

```
10
20
30
40
```

---

## Real Example

```java
Stream<String> names = Stream.of("Nanna", "Ravi", "Ankit");

names
.map(String::toUpperCase)
.forEach(System.out::println);
```

Output

```
NANNA
RAVI
ANKIT
```

---

## Internally Concept

```
Elements given directly
        │
        ▼
Stream.of(10,20,30)
        │
        ▼
   Stream created
        │
        ▼
Processing operations
```

---

# 2️⃣ `Stream.generate()`

## What it is

Creates a stream where **elements are produced dynamically** by a **Supplier**.

## Method Signature

```java
static <T> Stream<T> generate(Supplier<T> s)
```

### Parameter

- `Supplier<T>` → a function that **returns a value each time it's called**
    

Example supplier

```java
() -> Math.random()
```

---

## Example

```java
Stream<Double> randomNumbers = Stream.generate(Math::random);

randomNumbers
.limit(5)
.forEach(System.out::println);
```

### Output

```
0.45
0.21
0.87
0.13
0.56
```

---

## Why `limit()` is needed

Because **generate() creates infinite streams**.

```
Supplier
   │
   ▼
generate()
   │
   ▼
value
value
value
value
value
∞
```

So we usually use:

```java
.limit(n)
```

---

# Example with constant value

```java
Stream.generate(() -> "Hello")
      .limit(3)
      .forEach(System.out::println);
```

Output

```
Hello
Hello
Hello
```

---

# 3️⃣ Internal Idea (Important Concept)

### `Stream.of()`

```
User gives elements
        │
        ▼
Stream.of(1,2,3)
        │
        ▼
Finite Stream
```

---

### `Stream.generate()`

```
Supplier function
        │
        ▼
generate()
        │
        ▼
Keeps generating values
        │
        ▼
Infinite Stream
```

---

# 4️⃣ Side by Side Comparison

|Feature|Stream.of()|Stream.generate()|
|---|---|---|
|Stream type|Finite|Infinite|
|Parameter|Values (`T...`)|`Supplier<T>`|
|Data source|Provided elements|Generated dynamically|
|Common usage|Lists, arrays|Random numbers, constant streams|
|Needs `limit()`|No|Yes (usually)|

---

# 5️⃣ Real Use Case

## Case 1 — Fixed Data

```java
Stream.of(1,2,3,4,5)
      .filter(n -> n % 2 == 0)
      .forEach(System.out::println);
```

---

## Case 2 — Random Data

```java
Stream.generate(() -> new Random().nextInt(100))
      .limit(5)
      .forEach(System.out::println);
```

---

# 6️⃣ Important Related Methods

You should also know these when mastering **Stream creation**:

|Method|Description|
|---|---|
|`Stream.of()`|From values|
|`Arrays.stream()`|From array|
|`Collection.stream()`|From collection|
|`Stream.generate()`|Infinite supplier|
|`Stream.iterate()`|Infinite sequence|
|`Stream.builder()`|Build manually|

---

# 7️⃣ Interview Ready Answer

**Difference between `Stream.of()` and `Stream.generate()`**

- `Stream.of()` creates a **finite stream from given elements** using **varargs**.
    
- `Stream.generate()` creates an **infinite stream using a Supplier function**, where elements are produced dynamically.
    
- `Stream.generate()` usually requires `limit()` to avoid infinite processing.
    

---

# 8️⃣ Tricky Interview Question

### ❓ What happens if you do this?

```java
Stream.generate(Math::random)
      .forEach(System.out::println);
```

Answer:

⚠️ **Infinite loop** — program will keep printing values forever.

---

# 9️⃣ When mastering Streams you should also learn

Next **important stream creation APIs**:

1. `Stream.iterate()` ⭐
    
2. `IntStream.range()`
    
3. `Arrays.stream()`
    
4. `Collection.stream()`
    
5. `Stream.builder()`
    

---

If you want, next I can explain **`Stream.iterate()`** —  
it is **one of the most important and tricky stream APIs**, and many developers misunderstand it.