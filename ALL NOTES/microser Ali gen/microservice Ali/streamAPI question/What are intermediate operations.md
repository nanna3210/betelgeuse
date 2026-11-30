---
notion_page_id: 3f5db6aa-17a8-8115-ab8b-f6251a231332
---
# What are Intermediate Operations?

**Intermediate operations** are stream operations that return a new stream and are **lazy** - they don't execute until a terminal operation is invoked. They transform a stream into another stream, allowing method chaining.

---

## Characteristics of Intermediate Operations

| Characteristic | Description |
|----------------|-------------|
| **Return type** | Always return a `Stream` (or primitive variant) |
| **Lazy** | Don't execute until terminal operation |
| **Chainable** | Can be chained together |
| **Stateless vs Stateful** | Stateless (independent) or Stateful (need all elements) |
| **No side effects** | Should not modify the source |
| **Pipeline building** | Build the processing pipeline |

---

## Complete List of Intermediate Operations

### 1. **`filter(Predicate<T> predicate)`**
Filters elements based on a condition.

```java
Stream<Integer> stream = numbers.stream()
    .filter(n -> n > 5);  // Keep only numbers > 5
```

**Type:** Stateless

---

### 2. **`map(Function<T, R> mapper)`**
Transforms each element to another value.

```java
Stream<String> stream = names.stream()
    .map(String::toUpperCase);  // Convert to uppercase
```

**Type:** Stateless

---

### 3. **`flatMap(Function<T, Stream<R>> mapper)`**
Transforms each element into a stream and flattens them.

```java
List<List<Integer>> listOfLists = Arrays.asList(
    Arrays.asList(1, 2),
    Arrays.asList(3, 4)
);

Stream<Integer> stream = listOfLists.stream()
    .flatMap(List::stream);  // Flatten to single stream
// Result: [1, 2, 3, 4]
```

**Type:** Stateless

---

### 4. **`flatMapToInt/ToLong/ToDouble(...)`**
FlatMap for primitive streams.

```java
Stream<String> words = Stream.of("hello", "world");
IntStream stream = words.flatMapToInt(String::chars);
// Result: [h, e, l, l, o, w, o, r, l, d]
```

**Type:** Stateless

---

### 5. **`mapToInt(ToIntFunction<T> mapper)`**
Map to IntStream.

```java
Stream<String> stream = Stream.of("1", "2", "3");
IntStream intStream = stream.mapToInt(Integer::parseInt);
// Result: [1, 2, 3]
```

**Type:** Stateless

---

### 6. **`mapToLong(ToLongFunction<T> mapper)`**
Map to LongStream.

```java
Stream<String> stream = Stream.of("100", "200", "300");
LongStream longStream = stream.mapToLong(Long::parseLong);
```

**Type:** Stateless

---

### 7. **`mapToDouble(ToDoubleFunction<T> mapper)`**
Map to DoubleStream.

```java
Stream<String> stream = Stream.of("1.5", "2.7", "3.9");
DoubleStream doubleStream = stream.mapToDouble(Double::parseDouble);
```

**Type:** Stateless

---

### 8. **`distinct()`**
Removes duplicate elements.

```java
Stream<Integer> stream = numbers.stream()
    .distinct();  // [1, 2, 3, 3, 4] -> [1, 2, 3, 4]
```

**Type:** Stateful (needs to track seen elements)

---

### 9. **`sorted()`**
Sorts elements in natural order.

```java
Stream<Integer> stream = numbers.stream()
    .sorted();  // [3, 1, 2] -> [1, 2, 3]
```

**Type:** Stateful (needs all elements)

---

### 10. **`sorted(Comparator<T> comparator)`**
Sorts with custom comparator.

```java
Stream<String> stream = names.stream()
    .sorted(Comparator.reverseOrder());  // Descending order
```

**Type:** Stateful (needs all elements)

---

### 11. **`limit(long maxSize)`**
Limits the stream to a maximum number of elements.

```java
Stream<Integer> stream = numbers.stream()
    .limit(3);  // Only first 3 elements
```

**Type:** Stateful (counts elements)

