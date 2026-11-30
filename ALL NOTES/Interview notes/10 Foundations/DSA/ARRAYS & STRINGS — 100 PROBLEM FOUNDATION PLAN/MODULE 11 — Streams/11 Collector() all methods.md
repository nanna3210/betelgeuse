---
notion_page_id: 3f5db6aa-17a8-81de-a19e-e2991fc91ce1
---
Great question, Nanna. This is exactly the level where **Streams become clear internally**.  
We’ll go step-by-step.

---

# 1️⃣ All Forms of `collect()`

There are **two overloads** of `collect()` in `Stream`.

```java
<R, A> R collect(Collector<? super T, A, R> collector)
```

and

```java
<R> R collect(
        Supplier<R> supplier,
        BiConsumer<R, ? super T> accumulator,
        BiConsumer<R, R> combiner)
```

---

# 2️⃣ Form 1 — Using a `Collector`

Most common usage.

```java
List<Integer> list =
        nums.stream()
            .collect(Collectors.toList());
```

### What happens internally

```text
Supplier    → new ArrayList<>()
Accumulator → List.add(element)
Combiner    → List.addAll(otherList)
Finisher    → identity
```

Java already packaged these **inside `Collectors.toList()`**.

---

# 3️⃣ Form 2 — Manual Collect (No Collector)

You can **build the container yourself**.

Example: create a `List`.

```java
List<Integer> list =
        nums.stream()
            .collect(
                ArrayList::new,      // Supplier
                List::add,           // Accumulator
                List::addAll         // Combiner
            );
```

### Meaning

|Parameter|Purpose|
|---|---|
|Supplier|creates container|
|Accumulator|adds element|
|Combiner|merges containers|

---

### Internal Flow

```mermaid
flowchart LR
    A[Stream Elements] --> B[Supplier: new ArrayList]
    B --> C[Accumulator: add element]
    C --> D[Combiner: addAll]
    D --> E[Final List]
```

---

# 4️⃣ Example — Build a `Set` manually

Instead of

```java
Set<Integer> set = nums.stream().collect(Collectors.toSet());
```

Manual version

```java
Set<Integer> set =
        nums.stream()
            .collect(
                HashSet::new,
                Set::add,
                Set::addAll
            );
```

---

# 5️⃣ Example — Build a String (joining)

Instead of

```java
String result =
        words.stream()
             .collect(Collectors.joining(","));
```

Manual version

```java
String result =
        words.stream()
             .collect(
                StringBuilder::new,
                (sb, s) -> sb.append(s).append(","),
                StringBuilder::append
             )
             .toString();
```

---

# 6️⃣ How `Collectors.toList()` is Built Internally

Roughly equivalent to:

```java
Collector<T, ?, List<T>> toList() {

    return new Collector<T, List<T>, List<T>>() {

        public Supplier<List<T>> supplier() {
            return ArrayList::new;
        }

        public BiConsumer<List<T>, T> accumulator() {
            return List::add;
        }

        public BinaryOperator<List<T>> combiner() {
            return (left, right) -> {
                left.addAll(right);
                return left;
            };
        }

        public Function<List<T>, List<T>> finisher() {
            return Function.identity();
        }
    };
}
```

---

# 7️⃣ All Core Methods Inside `Collectors`

Now the **important part you asked**.

Below are the **major collector methods**.

---

# 📦 Collection Collectors

|Method|Takes|Produces|
|---|---|---|
|`toList()`|nothing|`List<T>`|
|`toSet()`|nothing|`Set<T>`|
|`toCollection(Supplier)`|collection supplier|`Collection<T>`|

Example

```java
List<Integer> list = stream.collect(Collectors.toList());
```

---

# 📦 Map Collectors

| Method                                       | Takes                 | Produces        |
| -------------------------------------------- | --------------------- | --------------- |
| `toMap(keyMapper,valueMapper)`               | key/value functions   | `Map<K,V>`      |
| `toMap(keyMapper,valueMapper,mergeFunction)` | merge logic           | `Map<K,V>`      |
| `toConcurrentMap()`                          | concurrent collectors | `ConcurrentMap` |

