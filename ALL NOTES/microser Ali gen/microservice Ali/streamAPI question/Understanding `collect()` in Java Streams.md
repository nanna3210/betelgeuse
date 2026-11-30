---
notion_page_id: 3f5db6aa-17a8-8191-be32-c2f3727e034a
---
# Understanding `collect()` in Java Streams

The `collect()` operation is a **terminal operation** that performs a **mutable reduction** – it accumulates elements of a stream into a mutable container like a `List`, `Set`, or `Map`. Unlike `reduce()` which creates a new immutable result each time, `collect()` modifies a mutable container.

---

## What is `collect()`?

`collect()` is used to **transform** a stream into a **different form**, typically a collection or a complex result.

```java
// Stream of elements
[1, 2, 3, 4, 5]

// collect() transforms to collection
List<Integer> list = [1, 2, 3, 4, 5]  // Stream → List

// Or groups by criteria
Map<String, List<Person>> group = {
    "Engineering": [Person1, Person2],
    "Sales": [Person3, Person4]
}
```

---

## The Two Forms of `collect()`

### 1. **Using `Collector` (Most Common)**
```java
<R, A> R collect(Collector<? super T, A, R> collector)
```

This uses the powerful `Collectors` utility class.

```java
List<String> list = Stream.of("A", "B", "C")
    .collect(Collectors.toList());
```

### 2. **Custom Collection (Three Parameters)**
```java
<R> R collect(Supplier<R> supplier,
              BiConsumer<R, ? super T> accumulator,
              BiConsumer<R, R> combiner)
```

This gives you full control.

```java
List<String> list = Stream.of("A", "B", "C")
    .collect(
        ArrayList::new,      // Supplier: creates empty container
        ArrayList::add,      // Accumulator: adds each element
        ArrayList::addAll    // Combiner: merges containers
    );
```

---

## Common Collectors (Collectors Utility)

### 1. **`toList()` - Collect to List**
```java
List<String> list = Stream.of("Apple", "Banana", "Cherry")
    .collect(Collectors.toList());
// Result: [Apple, Banana, Cherry]

// Specific implementation
List<String> arrayList = Stream.of("A", "B", "C")
    .collect(Collectors.toCollection(ArrayList::new));
```

### 2. **`toSet()` - Collect to Set**
```java
Set<Integer> set = Stream.of(1, 2, 3, 2, 1)
    .collect(Collectors.toSet());
// Result: [1, 2, 3] (duplicates removed)
```

### 3. **`toMap()` - Collect to Map**
```java
// Basic: Key = name, Value = age
Map<String, Integer> map = people.stream()
    .collect(Collectors.toMap(
        Person::getName,   // Key mapper
        Person::getAge     // Value mapper
    ));

// With duplicate handling
Map<String, Integer> map = people.stream()
    .collect(Collectors.toMap(
        Person::getName,
        Person::getAge,
        (existing, replacement) -> existing  // Keep first
    ));

// With specific map implementation
Map<String, Integer> map = people.stream()
    .collect(Collectors.toMap(
        Person::getName,
        Person::getAge,
        (v1, v2) -> v1,
        TreeMap::new  // Use TreeMap
    ));
```

### 4. **`joining()` - Join Strings**
```java
// Simple concatenation
String joined = Stream.of("Apple", "Banana", "Cherry")
    .collect(Collectors.joining());
// Result: "AppleBananaCherry"

// With delimiter
String joined = Stream.of("Apple", "Banana", "Cherry")
    .collect(Collectors.joining(", "));
// Result: "Apple, Banana, Cherry"

// With prefix and suffix
String joined = Stream.of("Apple", "Banana", "Cherry")
    .collect(Collectors.joining(", ", "[", "]"));
// Result: "[Apple, Banana, Cherry]"
```

### 5. **`summarizingInt/Double/Long()` - Statistics**
```java
IntSummaryStatistics stats = Stream.of(10, 20, 30, 40, 50)
    .collect(Collectors.summarizingInt(Integer::intValue));

// Access stats
stats.getCount();      // 5
stats.getSum();        // 150
stats.getMin();        // 10
stats.getMax();        // 50
stats.getAverage();    // 30.0

// Other variants
DoubleSummaryStatistics doubleStats = ...collect(Collectors.summarizingDouble(Double::doubleValue));
LongSummaryStatistics longStats = ...collect(Collectors.summarizingLong(Long::longValue));
```

