---
notion_page_id: 3f5db6aa-17a8-819e-8622-f097968438db
---
# Does a Stream Modify the Original Collection?

**Short answer: NO.** Streams do **NOT** modify the original collection by default. They are **non-interfering** and operations are **read-only** on the source.

---

## Default Behavior: Immutable Source

Stream operations create new streams and produce new results without modifying the source:

```java
List<Integer> original = new ArrayList<>(Arrays.asList(1, 2, 3, 4, 5));

List<Integer> processed = original.stream()
    .filter(n -> n > 2)
    .map(n -> n * 2)
    .collect(Collectors.toList());

System.out.println(original);   // [1, 2, 3, 4, 5] - UNCHANGED!
System.out.println(processed);  // [6, 8, 10] - New list
```

---

## But Wait! There ARE Ways to Modify

### 1. **Using `forEach()` with Side Effects** (Anti-pattern)
```java
List<Integer> numbers = new ArrayList<>(Arrays.asList(1, 2, 3, 4, 5));

// ❌ BAD PRACTICE - Modifies original
numbers.stream()
    .forEach(n -> {
        if (n % 2 == 0) {
            numbers.add(n * 10); // Modifying source during iteration!
        }
    });
// This may cause ConcurrentModificationException or unpredictable results
```

### 2. **Using `peek()` with Side Effects**
```java
List<String> names = new ArrayList<>(Arrays.asList("Alice", "Bob", "Charlie"));

// ⚠️ peek() is meant for debugging, not modification
names.stream()
    .peek(name -> {
        if (name.equals("Bob")) {
            // Modifying while streaming - BAD IDEA!
        }
    })
    .collect(Collectors.toList());
```

### 3. **Collecting Back to the Same Collection**
```java
List<Integer> numbers = new ArrayList<>(Arrays.asList(3, 1, 4, 1, 5, 9));

// Replace original with filtered version
numbers = numbers.stream()  // Reassigning reference
    .filter(n -> n > 3)
    .collect(Collectors.toList());

// Original list object is garbage collected
// Not "modifying" but "replacing"
```

---

## Official Behavior from Java Documentation

Stream operations must be **non-interfering**:

> "The source of a stream may be a collection, but the stream does not modify the collection. The stream operations are designed to be applied to elements in a pipeline without mutating the source."

---

## What Streams DO vs DON'T

### ✅ What Streams CAN Do:
```java
// 1. Read elements
numbers.stream()
    .filter(n -> n > 10)
    .collect(Collectors.toList());

// 2. Create new collections
List<Integer> doubled = numbers.stream()
    .map(n -> n * 2)
    .collect(Collectors.toList());

// 3. Reduce to a value
int sum = numbers.stream()
    .reduce(0, Integer::sum);

// 4. Find elements
Optional<Integer> first = numbers.stream()
    .findFirst();

// 5. Iterate (read-only)
numbers.stream()
    .forEach(System.out::println);
```

### ❌ What Streams CANNOT Do (without violations):
```java
// 1. Add elements to source
numbers.stream()
    .forEach(n -> numbers.add(n * 2)); // ❌ ConcurrentModificationException

// 2. Remove elements from source
numbers.stream()
    .filter(n -> n > 10)
    .forEach(n -> numbers.remove(n)); // ❌ ConcurrentModificationException

// 3. Replace elements in source
numbers.stream()
    .map(n -> n * 2)
    .forEach(n -> numbers.set(numbers.indexOf(n), n)); // ❌ Unpredictable

// 4. Modify source during stream pipeline
numbers.stream()
    .peek(n -> numbers.add(100)) // ❌ Invalid
    .collect(Collectors.toList());
```

---

## Exception: Collections with Special Streams

### `parallelStream()` - Still Doesn't Modify
```java
List<String> words = new ArrayList<>(Arrays.asList("apple", "banana", "cherry"));

// Still read-only
words.parallelStream()
    .map(String::toUpperCase)
    .collect(Collectors.toList()); // Original remains unchanged

System.out.println(words); // [apple, banana, cherry] - UNCHANGED
```

### `removeIf()` - Direct Collection Method (Not Stream)
```java
List<Integer> numbers = new ArrayList<>(Arrays.asList(1, 2, 3, 4, 5));

// This is a Collection method, NOT a Stream operation
numbers.removeIf(n -> n > 3); 
System.out.println(numbers); // [1, 2, 3] - MODIFIED!

// But this is NOT a stream
```

---

## Modifying Elements vs Modifying Collection

### Modifying Objects Within the Collection
```java
class Person {
    String name;
    int age;
    // constructor, getters, setters
}

List<Person> people = new ArrayList<>(Arrays.asList(
    new Person("Alice", 25),
    new Person("Bob", 30)
));

// Even though the collection isn't changed,
// you CAN modify the objects inside (if mutable)
people.stream()
    .filter(p -> p.getAge() > 25)
    .forEach(p -> p.setAge(p.getAge() + 1)); // Modifies object

people.forEach(System.out::println);
// Person{name='Alice', age=25} - UNCHANGED
// Person{name='Bob', age=31} - MODIFIED (object mutated)

// BUT the collection STILL contains the same references
```

