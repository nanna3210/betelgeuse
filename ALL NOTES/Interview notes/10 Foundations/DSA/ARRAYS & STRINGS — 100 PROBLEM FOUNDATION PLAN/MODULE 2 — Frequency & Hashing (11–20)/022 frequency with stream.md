---
notion_page_id: 3f5db6aa-17a8-81fe-9746-ec98ec9bc2be
---
Great question Nanna 👍  
This **one pattern** is extremely powerful in Java Streams.

```java
Arrays.stream(arr)
      .collect(Collectors.groupingBy(... , Collectors.counting()))
```

It is basically used for **frequency counting**.

---

# 1️⃣ Basic Example – Count Frequency of Elements

### Problem

Count how many times each number appears.

```java
int[] arr = {1,2,3,2,4,1,2};
```

### Code

```java
Map<Integer, Long> map =
        Arrays.stream(arr)
              .boxed()
              .collect(Collectors.groupingBy(
                      x -> x,
                      Collectors.counting()
              ));

System.out.println(map);
```

### Output

```
{1=2, 2=3, 3=1, 4=1}
```

Meaning

|Element|Count|
|---|---|
|1|2|
|2|3|
|3|1|
|4|1|

---

# 2️⃣ Understanding the Pattern

```java
Collectors.groupingBy(classifier , downstream)
```

|Part|Meaning|
|---|---|
|classifier|How elements are grouped|
|downstream|What operation happens inside each group|

In our case:

```java
groupingBy(x -> x, counting())
```

Meaning:

```
Group numbers by their value
Then count how many are in each group
```

---

# 3️⃣ Step-by-Step Flow

Array

```
[1,2,3,2,4,1,2]
```

Stream flow

```
Array
  ↓
Stream
  ↓
boxed() → convert int → Integer
  ↓
groupingBy(x -> x)
  ↓
Groups formed
```

Groups:

```
1 → [1,1]
2 → [2,2,2]
3 → [3]
4 → [4]
```

Then

```
counting()
```

Result:

```
1 → 2
2 → 3
3 → 1
4 → 1
```

---

# 4️⃣ Real Interview Problems Using SAME Pattern

## 1️⃣ Find Duplicate Elements

```java
List<Integer> duplicates =
Arrays.stream(arr)
      .boxed()
      .collect(Collectors.groupingBy(x -> x, Collectors.counting()))
      .entrySet()
      .stream()
      .filter(e -> e.getValue() > 1)
      .map(Map.Entry::getKey)
      .toList();
```

Result

```
[1,2]
```

---

## 2️⃣ Find First Non-Repeating Element

```java
Integer firstUnique =
Arrays.stream(arr)
      .boxed()
      .collect(Collectors.groupingBy(x -> x, LinkedHashMap::new, Collectors.counting()))
      .entrySet()
      .stream()
      .filter(e -> e.getValue() == 1)
      .map(Map.Entry::getKey)
      .findFirst()
      .orElse(null);
```

---

## 3️⃣ Top K Frequent Elements

Example problem from **LeetCode**

```java
Arrays.stream(arr)
      .boxed()
      .collect(Collectors.groupingBy(x -> x, Collectors.counting()))
      .entrySet()
      .stream()
      .sorted(Map.Entry.<Integer,Long>comparingByValue().reversed())
      .limit(2)
      .map(Map.Entry::getKey)
      .toList();
```

---

## 4️⃣ Word Frequency

```java
String text = "apple banana apple mango banana apple";

Map<String, Long> freq =
Arrays.stream(text.split(" "))
      .collect(Collectors.groupingBy(
              x -> x,
              Collectors.counting()
      ));
```

Output

```
{apple=3, banana=2, mango=1}
```

---

# 5️⃣ Mental Model

Whenever you see **frequency problems**, think:

```
Stream
   ↓
groupingBy
   ↓
counting
   ↓
Map<Element , Frequency>
```

```
element → frequency
```

---

# 6️⃣ Visual Diagram

```
Array
[1,2,3,2,4,1,2]

        STREAM
           ↓
      groupingBy
           ↓
 ┌─────────┬─────────┐
 │ element │ count   │
 ├─────────┼─────────┤
 │   1     │   2     │
 │   2     │   3     │
 │   3     │   1     │
 │   4     │   1     │
 └─────────┴─────────┘
```

---

# 7️⃣ Interview Ready Answer

> `Collectors.groupingBy()` groups elements based on a classifier function, and `Collectors.counting()` counts the number of elements in each group.  
> Together they create a **frequency map**.

Example:

```java
Map<Integer, Long> freq =
Arrays.stream(arr)
      .boxed()
      .collect(Collectors.groupingBy(x -> x, Collectors.counting()));
```

Time Complexity

```
O(n)
```

Space Complexity

```
O(n)
```

---

✅ If you want, I can also show you **the 7 most important `groupingBy()` patterns** that solve **70% of stream interview questions** (including `mapping`, `filtering`, `collectingAndThen`, `maxBy`, `minBy`, `partitioningBy`).  
They appear **very frequently in senior Java interviews**.