### 6. **`averagingInt/Double/Long()` - Average**
```java
double avgAge = people.stream()
    .collect(Collectors.averagingInt(Person::getAge));
// Result: 30.5

// Alternative
double avg = people.stream()
    .mapToInt(Person::getAge)
    .average()
    .orElse(0.0);
```

### 7. **`summingInt/Double/Long()` - Sum**
```java
int totalAge = people.stream()
    .collect(Collectors.summingInt(Person::getAge));
// Result: 150

// Alternative
int total = people.stream()
    .mapToInt(Person::getAge)
    .sum();
```

### 8. **`groupingBy()` - Group Elements**
```java
// Group by department
Map<String, List<Employee>> byDept = employees.stream()
    .collect(Collectors.groupingBy(Employee::getDepartment));

// Group by department with counting
Map<String, Long> countByDept = employees.stream()
    .collect(Collectors.groupingBy(
        Employee::getDepartment,
        Collectors.counting()
    ));

// Group by department, then by age
Map<String, Map<Integer, List<Employee>>> byDeptAndAge = employees.stream()
    .collect(Collectors.groupingBy(
        Employee::getDepartment,
        Collectors.groupingBy(Employee::getAge)
    ));

// Group with custom collection
Map<String, Set<Employee>> byDept = employees.stream()
    .collect(Collectors.groupingBy(
        Employee::getDepartment,
        Collectors.toSet()
    ));
```

### 9. **`partitioningBy()` - Partition into Two Groups**
```java
// Partition by condition (true/false)
Map<Boolean, List<Employee>> partitioned = employees.stream()
    .collect(Collectors.partitioningBy(
        e -> e.getAge() > 30
    ));

// Access
List<Employee> above30 = partitioned.get(true);
List<Employee> below30 = partitioned.get(false);

// Partition with downstream collector
Map<Boolean, Long> countByAge = employees.stream()
    .collect(Collectors.partitioningBy(
        e -> e.getAge() > 30,
        Collectors.counting()
    ));
```

### 10. **`mapping()` - Transform While Collecting**
```java
// Collect names in uppercase
List<String> uppercaseNames = people.stream()
    .collect(Collectors.mapping(
        p -> p.getName().toUpperCase(),
        Collectors.toList()
    ));

// Group by department with transformed values
Map<String, List<String>> namesByDept = employees.stream()
    .collect(Collectors.groupingBy(
        Employee::getDepartment,
        Collectors.mapping(
            Employee::getName,
            Collectors.toList()
        )
    ));
```

### 11. **`filtering()` - Filter While Collecting**
```java
// Group by department, filter seniors
Map<String, List<Employee>> seniorByDept = employees.stream()
    .collect(Collectors.groupingBy(
        Employee::getDepartment,
        Collectors.filtering(
            e -> e.getAge() > 30,
            Collectors.toList()
        )
    ));
```

### 12. **`collectingAndThen()` - Transform After Collection**
```java
// Get unmodifiable list
List<String> names = people.stream()
    .map(Person::getName)
    .collect(Collectors.collectingAndThen(
        Collectors.toList(),
        Collections::unmodifiableList
    ));

// Get count as string
String count = people.stream()
    .collect(Collectors.collectingAndThen(
        Collectors.counting(),
        count -> "Total: " + count
    ));
```

### 13. **`teeing()` - Combine Two Collectors (Java 12+)**
```java
// Calculate average and count
Result result = numbers.stream()
    .collect(Collectors.teeing(
        Collectors.counting(),
        Collectors.averagingDouble(Integer::doubleValue),
        (count, avg) -> new Result(count, avg)
    ));
```

---

## The Three Parameter `collect()` Explained

### Supplier
Creates a new mutable container

### Accumulator
Adds an element to the container

### Combiner
Merges two containers (for parallel streams)

```java
List<String> result = Stream.of("A", "B", "C")
    .collect(
        ArrayList::new,                    // Supplier
        (list, item) -> list.add(item),   // Accumulator
        (list1, list2) -> list1.addAll(list2) // Combiner
    );

// Visual flow:
// Supplier: [] → empty list
// Accumulator: [] + "A" → ["A"]
// Accumulator: ["A"] + "B" → ["A", "B"]
// Accumulator: ["A", "B"] + "C" → ["A", "B", "C"]
```

