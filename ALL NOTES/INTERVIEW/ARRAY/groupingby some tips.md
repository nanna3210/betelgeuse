---
notion_page_id: 3f5db6aa-17a8-815b-ad07-fbd322695572
---
Great question. The **downstream collector** determines the type of value stored for each group.

Think of it as:

Map<Key, Value>

The `groupingBy()` decides the **Key**, and the downstream collector decides the **Value**.

---

## 1. Collect into a LinkedList

By default:

Collectors.toList()

returns a `List` implementation (typically an `ArrayList`, but not guaranteed).

If you specifically want `LinkedList`:

```java
Map<String, LinkedList<String>> result =

    words.stream()

         .collect(Collectors.groupingBy(

             x -> x.substring(0, 1),

             Collectors.toCollection(LinkedList::new)

         ));

```
Result:

```text
{

  a = LinkedList[apple, ant],

  b = LinkedList[ball, bat]

}

```
---

## 2. Collect into a HashSet

If you want duplicates removed:

```java
Map<String, Set<String>> result =

    words.stream()

         .collect(Collectors.groupingBy(

             x -> x.substring(0, 1),

             Collectors.toSet()

         ));

```
``

Or explicitly a `HashSet`:

```java
Map<String, HashSet<String>> result =

    words.stream()

         .collect(Collectors.groupingBy(

             x -> x.substring(0, 1),

             Collectors.toCollection(HashSet::new)

         ));
```

Example:

["apple", "apple", "ant"]

becomes

```java
{

  a=[apple, ant]

}

```
---

## 3. Collect into a TreeSet

Useful when you want sorting:

```java
Map<String, TreeSet<String>> result =

    words.stream()

         .collect(Collectors.groupingBy(

             x -> x.substring(0, 1),

             Collectors.toCollection(TreeSet::new)

         ))
```

Result:

```text
{

  a=[ant, apple],

  b=[ball, bat]

}
```

(sorted alphabetically)

---

## 4. Can we collect into a HashMap?

Yes, but then each group must produce a **Map**, not a collection.

Suppose:

```java
List<String> words =

    List.of("apple", "ant", "ball");

and you want:

{

   a={apple=5, ant=3},

   b={ball=4}

}
```

Then:



   ```java
   Map<String, Map<String, Integer>> result =
   words.stream()

         .collect(Collectors.groupingBy(

             x -> x.substring(0, 1),

             Collectors.toMap(

                 w -> w,

                 String::length

             )

         ));

   ```
Here:

- outer `groupingBy` creates groups
- inner `toMap` creates a map inside each group

---

## 5. Another common pattern: counting

Instead of storing all elements:

```java
Map<String, Long> result =

    words.stream()

         .collect(Collectors.groupingBy(

             x -> x.substring(0, 1),

             Collectors.counting()

         ));

Result:

{

  a=2,

  b=1

}

```
---

## Mental Model

```java
groupingBy(

    classifier,

    downstream

)
```

``

For each group:

|Downstream Collector|Result Type|
|---|---|
|`toList()`|`List<T>`|
|`toCollection(LinkedList::new)`|`LinkedList<T>`|
|`toSet()`|`Set<T>`|
|`toCollection(HashSet::new)`|`HashSet<T>`|
|`toCollection(TreeSet::new)`|`TreeSet<T>`|
|`counting()`|`Long`|
|`joining()`|`String`|
|`toMap()`|`Map<K,V>`|

So the real power of `groupingBy()` is that **the value type is completely controlled by the downstream collector**. That's why the third parameter exists. Without it, Java simply defaults to:

Collectors.toList()

for each group.