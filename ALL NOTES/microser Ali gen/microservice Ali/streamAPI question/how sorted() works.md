The `sorted()` method in Java Streams is an **intermediate operation** that returns a stream consisting of elements sorted according to natural order or a custom comparator.

## Basic Usage

### 1. **Natural Order** (for `Comparable` types)
```java
List<Integer> numbers = List.of(3, 1, 4, 1, 5, 9);
List<Integer> sorted = numbers.stream()
    .sorted()
    .collect(Collectors.toList());
// Result: [1, 1, 3, 4, 5, 9]
```

### 2. **Custom Comparator**
```java
// Descending order
List<Integer> sortedDesc = numbers.stream()
    .sorted(Comparator.reverseOrder())
    .collect(Collectors.toList());
// Result: [9, 5, 4, 3, 1, 1]

// Custom logic
List<String> words = List.of("apple", "kiwi", "banana");
List<String> sortedByLength = words.stream()
    .sorted(Comparator.comparingInt(String::length))
    .collect(Collectors.toList());
// Result: [kiwi, apple, banana]
```

## How It Works Internally

1. **Stateful operation**: `sorted()` maintains state (accumulates all elements internally)
2. **Lazy evaluation**: It doesn't sort until a terminal operation is called
3. **Buffering**: All elements are collected into an array internally
4. **Sorting algorithm**: Uses `Arrays.sort()` which is a **Dual-Pivot Quicksort** for primitives and **TimSort** (modified mergesort) for objects

```java
// Simplified internal flow:
stream.sorted()  // Doesn't sort yet
      .limit(3)  // Still doesn't sort
      .collect(Collectors.toList()); // NOW it sorts all elements, then limits

// Note: Despite limit(3), sorted() must process ALL elements first
```

## Important Performance Considerations

### ❌ **Inefficient with `limit()`**
```java
// This still sorts ALL 1 million elements!
List<Integer> top3 = hugeList.stream()
    .sorted(Comparator.reverseOrder())
    .limit(3)
    .collect(Collectors.toList()); // O(n log n) - sorts everything
```

### ✅ **Better alternative for top/bottom N**
```java
// Use PriorityQueue for O(n log k) instead
List<Integer> top3 = hugeList.stream()
    .collect(Collectors.collectingAndThen(
        Collectors.toCollection(() -> new PriorityQueue<>(Comparator.reverseOrder())),
        pq -> {
            List<Integer> result = new ArrayList<>();
            while (!pq.isEmpty()) result.add(pq.poll());
            return result;
        }
    ));
```

## Sorting Complex Objects

```java
class Person {
    String name;
    int age;
    // constructor, getters...
}

List<Person> people = List.of(
    new Person("Alice", 30),
    new Person("Bob", 25),
    new Person("Charlie", 35)
);

// By age
List<Person> byAge = people.stream()
    .sorted(Comparator.comparingInt(Person::getAge))
    .collect(Collectors.toList());

// By name then age (chaining)
List<Person> sorted = people.stream()
    .sorted(Comparator.comparing(Person::getName)
                      .thenComparingInt(Person::getAge))
    .collect(Collectors.toList());
```

## Parallel Streams with `sorted()`

```java
// Parallel sorting uses ForkJoinPool
List<Integer> sorted = parallelList.parallelStream()
    .sorted()
    .collect(Collectors.toList()); // Still merges results correctly
```

## When `sorted()` Throws `ClassCastException`

```java
class NonComparable {}
List<NonComparable> list = List.of(new NonComparable(), new NonComparable());
list.stream()
    .sorted()  // ❌ ClassCastException - not Comparable
    .collect(Collectors.toList());

// Fix: Provide a comparator
list.stream()
    .sorted(Comparator.comparing(System::identityHashCode))
    .collect(Collectors.toList());
```

## Key Takeaways

| Aspect | Detail |
|--------|--------|
| **Time Complexity** | O(n log n) for most cases |
| **Space Complexity** | O(n) - creates internal array copy |
| **Ordering** | Stable sort (equal elements keep original order) |
| **State** | Stateful intermediate operation |
| **Evaluation** | Lazy - only executes at terminal operation |
| **Parallel** | Works but may not be worth overhead |

# Creating Comparator with Lambda for `sorted()`

## Basic Syntax

```java
// Traditional anonymous class
sorted(new Comparator<Integer>() {
    @Override
    public int compare(Integer a, Integer b) {
        return a.compareTo(b);
    }
});

// Lambda expression
sorted((a, b) -> a.compareTo(b));

// Method reference (shortest)
sorted(Integer::compareTo);
```

## Common Comparator Patterns

### 1. **Simple Comparisons**