---

## Complex Examples

### 1. **Grouping with Aggregation**
```java
class Employee {
    String name;
    String department;
    int salary;
    // constructor, getters
}

// Average salary by department
Map<String, Double> avgSalaryByDept = employees.stream()
    .collect(Collectors.groupingBy(
        Employee::getDepartment,
        Collectors.averagingInt(Employee::getSalary)
    ));

// Total salary by department
Map<String, Integer> totalSalaryByDept = employees.stream()
    .collect(Collectors.groupingBy(
        Employee::getDepartment,
        Collectors.summingInt(Employee::getSalary)
    ));

// Highest salary in each department
Map<String, Optional<Employee>> highestByDept = employees.stream()
    .collect(Collectors.groupingBy(
        Employee::getDepartment,
        Collectors.maxBy(Comparator.comparingInt(Employee::getSalary))
    ));
```

### 2. **Nested Grouping**
```java
// Group by department, then by salary range
Map<String, Map<String, List<Employee>>> complex = employees.stream()
    .collect(Collectors.groupingBy(
        Employee::getDepartment,
        Collectors.groupingBy(
            e -> e.getSalary() > 50000 ? "High" : "Low"
        )
    ));

// Group by department, count employees, then collect names
Map<String, Map<Long, List<String>>> byDeptWithCounts = employees.stream()
    .collect(Collectors.groupingBy(
        Employee::getDepartment,
        Collectors.groupingBy(
            Employee::getSalary,
            Collectors.mapping(
                Employee::getName,
                Collectors.toList()
            )
        )
    ));
```

### 3. **Custom Collector Example**
```java
// Collect into custom object
class EmployeeStats {
    int count;
    int totalSalary;
    int maxSalary;
    int minSalary;
    
    EmployeeStats add(Employee e) {
        this.count++;
        this.totalSalary += e.getSalary();
        this.maxSalary = Math.max(this.maxSalary, e.getSalary());
        this.minSalary = Math.min(this.minSalary, e.getSalary());
        return this;
    }
    
    EmployeeStats merge(EmployeeStats other) {
        this.count += other.count;
        this.totalSalary += other.totalSalary;
        this.maxSalary = Math.max(this.maxSalary, other.maxSalary);
        this.minSalary = Math.min(this.minSalary, other.minSalary);
        return this;
    }
    
    double getAverage() {
        return count == 0 ? 0 : (double) totalSalary / count;
    }
}

EmployeeStats stats = employees.stream()
    .collect(
        EmployeeStats::new,
        EmployeeStats::add,
        EmployeeStats::merge
    );
```

---

## `collect()` vs `reduce()`

| Aspect | `collect()` | `reduce()` |
|--------|-------------|------------|
| **Container** | Mutable | Immutable |
| **Performance** | Faster for collections | Slower for collections |
| **Parallel** | Optimized | Requires associative op |
| **Results** | Complex structures | Single value |
| **When to use** | Building collections | Simple aggregation |
| **Identity** | Returns container | Returns element |

```java
// ❌ BAD: Using reduce for collection
List<String> bad = words.stream()
    .reduce(
        new ArrayList<>(),
        (list, word) -> { list.add(word); return list; },
        (l1, l2) -> { l1.addAll(l2); return l1; }
    );

// ✅ GOOD: Using collect for collection
List<String> good = words.stream()
    .collect(Collectors.toList());
```

---

## Performance Tips

### 1. **Choose Appropriate Collector**
```java
// Use toList() for simple list
List<String> list = stream.collect(Collectors.toList());

// Use toCollection for specific implementation
List<String> arrayList = stream.collect(Collectors.toCollection(ArrayList::new));
```

### 2. **Use `toMap()` Efficiently**
```java
// ❌ BAD: Duplicate keys cause error
Map<String, String> map = people.stream()
    .collect(Collectors.toMap(
        Person::getName,  // Duplicate names cause IllegalStateException
        Person::getEmail
    ));

// ✅ GOOD: Handle duplicates
Map<String, String> map = people.stream()
    .collect(Collectors.toMap(
        Person::getName,
        Person::getEmail,
        (email1, email2) -> email1  // Keep first
    ));
```

