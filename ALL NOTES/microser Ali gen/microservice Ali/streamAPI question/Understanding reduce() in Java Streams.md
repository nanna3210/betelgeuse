---
notion_page_id: 3f5db6aa-17a8-813a-afed-ede45fb54704
---
# Understanding `reduce()` in Java Streams

The `reduce()` operation is a **terminal operation** that combines elements of a stream into a **single result** by repeatedly applying a binary operation.

---

## What is Reduction?

Reduction is the process of taking a stream of elements and **boiling them down** to a single value.

```java
// Stream of numbers
[1, 2, 3, 4, 5]

// Reduction operation (sum)
1 + 2 + 3 + 4 + 5 = 15

// Single result
15
```

---

## Three Variants of `reduce()`

### 1. **Basic Reduce with Identity**
```java
T reduce(T identity, BinaryOperator<T> accumulator)
```

- **Identity**: Initial value (also used for empty streams)
- **Accumulator**: Function combining two values

```java
int sum = Stream.of(1, 2, 3, 4, 5)
    .reduce(0, (a, b) -> a + b);
// Result: 15

// With method reference
int sum = Stream.of(1, 2, 3, 4, 5)
    .reduce(0, Integer::sum);
// Result: 15
```

### 2. **Reduce Without Identity**
```java
Optional<T> reduce(BinaryOperator<T> accumulator)
```

- Returns `Optional` (stream might be empty)
- No default value

```java
Optional<Integer> sum = Stream.of(1, 2, 3, 4, 5)
    .reduce((a, b) -> a + b);
// Result: Optional[15]

Optional<Integer> empty = Stream.empty()
    .reduce((a, b) -> a + b);
// Result: Optional.empty
```

### 3. **Reduce with Different Type (Parallel-Friendly)**
```java
<U> U reduce(U identity, 
             BiFunction<U, T, U> accumulator, 
             BinaryOperator<U> combiner)
```

- Used for parallel streams
- **Identity**: Initial value (different type)
- **Accumulator**: Combines identity with element
- **Combiner**: Combines two intermediate results

```java
// Convert numbers to concatenated string
String result = Stream.of(1, 2, 3, 4, 5)
    .reduce(
        "",                              // Identity (String)
        (str, num) -> str + num,         // Accumulator
        (str1, str2) -> str1 + str2      // Combiner
    );
// Result: "12345"
```

---

## How `reduce()` Works

### Step-by-Step (Sequential)

```java
Stream.of(1, 2, 3, 4, 5)
    .reduce(0, (a, b) -> a + b);

// Steps:
// Step 1: 0 + 1 = 1
// Step 2: 1 + 2 = 3
// Step 3: 3 + 3 = 6
// Step 4: 6 + 4 = 10
// Step 5: 10 + 5 = 15
// Result: 15
```

### Step-by-Step (Parallel)

```java
// Parallel reduction with combiner
Stream.of(1, 2, 3, 4, 5)
    .parallel()
    .reduce(
        0,
        (a, b) -> a + b,    // Accumulator
        (c, d) -> c + d     // Combiner
    );

// Parallel processing:
// Thread 1: 1 + 2 = 3
// Thread 2: 3 + 4 = 7
// Thread 3: 5 (alone)
// Combiner: 3 + 7 = 10
// Combiner: 10 + 5 = 15
```

---

## Common Use Cases

### 1. **Sum of Numbers**

```java
// Sum with identity
int sum = Stream.of(10, 20, 30, 40, 50)
    .reduce(0, Integer::sum);
// Result: 150

// Sum without identity
Optional<Integer> sumOpt = Stream.of(10, 20, 30, 40, 50)
    .reduce(Integer::sum);
// Result: Optional[150]
```

### 2. **Product of Numbers**

```java
int product = Stream.of(1, 2, 3, 4, 5)
    .reduce(1, (a, b) -> a * b);
// Result: 120

// With method reference
int product = Stream.of(1, 2, 3, 4, 5)
    .reduce(1, Math::multiplyExact);
// Result: 120
```

### 3. **Maximum/Minimum**

```java
// Max using reduce
Optional<Integer> max = Stream.of(5, 3, 8, 1, 9, 2)
    .reduce((a, b) -> a > b ? a : b);
// Result: Optional[9]

// Min using reduce
Optional<Integer> min = Stream.of(5, 3, 8, 1, 9, 2)
    .reduce((a, b) -> a < b ? a : b);
// Result: Optional[1]
```

### 4. **Concatenating Strings**

```java
// Concatenate strings
String concatenated = Stream.of("Hello", " ", "World", "!")
    .reduce("", String::concat);
// Result: "Hello World!"

// With delimiter
String joined = Stream.of("Apple", "Banana", "Cherry")
    .reduce((s1, s2) -> s1 + ", " + s2)
    .orElse("");
// Result: "Apple, Banana, Cherry"
```

### 5. **Custom Object Aggregation**

