---
notion_page_id: 3f5db6aa-17a8-8178-9b6d-fca7daa89769
---
# 006. Count occurrences of a number

## Summary
Count how many times a target appears in an array.

## Pattern
Linear scan.

## Approach
Increment a counter each time you see the target.

## Step-by-Step
1. Initialize `count = 0`.
2. For each element, if it equals target, increment count.
3. Return count.

## Example
Input: `[2, 3, 2, 5, 2]`, target = 2
Output: `3`

## Code Skeleton (Java)
```java
int countOccurrences(int[] arr, int target) {
    int count = 0;
    for (int x : arr) {
        if (x == target) count++;
    }
    return count;
}
```

## Complexity
- Time: O(n)
- Space: O(1)

## Diagram
```mermaid
flowchart LR
  A[Scan array] --> B{value == target?}
  B -->|Yes| C[Increment count]
  B -->|No| D[Continue]
```

```java 
  
public class NannaTest {  
    public static void main ( String[] args ) {  
       int nums[] = { 2 , 3 , 5 , 2 , 6 , 7 , 2 , 6 };  
       int target = 2;  
       int count = 0;  
       for ( int i = 0 ; i <nums.length -1  ; i++ ) {  
          if ( nums[ i ] == target ) {  
             count++;  
          }  
       }  
       System.out.println ("frequency of the number " + target + " is - " + count );  
       }  
}
```

# another method using hasMap
```java
  
public class NannaTest {  
    public static void main ( String[] args ) {  
       int nums[] = { 2 , 3 , 5 , 2 , 6 , 7 , 2 , 6 };  
             
HashMap < Integer, Integer > frequencymap = new HashMap <> ();  
       for ( int i = 0 ; i <nums.length   ; i++ ) {  
          if ( frequencymap.containsKey ( nums[ i ] ) ) {  
             frequencymap.put ( nums[ i ] , frequencymap.get ( nums[ i ] ) + 1 );  
          }  
          else {  
             frequencymap.put ( nums[ i ] , 1 );  
          }  
          }  
       System.out.println (frequencymap);  
       }  
}
```


You want to **count the frequency of each element in the array and store it in a `HashMap<Integer, Integer>`** where:

- **Key → array element**
    
- **Value → frequency (count of occurrences)**
    

Example array:

```java
int nums[] = { 2 , 3 , 5 , 2 , 6 , 7 , 2 , 6 };
```

Expected map:

```
2 -> 3
3 -> 1
5 -> 1
6 -> 2
7 -> 1
```

---

# 1️⃣ Basic Approach (Loop + HashMap)

### Idea

For each element:

- If it **already exists in the map → increase count**
    
- If **not → put count = 1**
    

### Code

```java
import java.util.HashMap;

public class Main {

    public static void main(String[] args) {

        int nums[] = {2,3,5,2,6,7,2,6};

        HashMap<Integer, Integer> frequencyMap = new HashMap<>();

        for(int num : nums) {

            if(frequencyMap.containsKey(num)) {
                frequencyMap.put(num, frequencyMap.get(num) + 1);
            }
            else {
                frequencyMap.put(num, 1);
            }

        }

        System.out.println(frequencyMap);
    }
}
```

---

# 2️⃣ Cleaner Approach (Best Practice)

Java provides a **shorter way** using `getOrDefault()`.

### Code

```java
import java.util.HashMap;

public class Main {

    public static void main(String[] args) {

        int nums[] = {2,3,5,2,6,7,2,6};

        HashMap<Integer,Integer> frequencyMap = new HashMap<>();

        for(int num : nums) {
            frequencyMap.put(num, frequencyMap.getOrDefault(num, 0) + 1);
        }

        System.out.println(frequencyMap);
    }
}
```

### Output

```
{2=3, 3=1, 5=1, 6=2, 7=1}
```

---

# 3️⃣ Dry Run (Understanding the Philosophy)

|Step|Element|Map Before|Map After|
|---|---|---|---|
|1|2|{}|{2=1}|
|2|3|{2=1}|{2=1,3=1}|
|3|5|{2=1,3=1}|{2=1,3=1,5=1}|
|4|2|{2=1,3=1,5=1}|{2=2,3=1,5=1}|
|5|6|...|{2=2,3=1,5=1,6=1}|
|6|7|...|{2=2,3=1,5=1,6=1,7=1}|
|7|2|...|{2=3,3=1,5=1,6=1,7=1}|
|8|6|...|{2=3,3=1,5=1,6=2,7=1}|

---

# 4️⃣ Visual Idea

```
Array
---------------------------------
2  3  5  2  6  7  2  6
↑  ↑  ↑  ↑  ↑  ↑  ↑  ↑

Build HashMap

2 → 3
3 → 1
5 → 1
6 → 2
7 → 1
```