---

## Safe Ways to "Modify" Original Collection

### 1. Create New and Reassign
```java
List<Integer> numbers = new ArrayList<>(Arrays.asList(1, 2, 3, 4, 5));

// Create filtered version
numbers = numbers.stream()
    .filter(n -> n > 2)
    .collect(Collectors.toList());
// Original lost, but numbers now references new list
```

### 2. Use Collection Methods Before/After
```java
List<Integer> numbers = new ArrayList<>(Arrays.asList(1, 2, 3, 4, 5));

// Use stream to create new list
List<Integer> toRemove = numbers.stream()
    .filter(n -> n > 3)
    .collect(Collectors.toList());

// Then modify original
numbers.removeAll(toRemove); // Original is modified
```

### 3. Copy into New Collection
```java
List<Integer> source = new ArrayList<>(Arrays.asList(1, 2, 3, 4, 5));

// Copy and transform
List<Integer> processed = source.stream()
    .map(n -> n * 2)
    .collect(Collectors.toCollection(ArrayList::new));

// Now source and processed are separate
```

---

## Real-World Example: Database Analogy

```java
// Data Structure = Database Table
List<Transaction> transactions = getTransactions();

// Stream = SQL Query (read-only)
List<Double> amounts = transactions.stream()
    .filter(t -> t.getAmount() > 100)
    .map(Transaction::getAmount)
    .collect(Collectors.toList());

// The original table (transactions) is unchanged
// You're querying, not updating
```

---

## Common Misconceptions

### ❌ Misconception 1: "map() changes the original"
```java
List<String> names = Arrays.asList("alice", "bob");
names.stream()
    .map(String::toUpperCase)
    .collect(Collectors.toList());
// names is still ["alice", "bob"] - NOT changed!
```

### ❌ Misconception 2: "filter() removes from original"
```java
List<Integer> numbers = new ArrayList<>(Arrays.asList(1, 2, 3, 4, 5));
numbers.stream()
    .filter(n -> n > 2)
    .collect(Collectors.toList());
// numbers is still [1, 2, 3, 4, 5] - NOT changed!
```

### ✅ Correct Understanding
```java
// Stream operations are like taking a photo
// You can edit the photo without changing the original scene
```

---

## When Streams DO Cause Issues

### Concurrent Modification
```java
List<Integer> numbers = new ArrayList<>(Arrays.asList(1, 2, 3, 4, 5));

// This WILL cause issues
numbers.stream()
    .forEach(n -> {
        if (n % 2 == 0) {
            numbers.remove(n); // ❌ ConcurrentModificationException
        }
    });
```

### Modifying Shared State
```java
List<String> results = new ArrayList<>(); // Shared across threads

// DON'T DO THIS!
numbers.parallelStream()
    .forEach(n -> {
        results.add(String.valueOf(n)); // ❌ Thread-unsafe
    });

// DO THIS INSTEAD
List<String> results = numbers.parallelStream()
    .map(String::valueOf)
    .collect(Collectors.toList()); // ✅ Safe
```

---

## Summary Table

| Operation | Modifies Original? | Safe? |
|-----------|-------------------|-------|
| `filter()` | ❌ No | ✅ Yes |
| `map()` | ❌ No | ✅ Yes |
| `collect()` | ❌ No | ✅ Yes |
| `forEach()` | ❌ No (read-only) | ✅ Yes (if read-only) |
| `forEach()` modifying | ✅ Yes (if you try) | ❌ No - Bad practice |
| `peek()` | ❌ No (intended) | ⚠️ Use for debugging only |
| `sorted()` | ❌ No | ✅ Yes |
| `distinct()` | ❌ No | ✅ Yes |

---

## Best Practices

1. **Keep streams pure** - Don't modify source
2. **Use `collect()`** to create new structures
3. **Don't use `forEach()`** for modifying collections
4. **Avoid side effects** in lambda expressions
5. **Use `removeIf()`** for filtering (it's a Collection method)
6. **Consider immutability** - Use `List.copyOf()` for unmodifiable sources

```java
// ✅ GOOD
List<Integer> filtered = numbers.stream()
    .filter(n -> n > 5)
    .collect(Collectors.toList());

// ❌ BAD
numbers.stream()
    .filter(n -> n > 5)
    .forEach(numbers::remove); // DANGEROUS!
```

---

## The Golden Rule

> **Streams are for processing, not modifying.**

Think of streams like a **camera** - they take pictures of your data and let you manipulate the images, but they don't change the real objects. If you want to modify the originals, use collection methods directly! 📷