```java
class Person {
    String name;
    int age;
    // constructor, getters
}

List<Person> people = Arrays.asList(
    new Person("Alice", 30),
    new Person("Bob", 25),
    new Person("Charlie", 35)
);

// Find oldest person
Optional<Person> oldest = people.stream()
    .reduce((p1, p2) -> p1.getAge() > p2.getAge() ? p1 : p2);

// Sum of ages
int totalAge = people.stream()
    .reduce(0, (sum, person) -> sum + person.getAge(), Integer::sum);
// Result: 90
```

---

## Complex Example: Building a Map

```java
// Count occurrences of words
List<String> words = Arrays.asList("apple", "banana", "apple", "orange", "banana", "apple");

Map<String, Integer> wordCount = words.stream()
    .reduce(
        new HashMap<String, Integer>(),
        (map, word) -> {
            map.put(word, map.getOrDefault(word, 0) + 1);
            return map;
        },
        (map1, map2) -> {
            map1.putAll(map2);
            return map1;
        }
    );

// Result: {apple=3, banana=2, orange=1}
```

---

## `reduce()` vs `collect()`

| Aspect | `reduce()` | `collect()` |
|--------|------------|-------------|
| **Mutability** | Immutable (returns new value) | Mutable (can modify container) |
| **Performance** | Slower for mutable results | Faster for collections |
| **Use case** | Single aggregated value | Complex data structures |
| **Primitive support** | ✅ Yes (int, long, double) | ❌ No |
| **Parallel efficiency** | Good | Better |

### When to Use Each

```java
// ✅ USE reduce() for simple aggregation
int sum = numbers.stream().reduce(0, Integer::sum);

// ✅ USE collect() for building collections
List<String> filtered = words.stream()
    .filter(w -> w.length() > 3)
    .collect(Collectors.toList());

// ❌ DON'T use reduce() for collections (inefficient)
List<String> result = words.stream()
    .reduce(new ArrayList<>(),
            (list, word) -> { list.add(word); return list; },
            (l1, l2) -> { l1.addAll(l2); return l1; });
// This is inefficient - use collect() instead!
```

---

## Primitive Streams and `reduce()`

IntStream, LongStream, and DoubleStream have optimized reduce methods:

```java
// IntStream - sum, average are optimized
int sum = IntStream.range(1, 100)
    .sum();  // 4950

int sum2 = IntStream.range(1, 100)
    .reduce(0, Integer::sum);  // Works too

// LongStream
long product = LongStream.range(1, 10)
    .reduce(1, (a, b) -> a * b);

// DoubleStream
double sum = DoubleStream.of(1.5, 2.5, 3.5)
    .reduce(0.0, Double::sum);
```

---

## Common Pitfalls

### 1. **Mutating Identity Value**

```java
// ❌ BAD - Modifies identity
List<String> result = Stream.of("A", "B", "C")
    .reduce(
        new ArrayList<>(),
        (list, item) -> {
            list.add(item);  // Modifies identity!
            return list;
        },
        (l1, l2) -> l1
    );

// ✅ GOOD - Use collect instead
List<String> result = Stream.of("A", "B", "C")
    .collect(Collectors.toList());
```

### 2. **Non-Associative Operation**

```java
// ❌ BAD - Subtraction is not associative
int result = Stream.of(1, 2, 3, 4)
    .parallel()
    .reduce(0, (a, b) -> a - b);
// Sequential: 0-1-2-3-4 = -10
// Parallel: Could be different!
// (0-1) - (2-3) - 4 = -1 - (-1) - 4 = -4

// ❌ BAD - Division is not associative
double result = Stream.of(10, 2, 5)
    .parallel()
    .reduce(1.0, (a, b) -> a / b);
// Sequential: 10/2/5 = 1
// Parallel: (10/2)/5 = 1, but (10/5)/2 = 1 (sometimes works)

// ✅ GOOD - Addition is associative
int sum = Stream.of(1, 2, 3, 4)
    .parallel()
    .reduce(0, (a, b) -> a + b);
// Always 10 regardless of order
```

### 3. **Empty Stream Handling**

```java
// ❌ BAD - No identity, no handling
Stream<Integer> empty = Stream.empty();
Optional<Integer> result = empty.reduce((a, b) -> a + b);
if (result.isPresent()) {
    // Do something
}

// ✅ GOOD - Provide identity
int result = empty.reduce(0, (a, b) -> a + b);
// Result: 0

// ✅ GOOD - Use orElse
int result = empty.reduce((a, b) -> a + b).orElse(0);
```

### 4. **Side Effects in Accumulator**

```java
// ❌ BAD - Accumulator should be stateless
Stream.of("A", "B", "C")
    .reduce(0, 
        (count, s) -> {
            System.out.println("Processing: " + s); // Side effect!
            return count + 1;
        },
        Integer::sum
    );
// Accumulator should not have side effects

// ✅ GOOD - Use forEach for side effects
Stream.of("A", "B", "C")
    .forEach(System.out::println);
```