```java
// Ascending
list.stream().sorted((a, b) -> a - b);

// Descending
list.stream().sorted((a, b) -> b - a);

// Using Comparator helper methods
list.stream().sorted(Comparator.comparing(String::length));
list.stream().sorted(Comparator.comparingInt(Person::getAge));
```

### 2. **Multiple Fields (Chaining)**

```java
// Sort by age, then by name
people.stream()
    .sorted(Comparator.comparingInt(Person::getAge)
                      .thenComparing(Person::getName))
    .collect(Collectors.toList());

// Custom lambda for chaining
people.stream()
    .sorted((p1, p2) -> {
        int ageCompare = Integer.compare(p1.getAge(), p2.getAge());
        if (ageCompare != 0) return ageCompare;
        return p1.getName().compareTo(p2.getName());
    })
    .collect(Collectors.toList());
```

### 3. **Null Handling**

```java
// Nulls first
list.stream()
    .sorted(Comparator.nullsFirst(Comparator.naturalOrder()));

// Nulls last with lambda
list.stream()
    .sorted((a, b) -> {
        if (a == null && b == null) return 0;
        if (a == null) return 1;  // nulls last
        if (b == null) return -1;
        return a.compareTo(b);
    });
```

### 4. **Custom Comparison Logic**

```java
// Sort by string length, then alphabetically
List<String> words = Arrays.asList("apple", "kiwi", "strawberry", "pear");
words.stream()
    .sorted((s1, s2) -> {
        int lenCompare = Integer.compare(s1.length(), s2.length());
        if (lenCompare != 0) return lenCompare;
        return s1.compareTo(s2);
    })
    .collect(Collectors.toList());
// Result: [pear, kiwi, apple, strawberry]
```

### 5. **Using Comparator Factory Methods**

```java
// Comparing with custom key extractor
sorted(Comparator.comparing(s -> s.length()));

// Comparing with method reference
sorted(Comparator.comparing(String::length));

// Reversed order
sorted(Comparator.comparing(String::length).reversed());

// Then comparing
sorted(Comparator.comparing(Person::getName)
                 .thenComparing(Person::getAge));
```

---

# Practice Questions

## Question 1: Sort Products
```java
class Product {
    String name;
    double price;
    int rating;
    // constructor, getters, toString()
}

List<Product> products = Arrays.asList(
    new Product("Laptop", 999.99, 4),
    new Product("Phone", 599.99, 5),
    new Product("Tablet", 299.99, 3),
    new Product("Monitor", 199.99, 4)
);
```
**Tasks:**
1. Sort products by price (lowest to highest)
2. Sort products by rating (highest first), then by price (lowest first)
3. Sort products by name length, then alphabetically

---

## Question 2: Sort Students
```java
class Student {
    String name;
    int grade; // 0-100
    int age;
    // constructor, getters, toString()
}

List<Student> students = Arrays.asList(
    new Student("Alice", 85, 20),
    new Student("Bob", 92, 19),
    new Student("Charlie", 78, 21),
    new Student("Diana", 95, 20),
    new Student("Eve", 85, 22)
);
```
**Tasks:**
1. Sort by grade (descending), then by age (ascending)
2. Sort by grade (descending), then by name (alphabetically)
3. Sort by age, then by grade (descending), then by name

---

## Question 3: Transaction Processing
```java
class Transaction {
    String id;
    LocalDate date;
    double amount;
    String category;
    // constructor, getters, toString()
}

List<Transaction> transactions = Arrays.asList(
    new Transaction("T1", LocalDate.of(2024, 1, 15), 150.50, "Food"),
    new Transaction("T2", LocalDate.of(2024, 1, 10), 45.00, "Transport"),
    new Transaction("T3", LocalDate.of(2024, 1, 20), 320.00, "Shopping"),
    new Transaction("T4", LocalDate.of(2024, 2, 5), 89.99, "Food"),
    new Transaction("T5", LocalDate.of(2024, 1, 15), 200.00, "Shopping")
);
```
**Tasks:**
1. Sort by date (newest first), then by amount (highest first)
2. Sort by category, then by amount (descending)
3. Sort by month (extracted from date), then by amount

---

## Question 4: Complex Sorting with Custom Logic
```java
class Employee {
    String name;
    String department;
    int salary;
    double performanceScore;
    // constructor, getters, toString()
}
```
**Tasks:**
1. Sort employees by department, then by salary (descending), then by performance score
2. Sort by performance score (descending), but if score is equal, sort by salary (descending)
3. Sort by department, then by name, but with custom ordering: "Engineering" should come first, then "Sales", then "HR"

---

## Question 5: String Manipulation
```java
List<String> words = Arrays.asList(
    "apple", "banana", "cherry", "date", 
    "elderberry", "fig", "grape", "honeydew"
);
```
**Tasks:**
1. Sort by length, then alphabetically (for same length)
2. Sort by count of vowels, then by length
3. Sort by last character, then by first character

---