### 3. **Use `counting()` instead of `size()`**
```java
// ❌ BAD: Creates intermediate list
long count = stream.collect(Collectors.toList()).size();

// ✅ GOOD: Direct counting
long count = stream.count();
// Or
long count = stream.collect(Collectors.counting());
```

### 4. **Parallel Streams with `collect()`**
```java
// Thread-safe collect
List<String> result = largeList.parallelStream()
    .filter(condition)
    .map(transformation)
    .collect(Collectors.toList());
// Automatically thread-safe with concurrent collectors
```

---

## Advanced Collectors

### 1. **`toConcurrentMap()`**
```java
ConcurrentMap<String, Integer> map = stream.parallel()
    .collect(Collectors.toConcurrentMap(
        String::length,
        String::hashCode,
        (v1, v2) -> v1
    ));
```

### 2. **Custom Downstream Collectors**
```java
// Group by department, keep only unique names
Map<String, Set<String>> uniqueNamesByDept = employees.stream()
    .collect(Collectors.groupingBy(
        Employee::getDepartment,
        Collectors.mapping(
            Employee::getName,
            Collectors.toSet()
        )
    ));
```

---

## Common Patterns

### 1. **Extract a List of Property**
```java
List<String> names = people.stream()
    .map(Person::getName)
    .collect(Collectors.toList());
```

### 2. **Extract a Set of Property**
```java
Set<String> departments = employees.stream()
    .map(Employee::getDepartment)
    .collect(Collectors.toSet());
```

### 3. **Create Map from Objects**
```java
Map<Integer, Person> idToPerson = people.stream()
    .collect(Collectors.toMap(
        Person::getId,
        Function.identity()
    ));
```

### 4. **Group and Count**
```java
Map<String, Long> countByCategory = items.stream()
    .collect(Collectors.groupingBy(
        Item::getCategory,
        Collectors.counting()
    ));
```

### 5. **Group and Sum**
```java
Map<String, Integer> sumByCategory = items.stream()
    .collect(Collectors.groupingBy(
        Item::getCategory,
        Collectors.summingInt(Item::getQuantity)
    ));
```

---

## Summary

| Collector | Purpose | Example |
|-----------|---------|---------|
| `toList()` | Collect to List | `collect(Collectors.toList())` |
| `toSet()` | Collect to Set | `collect(Collectors.toSet())` |
| `toMap()` | Collect to Map | `collect(Collectors.toMap(k, v))` |
| `joining()` | Concatenate Strings | `collect(Collectors.joining(", "))` |
| `summingInt()` | Sum of int values | `collect(Collectors.summingInt(obj::getInt))` |
| `averagingInt()` | Average of int values | `collect(Collectors.averagingInt(obj::getInt))` |
| `summarizingInt()` | Statistics | `collect(Collectors.summarizingInt(obj::getInt))` |
| `groupingBy()` | Group elements | `collect(Collectors.groupingBy(obj::getKey))` |
| `partitioningBy()` | Split into two groups | `collect(Collectors.partitioningBy(predicate))` |
| `mapping()` | Transform while collecting | `collect(Collectors.mapping(obj::transform, toList()))` |
| `filtering()` | Filter while collecting | `collect(Collectors.filtering(predicate, toList()))` |
| `collectingAndThen()` | Post-collection transform | `collect(Collectors.collectingAndThen(toList(), Collections::unmodifiableList))` |

---

## The Golden Rule

> **"`collect()` is the Swiss Army knife of stream termination – use it when you need to accumulate results into a mutable container. Think of it as 'pouring' your stream into a bucket of your choice."**

```java
// Visual flow:
Stream: [A] [B] [C] [D] [E]
         ↓   ↓   ↓   ↓   ↓
collect: +   +   +   +   +  → Container
         └─────────────────┘
         Result: Collection/Map/String/etc.

// For grouping:
Stream: [Item1] [Item2] [Item3] [Item4]
         ↓       ↓       ↓       ↓
group:  CategoryA  CategoryB  CategoryA  CategoryB
         └─────────┘    └─────────┘
         Map: {A: [Item1, Item3], B: [Item2, Item4]}
```

**Remember: Collect = Gather stream elements into a container** 📦