---

# 5️⃣ Time Complexity

|Operation|Complexity|
|---|---|
|Loop through array|**O(n)**|
|HashMap insertion|**O(1)** average|

✅ **Total = O(n)**

---

# 6️⃣ Real Interview Follow-ups

Once you have this **frequency map**, you can solve many problems:

1️⃣ **Find duplicates**

```
frequency > 1
```

2️⃣ **Find first non-repeating element**

```
frequency == 1
```

3️⃣ **Top K frequent elements**

4️⃣ **Majority element**

5️⃣ **Anagram problems**

---

# 7️⃣ Interview Ready Answer

> We use a **HashMap to store element frequency** where the key is the number and the value is the occurrence count.  
> While iterating through the array, we increment the count using `getOrDefault()`.  
> This approach gives **O(n) time complexity** with **O(n) space complexity**.

---

If you want, I can also show you a **very powerful trick used in FAANG interviews**:

**How to solve 10+ problems using this same frequency map pattern** (including **Top K frequent, Majority Element, First Unique, etc.)**.
# using stream 
You can compute the **frequency of elements using Java Streams** with `Collectors.groupingBy()`.

Let's see it step by step.

---

# 1️⃣ Stream Solution (Most Common Way)

```java
import java.util.*;
import java.util.stream.*;

public class Main {

    public static void main(String[] args) {

        int nums[] = {2,3,5,2,6,7,2,6};

        Map<Integer, Long> frequencyMap =
                Arrays.stream(nums)
                        .boxed()
                        .collect(Collectors.groupingBy(
                                num -> num,
                                Collectors.counting()
                        ));

        System.out.println(frequencyMap);
    }
}
```

### Output

```
{2=3, 3=1, 5=1, 6=2, 7=1}
```

---

# 2️⃣ Why `.boxed()` is Needed

`Arrays.stream(nums)` creates an **IntStream**.

But `groupingBy()` works with **objects**, not primitives.

So we convert:

```
IntStream → Stream<Integer>
```

```java
Arrays.stream(nums)
      .boxed()
```

---

# 3️⃣ Visual Flow of the Stream

```
Array
--------------------------------
[2,3,5,2,6,7,2,6]

Arrays.stream(nums)
        ↓

IntStream
2 3 5 2 6 7 2 6

.boxed()
        ↓

Stream<Integer>
2 3 5 2 6 7 2 6

groupingBy()
        ↓

Map
------------------
2 -> 3
3 -> 1
5 -> 1
6 -> 2
7 -> 1
```

---

# 4️⃣ If You Want `Integer` Frequency Instead of `Long`

`Collectors.counting()` returns **Long**.

If you want **Integer**:

```java
Map<Integer, Integer> frequencyMap =
        Arrays.stream(nums)
                .boxed()
                .collect(Collectors.groupingBy(
                        num -> num,
                        Collectors.summingInt(e -> 1)
                ));
```

Output:

```
{2=3, 3=1, 5=1, 6=2, 7=1}
```

---

# 5️⃣ Cleaner Version (Modern Java Style)

```java
Map<Integer, Long> frequencyMap =
        Arrays.stream(nums)
              .boxed()
              .collect(Collectors.groupingBy(
                      Function.identity(),
                      Collectors.counting()
              ));
```

`Function.identity()` means:

```
num -> num
```

---

# 6️⃣ Philosophy Behind `groupingBy`

Think of it like **SQL GROUP BY**.

### SQL Version

```sql
SELECT number, COUNT(*)
FROM nums
GROUP BY number;
```

### Java Stream Equivalent

```java
groupingBy(number, counting())
```

---

# 7️⃣ Interview Insight

This pattern appears frequently in:

- **Top K frequent elements**
    
- **Anagram grouping**
    
- **Frequency counting**
    
- **Word counting**
    
- **Log analysis**
    

---

# 8️⃣ Most Powerful Pattern (Memorize This)

```java
Arrays.stream(arr)
      .boxed()
      .collect(Collectors.groupingBy(
          Function.identity(),
          Collectors.counting()
      ));
```

This **one pattern solves many problems**.

---

If you want, I can also show you a **very powerful Stream trick** that **sorts elements by frequency (used in Top K Frequent Elements problem)** which is a **very common interview question.**


The **Frequency Map pattern** is one of the most powerful patterns in algorithms.  
Once you understand it, you can solve **many interview problems using the same idea**.

The core idea:

> **Count how many times each element appears, then use that information to answer the question.**

---

# 🧠 Core Pattern

```java
Map<Integer, Integer> freq = new HashMap<>();

for(int num : nums){
    freq.put(num, freq.getOrDefault(num, 0) + 1);
}
```

Now the map contains:

```
element -> count
```

Example