## Solutions (Check after attempting)

<details>
<summary><b>Click for Solutions</b></summary>

### Q1 Solutions:
```java
// 1. Price ascending
products.stream()
    .sorted(Comparator.comparingDouble(Product::getPrice))
    .collect(Collectors.toList());

// 2. Rating descending, then price ascending
products.stream()
    .sorted(Comparator.comparingInt(Product::getRating)
                     .reversed()
                     .thenComparingDouble(Product::getPrice))
    .collect(Collectors.toList());

// 3. Name length, then alphabetically
products.stream()
    .sorted(Comparator.comparingInt((Product p) -> p.getName().length())
                     .thenComparing(Product::getName))
    .collect(Collectors.toList());
```

### Q2 Solutions:
```java
// 1. Grade desc, age asc
students.stream()
    .sorted(Comparator.comparingInt(Student::getGrade)
                     .reversed()
                     .thenComparingInt(Student::getAge))
    .collect(Collectors.toList());

// 2. Grade desc, name asc
students.stream()
    .sorted((s1, s2) -> {
        int gradeCompare = Integer.compare(s2.getGrade(), s1.getGrade());
        if (gradeCompare != 0) return gradeCompare;
        return s1.getName().compareTo(s2.getName());
    })
    .collect(Collectors.toList());

// 3. Age asc, grade desc, name asc
students.stream()
    .sorted(Comparator.comparingInt(Student::getAge)
                     .thenComparing(Comparator.comparingInt(Student::getGrade).reversed())
                     .thenComparing(Student::getName))
    .collect(Collectors.toList());
```

### Q3 Solutions:
```java
// 1. Date newest first, amount highest first
transactions.stream()
    .sorted(Comparator.comparing(Transaction::getDate)
                     .reversed()
                     .thenComparing(Comparator.comparingDouble(Transaction::getAmount).reversed()))
    .collect(Collectors.toList());

// 2. Category, then amount descending
transactions.stream()
    .sorted(Comparator.comparing(Transaction::getCategory)
                     .thenComparing(Comparator.comparingDouble(Transaction::getAmount).reversed()))
    .collect(Collectors.toList());

// 3. Month, then amount
transactions.stream()
    .sorted(Comparator.comparing((Transaction t) -> t.getDate().getMonth())
                     .thenComparingDouble(Transaction::getAmount))
    .collect(Collectors.toList());
```

### Q4 Solutions:
```java
// 1. Department asc, salary desc, performance desc
employees.stream()
    .sorted(Comparator.comparing(Employee::getDepartment)
                     .thenComparing(Comparator.comparingInt(Employee::getSalary).reversed())
                     .thenComparing(Comparator.comparingDouble(Employee::getPerformanceScore).reversed()))
    .collect(Collectors.toList());

// 2. Performance desc, then salary desc
employees.stream()
    .sorted(Comparator.comparingDouble(Employee::getPerformanceScore)
                     .reversed()
                     .thenComparing(Comparator.comparingInt(Employee::getSalary).reversed()))
    .collect(Collectors.toList());

// 3. Custom department order
List<String> deptOrder = Arrays.asList("Engineering", "Sales", "HR");
employees.stream()
    .sorted(Comparator.comparing((Employee e) -> deptOrder.indexOf(e.getDepartment()))
                     .thenComparing(Employee::getName))
    .collect(Collectors.toList());
```

### Q5 Solutions:
```java
// 1. Length, then alphabetically
words.stream()
    .sorted(Comparator.comparingInt(String::length)
                     .thenComparing(Comparator.naturalOrder()))
    .collect(Collectors.toList());

// 2. Vowel count, then length
words.stream()
    .sorted(Comparator.comparingLong((String s) -> s.chars()
                                                    .filter(c -> "aeiou".indexOf(c) >= 0)
                                                    .count())
                     .thenComparingInt(String::length))
    .collect(Collectors.toList());

// 3. Last char, then first char
words.stream()
    .sorted(Comparator.comparing((String s) -> s.charAt(s.length() - 1))
                     .thenComparing(s -> s.charAt(0)))
    .collect(Collectors.toList());
```
</details>

---

## Key Lambda Comparator Tips

| Use Case | Lambda Expression |
|----------|-------------------|
| **Ascending** | `(a, b) -> a.compareTo(b)` |
| **Descending** | `(a, b) -> b.compareTo(a)` |
| **Numeric asc** | `(a, b) -> Integer.compare(a, b)` |
| **Numeric desc** | `(a, b) -> Integer.compare(b, a)` |
| **Multiple fields** | Chain with `thenComparing()` |
| **Null safety** | Use `Comparator.nullsFirst()` or `nullsLast()` |
| **Complex logic** | Use lambda with if-else conditions |

Practice these patterns to become comfortable with functional sorting in Java! 🚀