Example

```java
Map<Integer,String> map =
        names.stream()
             .collect(Collectors.toMap(
                    String::length,
                    s -> s
             ));
```

---

# 📦 Grouping Collectors

| Method                                         | Takes      | Produces         |
| ---------------------------------------------- | ---------- | ---------------- |
| `groupingBy(classifier)`                       | function   | `Map<K,List<T>>` |
| `groupingBy(classifier, downstream)`           | collector  | `Map<K,D>`       |
| `groupingBy(classifier,mapFactory,downstream)` | custom map | `Map<K,D>`       |

Example

```java
Map<Integer,List<String>> map =
        words.stream()
             .collect(Collectors.groupingBy(String::length));
```

---

# 📦 Partitioning

|Method|Takes|Produces|
|---|---|---|
|`partitioningBy(predicate)`|predicate|`Map<Boolean,List<T>>`|

Example

```java
Map<Boolean,List<Integer>> map =
        nums.stream()
            .collect(Collectors.partitioningBy(n -> n % 2 == 0));
```

---

# 📦 String Collectors

|Method|Takes|Produces|
|---|---|---|
|`joining()`|none|`String`|
|`joining(delimiter)`|delimiter|`String`|
|`joining(delimiter,prefix,suffix)`|formatting|`String`|

Example

```java
String result =
        words.stream()
             .collect(Collectors.joining(","));
```

---

# 📦 Numeric Collectors

|Method|Takes|Produces|
|---|---|---|
|`counting()`|none|`Long`|
|`summingInt()`|mapper|`Integer`|
|`summingLong()`|mapper|`Long`|
|`summingDouble()`|mapper|`Double`|
|`averagingInt()`|mapper|`Double`|

Example

```java
int sum =
        nums.stream()
            .collect(Collectors.summingInt(n -> n));
```

---

# 📦 Statistics Collectors

|Method|Produces|
|---|---|
|`summarizingInt()`|`IntSummaryStatistics`|
|`summarizingLong()`|`LongSummaryStatistics`|
|`summarizingDouble()`|`DoubleSummaryStatistics`|

Example

```java
IntSummaryStatistics stats =
        nums.stream()
            .collect(Collectors.summarizingInt(n -> n));
```

---

# 📦 Mapping Collectors

|Method|Purpose|
|---|---|
|`mapping()`|transform inside collector|
|`flatMapping()`|flatten inside collector|
|`filtering()`|filter inside collector|

Example

```java
groupingBy(
    Person::getCity,
    mapping(Person::getName, toList())
)
```

---

# 📦 Reducing Collectors

|Method|Produces|
|---|---|
|`reducing()`|reduction result|
|`maxBy()`|Optional|
|`minBy()`|Optional|

---

# 8️⃣ Mental Model of `collect()`

```mermaid
flowchart LR
A[Stream Elements]

A --> B[Supplier creates container]

B --> C[Accumulator adds elements]

C --> D[Combiner merges partial results]

D --> E[Finisher produces result]
```

---

# 🎯 Interview Ready Answer

**What are the forms of `collect()`?**

1️⃣ `collect(Collector)`  
2️⃣ `collect(Supplier, Accumulator, Combiner)`

**Collectors internally define**

- Supplier
    
- Accumulator
    
- Combiner
    
- Finisher
    

---

# ⚠️ Important Interview Trap

**Question**

Why does `collect()` need a **combiner**?

**Answer**

Because **parallel streams produce multiple partial containers**, and the combiner merges them.

---

✅ Next, since you're mastering Streams, the **next very important thing** is:

### 🔥 `groupingBy()` Deep Internal Working

Including

```
groupingBy(classifier)
groupingBy(classifier, downstream)
groupingBy(classifier, mapFactory, downstream)
```

This is **one of the most powerful parts of Java Streams** and appears in **almost every real project**.