```
Array
2 3 5 2 6 7 2 6

Frequency Map
2 -> 3
3 -> 1
5 -> 1
6 -> 2
7 -> 1
```

---

# 🧩 Visual Idea

```
Array
--------------------------------
2   3   5   2   6   7   2   6

Build Frequency Map
--------------------------------
2 → 3
3 → 1
5 → 1
6 → 2
7 → 1
```

Once you have this **map**, many problems become easy.

---

# 🔟 Problems Solved Using Frequency Map

---

# 1️⃣ Find Duplicates

### Idea

Elements with frequency **> 1**

```java
for(Map.Entry<Integer,Integer> entry : freq.entrySet()){
    if(entry.getValue() > 1){
        System.out.println(entry.getKey());
    }
}
```

Example

```
Input
2 3 5 2 6 7 2 6

Output
2 6
```

---

# 2️⃣ First Non-Repeating Element

### Idea

First element whose frequency **= 1**

```java
for(int num : nums){
    if(freq.get(num) == 1){
        System.out.println(num);
        break;
    }
}
```

Example

```
Array
2 3 5 2 6 7 2 6

Output
3
```

---

# 3️⃣ Count Distinct Elements

### Idea

```
distinct = map.size()
```

```java
int distinct = freq.size();
```

Example

```
2 3 5 2 6 7 2 6

Distinct
5
```

---

# 4️⃣ Majority Element

### Idea

```
frequency > n/2
```

```java
for(Map.Entry<Integer,Integer> e : freq.entrySet()){
    if(e.getValue() > nums.length/2){
        System.out.println(e.getKey());
    }
}
```

Example

```
[2,2,2,1,3]

Majority = 2
```

---

# 5️⃣ Top K Frequent Elements

### Idea

Sort by frequency.

```java
freq.entrySet()
    .stream()
    .sorted((a,b) -> b.getValue() - a.getValue())
    .limit(k)
    .forEach(e -> System.out.println(e.getKey()));
```

Example

```
Array
1 1 1 2 2 3

Top 2
1
2
```

---

# 6️⃣ Check Anagram

### Idea

Two strings are anagrams if **frequency maps are equal**.

Example

```
listen
silent
```

```java
Map<Character,Integer> map = new HashMap<>();

for(char c : s.toCharArray())
    map.put(c, map.getOrDefault(c,0)+1);

for(char c : t.toCharArray())
    map.put(c, map.getOrDefault(c,0)-1);

for(int val : map.values())
    if(val != 0) return false;
```

---

# 7️⃣ Find All Unique Elements

### Idea

```
frequency == 1
```

```java
for(Map.Entry<Integer,Integer> e : freq.entrySet()){
    if(e.getValue() == 1){
        System.out.println(e.getKey());
    }
}
```

---

# 8️⃣ Find Intersection of Two Arrays

Example

```
A = [1,2,2,1]
B = [2,2]

Output
[2,2]
```

Idea

```
Use frequency map of array1
```

---

# 9️⃣ Sort Elements by Frequency

Example

```
Input
1 1 2 2 2 3

Output
2 2 2 1 1 3
```

Sort using frequency map.

---

# 🔟 Subarray Sum = K (Advanced Version)

Instead of element frequency we store **prefix sum frequency**.

```
prefixSum -> count
```

This solves a **very famous interview problem**.

---

# ⚡ Real-World Example

Log analytics system.

```
Login logs

user1
user2
user1
user3
user1
```

Frequency map:

```
user1 → 3
user2 → 1
user3 → 1
```

Now you can find:

- Most active user
    
- Unique users
    
- Duplicate events
    

---

# 🧠 Master Philosophy

Almost all these problems follow **3 steps**:

```
Step 1
Build frequency map

Step 2
Use the map to detect pattern

Step 3
Return answer
```

```
Array → Frequency Map → Insight
```

---

# 🎯 Interview Ready Answer

> The frequency map pattern counts occurrences of elements using a HashMap.  
> Once we know the count of each element, we can solve many problems like duplicates, majority element, top-K frequent elements, and anagram detection.  
> The time complexity is **O(n)** because we scan the array once.

---

# ⭐ The 3 Most Important Interview Problems From This Pattern

You should definitely master these:

1️⃣ **Top K Frequent Elements**  
2️⃣ **Subarray Sum Equals K**  
3️⃣ **Group Anagrams**

These appear **very frequently in interviews**.

---

If you want, I can also show you **the 5 most powerful patterns in DSA** that solve **almost 80% of interview questions**:

```
1️⃣ Two Pointer
2️⃣ Sliding Window
3️⃣ Frequency Map
4️⃣ Prefix Sum
5️⃣ Heap / Top-K
```

Once you understand these **5 patterns deeply**, most problems become easy.