---
notion_page_id: 3f5db6aa-17a8-8155-9e1d-f934edeaf4b0
---
## `Collectors.maxBy` in Java

`Collectors.maxBy` is a collector that finds the **maximum element** of a stream according to a given `Comparator`. It returns an `Optional<T>` because the stream might be empty.

### Signature

```java
public static <T> Collector<T, ?, Optional<T>> maxBy(Comparator<? super T> comparator)
```

- **Input**: a `Comparator` that defines how elements are compared
- **Output**: a `Collector` that produces an `Optional<T>` containing the largest element

### Basic Example

```java
import java.util.*;
import java.util.stream.*;

List<Integer> numbers = List.of(3, 7, 2, 9, 5);

Optional<Integer> max = numbers.stream()
    .collect(Collectors.maxBy(Comparator.naturalOrder()));

System.out.println(max); // Optional[9]
```

### With Custom Objects

```java
record Person(String name, int age) {}

List<Person> people = List.of(
    new Person("Alice", 30),
    new Person("Bob", 25),
    new Person("Carol", 35)
);

Optional<Person> oldest = people.stream()
    .collect(Collectors.maxBy(Comparator.comparingInt(Person::age)));

System.out.println(oldest); // Optional[Person[name=Carol, age=35]]
```

### Empty Stream Behavior

If the stream is empty, the result is an **empty `Optional`**:

```java
Optional<Integer> result = Stream.<Integer>empty()
    .collect(Collectors.maxBy(Comparator.naturalOrder()));

System.out.println(result); // Optional.empty
```

### How It Works Internally

`maxBy` is a reduction collector. At each step it compares the accumulated value with the next element using the comparator and keeps the larger one. The reduction is done with `BinaryOperator.maxBy(comparator)`.

### Related Methods

| Method | Returns | Notes |
|---|---|---|
| `Collectors.maxBy(cmp)` | `Optional<T>` | Largest element |
| `Collectors.minBy(cmp)` | `Optional<T>` | Smallest element |
| `Stream.max(cmp)` | `Optional<T>` | Terminal operation, equivalent |
| `Stream.min(cmp)` | `Optional<T>` | Terminal operation, equivalent |

### When to Use It

- You want the largest element from a stream as part of a larger collection pipeline (e.g., inside `groupingBy`).
- For a simple "get the max" on a stream, `stream.max(cmp)` is more direct.

### Nested Use Case — Max per Group

```java
Map<String, Optional<Person>> oldestByCity = people.stream()
    .collect(Collectors.groupingBy(
        Person::city,
        Collectors.maxBy(Comparator.comparingInt(Person::age))
    ));
```

This finds the oldest person in each city — a common pattern where `maxBy` shines as a **downstream collector**.