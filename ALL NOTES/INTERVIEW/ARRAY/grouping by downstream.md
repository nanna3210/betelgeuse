---
notion_page_id: 3f5db6aa-17a8-8188-8c0a-fb1541121a43
---
# Java Streams `groupingBy()` and Downstream Collectors

## Basic Example

```java
Map<String, List<String>> collect =

    words.stream()

         .collect(Collectors.groupingBy(

             x -> x.substring(0, 1),

             TreeMap::new,

             Collectors.toList()

         ));

```
### Output

```java
{

    a = [apple, ant],

    b = [ball, bat]

}
```

---

# Understanding the Three Parameters

```java
Collectors.groupingBy(

    classifier,

    mapFactory,

    downstreamCollector

)
```

|Parameter|Purpose|
|---|---|
|`classifier`|Determines the group key|
|`mapFactory`|Determines which `Map` implementation to use|
|`downstreamCollector`|Determines how each group's values are collected|

Example:

```java
Collectors.groupingBy(

    x -> x.substring(0, 1),

    TreeMap::new,

    Collectors.toList()

)
```

means:

Group by first character,

store groups in a TreeMap,

store elements of each group in a List.

---

# Is `Collectors.toList()` Necessary?

Not always.

This:

```java
Collectors.groupingBy(

    x -> x.substring(0, 1),

    TreeMap::new

)
```

is equivalent to:

```java
Collectors.groupingBy(

    x -> x.substring(0, 1),

    TreeMap::new,

    Collectors.toList()

)
```

because `toList()` is the default downstream collector.

---

# What Is a Downstream Collector?

Consider:

```java
Map<String, List<String>> result

```
``

The result consists of:

```java
Map<String, List<String>>

      │          │

      │          └── Produced by downstream collector

      │

      └── Produced by groupingBy()

```
## Example

```java
{

    "a" -> ["apple", "ant"],

    "b" -> ["ball", "bat"]

}
```

### Who Creates the Map?

```java
groupingBy(...)
```

creates and populates:

```java
Map<String, ?>

```
or specifically:
```java

TreeMap<String, ?>
```

when using:
```java

TreeMap::new
```

### Who Creates the List?

```java
Collectors.toList()
```

creates:
```java

List<String>
```

for each group.

Therefore:
```java

Map<String, List<String>>


            ↑

            This is the downstream result.
```
The **downstream collector controls the value type of the map**.

---

# Mental Model

```java
groupingBy(KEY, DOWNSTREAM_COLLECTOR)

produces:

Map<Key, DownstreamResult>

```
---

# Different Downstream Collectors

## 1. `toList()`

```java
Map<String, List<String>> result =

    words.stream()

         .collect(Collectors.groupingBy(

             x -> x.substring(0, 1),

             Collectors.toList()

         ));
```

Output:

```java
{

    a = [apple, ant],

    b = [ball, bat]

}
```

Result Type:

```java
Map<String, List<String>>
```

---

## 2. `toCollection(LinkedList::new)`

Collect into a `LinkedList`.

```java
Map<String, LinkedList<String>> result =

    words.stream()

         .collect(Collectors.groupingBy(

             x -> x.substring(0, 1),

             Collectors.toCollection(LinkedList::new)

         ));
```

Result Type:

```java
Map<String, LinkedList<String>>
```

``

---

## 3. `toSet()`

Collect into a `Set`.

```java
Map<String, Set<String>> result =

    words.stream()

         .collect(Collectors.groupingBy(

             x -> x.substring(0, 1),

             Collectors.toSet()

         ));
```

Result Type:

```java
Map<String, Set<String>>

Duplicates are removed.

Example:

Input:

[apple, apple, ant]

Output:

{

    a = [apple, ant]

}

```
---

## 4. `toCollection(HashSet::new)`

Explicitly collect into a `HashSet`.

```java
Map<String, HashSet<String>> result =

    words.stream()

         .collect(Collectors.groupingBy(

             x -> x.substring(0, 1),

             Collectors.toCollection(HashSet::new)

         ));
```

Result Type:

```java
Map<String, HashSet<String>>

```
---

## 5. `toCollection(TreeSet::new)`

Collect into a sorted set.

```java
Map<String, TreeSet<String>> result =

    words.stream()

         .collect(Collectors.groupingBy(

             x -> x.substring(0, 1),

             Collectors.toCollection(TreeSet::new)

         ));
```

Output:

```java
{

    a = [ant, apple],

    b = [ball, bat]

}
```

Result Type:

```java
Map<String, TreeSet<String>>
```

``

---

## 6. `counting()`

Instead of storing elements, count them.

```java
Map<String, Long> result =

    words.stream()

         .collect(Collectors.groupingBy(

             x -> x.substring(0, 1),

             Collectors.counting()

         ));
```

Output:

```java
{

    a = 2,

    b = 2

}
```

Result Type:

```java
Map<String, Long>
```

---

## 7. `joining()`

Combine strings.

```java
Map<String, String> result =

    words.stream()

         .collect(Collectors.groupingBy(

             x -> x.substring(0, 1),

             Collectors.joining(", ")

         ));
```

Output:

```java
{

    a = "apple, ant",

    b = "ball, bat"

}
```

Result Type:
```java
Map<String, String>
```

---

## 8. `toMap()`

Create a map inside each group.

### Input

```java
List<String> words =

    List.of("apple", "ant", "ball");

### Code

Map<String, Map<String, Integer>> result =

    words.stream()

         .collect(Collectors.groupingBy(

             x -> x.substring(0, 1),

             Collectors.toMap(

                 w -> w,

                 String::length

             )

         ));

### Output

{

    a = {

        apple = 5,

        ant = 3

    },

    b = {

        ball = 4

    }

}

Result Type:

Map<String, Map<String, Integer>>

```
---

# Key Interview Question

### What does the downstream collector decide?

The downstream collector decides the type of value stored for each group.
```java
groupingBy(KEY, DOWNSTREAM)

becomes:

Map<Key, DownstreamResult>

Examples:

groupingBy(..., toList())

↓

Map<Key, List<T>>

groupingBy(..., toSet())

↓

Map<Key, Set<T>>

groupingBy(..., counting())

``

↓

Map<Key, Long>

groupingBy(..., joining())

↓

Map<Key, String>

``

groupingBy(..., toMap(...))

↓

Map<Key, Map<K, V>>

---

# One-Line Summary

groupingBy() creates the outer Map.

```




The downstream collector creates the value stored against each key in that Map.

or

Map<Key, DownstreamResult>

        ↑

        Produced by the downstream collector.