---

### 12. **`skip(long n)`**
Skips first n elements.

```java
Stream<Integer> stream = numbers.stream()
    .skip(2);  // Skip first 2 elements
```

**Type:** Stateful (counts elements)

---

### 13. **`peek(Consumer<T> action)`**
Performs an action on each element (for debugging).

```java
Stream<Integer> stream = numbers.stream()
    .peek(System.out::println)  // Print each element
    .filter(n -> n > 5);
```

**Type:** Stateless

---

### 14. **`takeWhile(Predicate<T> predicate)`** (Java 9+)
Takes elements while condition is true, stops when false.

```java
Stream<Integer> stream = numbers.stream()
    .takeWhile(n -> n < 5);  // [1, 2, 3, 4, 5, 1] -> [1, 2, 3, 4]
// Stops at 5 (first element > 5)
```

**Type:** Stateful

---

### 15. **`dropWhile(Predicate<T> predicate)`** (Java 9+)
Drops elements while condition is true, then takes rest.

```java
Stream<Integer> stream = numbers.stream()
    .dropWhile(n -> n < 5);  // [1, 2, 3, 4, 5, 1] -> [5, 1]
```

**Type:** Stateful

---

### 16. **`boxed()`**
Converts primitive stream to object stream.

```java
IntStream intStream = IntStream.range(1, 5);
Stream<Integer> stream = intStream.boxed();
// Result: [1, 2, 3, 4]
```

**Type:** Stateless

---

### 17. **`unordered()`**
Removes ordering constraint (can improve performance).

```java
Stream<Integer> stream = numbers.stream()
    .unordered()  // No guaranteed order
    .parallel();
```

**Type:** Stateless

---

### 18. **`onClose(Runnable closeHandler)`**
Registers a close handler (for resources).

```java
Stream<String> stream = Files.lines(Paths.get("file.txt"))
    .onClose(() -> System.out.println("Stream closed"));
```

**Type:** Stateless

---

## Categorization by Behavior

### Stateless Operations
Each element is processed independently:

```java
.filter()     // Independent condition check
.map()        // Independent transformation
.flatMap()    // Independent flattening
.peek()       // Independent action
.mapToInt()   // Independent conversion
.boxed()      // Independent conversion
.unordered()  // No dependency
.onClose()    // Resource management
```

### Stateful Operations
Need to remember or see multiple elements:

```java
.distinct()   // Needs to track seen elements
.sorted()     // Needs all elements to sort
.limit()      // Needs to count processed
.skip()       // Needs to count skipped
.takeWhile()  // Needs to track state
.dropWhile()  // Needs to track state
```

---

## Complete Example with All Operations

```java
List<Integer> numbers = Arrays.asList(3, 1, 4, 1, 5, 9, 2, 6, 5);

List<Integer> result = numbers.stream()
    // Stateless
    .filter(n -> n > 2)                    // [3,4,5,9,6,5]
    .map(n -> n * 2)                       // [6,8,10,18,12,10]
    .peek(System.out::println)             // Debug print
    // Stateful
    .distinct()                             // [6,8,10,18,12]
    .sorted()                               // [6,8,10,12,18]
    .skip(1)                                // [8,10,12,18]
    .limit(3)                               // [8,10,12]
    .collect(Collectors.toList());

// Result: [8, 10, 12]
```

---

## Primitive Stream Operations

### IntStream Specific
```java
IntStream.range(1, 10)
    .sum()                    // Terminal
    .average()                // Terminal
    .summaryStatistics();     // Terminal

// Intermediate ops for primitives
IntStream.of(1, 2, 3)
    .filter(n -> n > 1)       // Filter
    .map(n -> n * 2)          // Map
    .sorted()                 // Sorted
    .limit(2);                // Limit
```

### DoubleStream & LongStream
Similar operations available:
- `mapToInt`, `mapToLong`, `mapToDouble`
- `flatMapToInt`, `flatMapToLong`, `flatMapToDouble`
- `asLongStream()` (DoubleStream → LongStream)
- `asDoubleStream()` (IntStream/LongStream → DoubleStream)

