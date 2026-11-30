---
notion_page_id: 3f5db6aa-17a8-81b6-a027-fbf74d932933
---
To flatten a list of lists in Java, you can use streams:

```java
List<List<Integer>> numbers = List.of(
    List.of(1, 2, 3),
    List.of(4, 5),
    List.of(6, 7)
);

List<Integer> flattened = numbers.stream()
    .flatMap(List::stream)
    .collect(Collectors.toList());

// Result: [1, 2, 3, 4, 5, 6, 7]
```

**Alternative approaches:**

**Using `flatMap` with lambda:**
```java
List<Integer> flattened = numbers.stream()
    .flatMap(list -> list.stream())
    .collect(Collectors.toList());
```

**Using `forEach` (mutable approach):**
```java
List<Integer> flattened = new ArrayList<>();
numbers.forEach(flattened::addAll);
```

**Using `Stream.concat` (for exactly 2 lists):**
```java
List<Integer> flattened = Stream.concat(numbers.get(0).stream(), numbers.get(1).stream())
    .collect(Collectors.toList());
```

The first approach with `flatMap(List::stream)` is the most idiomatic and clean way in modern Java.