---

## Associativity and Parallelism

### What is Associativity?

An operation is **associative** if the grouping of operations doesn't matter:

```java
// Addition is associative
(a + b) + c = a + (b + c)

// Multiplication is associative
(a * b) * c = a * (b * c)

// Subtraction is NOT associative
(a - b) - c != a - (b - c)

// Division is NOT associative
(a / b) / c != a / (b / c)
```

### Why Associativity Matters

For parallel streams, operations are split and combined:

```java
// Stream: [1, 2, 3, 4, 5]
// Sequential: 1 + 2 + 3 + 4 + 5 = 15
// Parallel: (1 + 2) + (3 + 4) + 5 = 3 + 7 + 5 = 15
// Both give same result because + is associative

// Non-associative would give different results
// Sequential: 1 - 2 - 3 - 4 - 5 = -13
// Parallel: (1 - 2) - (3 - 4) - 5 = -1 - (-1) - 5 = -5
// Different results!
```

---

## Custom Reduction Examples

### 1. **Find Average Using Reduce**

```java
// Average = sum / count
double average = Stream.of(10, 20, 30, 40, 50)
    .reduce(
        new int[]{0, 0},  // [sum, count]
        (acc, n) -> {
            acc[0] += n;   // Add to sum
            acc[1]++;      // Increment count
            return acc;
        },
        (a, b) -> {
            a[0] += b[0];
            a[1] += b[1];
            return a;
        }
    )
    .map(acc -> (double) acc[0] / acc[1])
    .orElse(0.0);
// Result: 30.0
```

### 2. **Custom Object Combination**

```java
class Stats {
    int count;
    int sum;
    int max;
    int min;
    
    Stats(int count, int sum, int max, int min) {
        this.count = count;
        this.sum = sum;
        this.max = max;
        this.min = min;
    }
}

Stats stats = Stream.of(3, 1, 4, 1, 5, 9, 2, 6, 5)
    .reduce(
        new Stats(0, 0, Integer.MIN_VALUE, Integer.MAX_VALUE),
        (s, n) -> new Stats(
            s.count + 1,
            s.sum + n,
            Math.max(s.max, n),
            Math.min(s.min, n)
        ),
        (s1, s2) -> new Stats(
            s1.count + s2.count,
            s1.sum + s2.sum,
            Math.max(s1.max, s2.max),
            Math.min(s1.min, s2.min)
        )
    );
// stats: count=9, sum=36, max=9, min=1
```

---

## Performance Considerations

| Operation | Time Complexity | Space Complexity |
|-----------|----------------|------------------|
| `reduce()` with simple ops | O(n) | O(1) |
| `reduce()` with custom objects | O(n) | O(n) |
| Parallel `reduce()` | O(n/p) | O(n) |

### Optimizing reduce()

```java
// ❌ Slow - Creating objects
Stats stats = numbers.stream()
    .reduce(new Stats(0,0,0,0),
            (s,n) -> new Stats(...),  // New object each time
            (s1,s2) -> new Stats(...));

// ✅ Faster - Mutable reduce
Stats stats = numbers.stream()
    .collect(
        Stats::new,
        (s, n) -> { /* update s */ },
        (s1, s2) -> { /* merge s1 and s2 */ }
    );
```

---

## Quick Reference

```java
// Simple sum
reduce(0, (a, b) -> a + b)
reduce(0, Integer::sum)

// Simple product
reduce(1, (a, b) -> a * b)
reduce(1, Math::multiplyExact)

// Maximum
reduce((a, b) -> a > b ? a : b)
reduce(Math::max)

// Minimum
reduce((a, b) -> a < b ? a : b)
reduce(Math::min)

// String concatenation
reduce("", String::concat)
reduce((s1, s2) -> s1 + ", " + s2)

// Custom operations
reduce(initial, (current, element) -> combine(current, element))
```

---

## Summary

| Aspect | Details |
|--------|---------|
| **Purpose** | Combine elements to single result |
| **Type** | Terminal operation |
| **Variants** | 3 (with identity, without identity, with combiner) |
| **Parallel** | ✅ Yes (requires associative operation) |
| **Identity requirement** | Must be identity for operation |
| **Associativity** | Required for parallel streams |
| **Statelessness** | Accumulator must be stateless |
| **Alternatives** | `collect()` for complex results |

---

## The Golden Rule

> **"`reduce()` turns a stream of many into a single value. Think of it as folding all elements together like a mathematical operation."**

```java
// Visual representation
Stream: [1, 2, 3, 4, 5]
         ↓  ↓  ↓  ↓  ↓
reduce:  1 + 2 + 3 + 4 + 5 = 15
         └──────────────┘
         Single Result: 15

// For custom objects
Stream: [Person, Person, Person, Person]
         ↓      ↓      ↓      ↓
reduce:  Combine → Combine → Combine → Single Result
```

**Remember: Reduce = Combine many to one** 🎯