---

## Map vs FlatMap Comparison

### Map (1-to-1)
```java
Stream<String> words = Stream.of("hello", "world");
Stream<Integer> lengths = words.map(String::length);
// Result: [5, 5]  (one output per input)
```

### FlatMap (1-to-many)
```java
Stream<String> words = Stream.of("hello", "world");
Stream<Character> chars = words.flatMap(s -> s.chars().mapToObj(c -> (char)c));
// Result: [h, e, l, l, o, w, o, r, l, d]
// (multiple outputs per input)
```

### FlatMap with Collections
```java
// Flatten nested collections
List<List<Integer>> nested = Arrays.asList(
    Arrays.asList(1, 2),
    Arrays.asList(3, 4, 5),
    Arrays.asList(6)
);

Stream<Integer> flat = nested.stream()
    .flatMap(Collection::stream);
// Result: [1, 2, 3, 4, 5, 6]
```

---

## Method Chaining and Order Matters

### ❌ Wrong Order
```java
// Sorts all elements then filters
Stream.of(5, 1, 4, 2, 3)
    .sorted()          // Processes ALL elements
    .filter(n -> n > 3) // [4, 5]
    .forEach(System.out::println);
// Sorts everything first - less efficient
```

### ✅ Better Order
```java
// Filters first then sorts fewer elements
Stream.of(5, 1, 4, 2, 3)
    .filter(n -> n > 3) // [5, 4]
    .sorted()           // Sorts only filtered elements
    .forEach(System.out::println);
// More efficient - sort fewer elements
```

---

## Debugging with Intermediate Operations

```java
List<String> names = Arrays.asList("Alice", "Bob", "Charlie", "David");

List<String> result = names.stream()
    .filter(name -> {
        System.out.println("Filtering: " + name);
        return name.length() > 3;
    })
    .map(name -> {
        System.out.println("Mapping: " + name);
        return name.toUpperCase();
    })
    .peek(name -> System.out.println("After map: " + name))
    .limit(2)
    .collect(Collectors.toList());

// Output shows execution flow:
// Filtering: Alice
// Mapping: Alice
// After map: ALICE
// Filtering: Bob
// Filtering: Charlie
// Mapping: Charlie
// After map: CHARLIE
// (Stops after 2 elements due to limit)
```

---

## Performance Considerations

| Operation | Cost | When to Use |
|-----------|------|-------------|
| `filter()` | O(n) | Early in pipeline |
| `map()` | O(n) | Early in pipeline |
| `sorted()` | O(n log n) | Late in pipeline (after filtering) |
| `distinct()` | O(n) | When duplicates possible |
| `limit()` | O(n) | Early to reduce processing |
| `skip()` | O(1) | When needed |

---

## Summary Table

| Operation | Type | Description |
|-----------|------|-------------|
| `filter()` | Stateless | Keep matching elements |
| `map()` | Stateless | Transform each element |
| `flatMap()` | Stateless | Transform to streams and flatten |
| `distinct()` | Stateful | Remove duplicates |
| `sorted()` | Stateful | Sort elements |
| `limit()` | Stateful | Truncate stream |
| `skip()` | Stateful | Discard first n elements |
| `peek()` | Stateless | Perform action (debug) |
| `takeWhile()` | Stateful | Take while true (Java 9+) |
| `dropWhile()` | Stateful | Drop while true (Java 9+) |
| `boxed()` | Stateless | Primitive to object |
| `unordered()` | Stateless | Remove ordering |
| `onClose()` | Stateless | Resource cleanup |

---

## The Golden Rule

> **"Intermediate operations are the 'what' (the plan), terminal operations are the 'when' (the execution)."**

```java
// INTERMEDIATE: Building the plan
Stream<String> plan = stream
    .filter(condition)    // What to keep
    .map(transform)       // What to transform
    .sorted()             // What order
    .limit(count);        // How many

// TERMINAL: Executing the plan
List<String> execution = plan.collect(Collectors.toList()); // NOW!
```

Remember: **Intermediate = Lazy, Pipeline, No execution** ⚡