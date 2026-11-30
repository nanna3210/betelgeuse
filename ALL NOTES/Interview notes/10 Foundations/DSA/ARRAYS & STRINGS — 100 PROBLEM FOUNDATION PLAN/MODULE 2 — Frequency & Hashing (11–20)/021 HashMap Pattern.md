---
notion_page_id: 3f5db6aa-17a8-81b7-aa1d-e23f45ae8d3c
---
The **HashMap Pattern** is one of the **most powerful patterns in coding interviews**.  
It is used when we need **fast lookup of previously seen elements**.

---

# 1. What is the HashMap Pattern?

A **HashMap** stores **key → value pairs** and allows:

|Operation|Complexity|
|---|---|
|Insert|O(1)|
|Lookup|O(1)|
|Update|O(1)|

So whenever we need **fast searching or frequency counting**, HashMap is a strong candidate.

---

# 2. When to Use HashMap Pattern

Look for these signals in the question:

```text
find pair
check duplicates
frequency count
target sum
group elements
previous occurrence
```

Typical questions:

- Two Sum
    
- Group Anagrams
    
- Top K Frequent Elements
    
- Longest Consecutive Sequence
    
- Subarray Sum Equals K
    

---

# 3. Types of HashMap Patterns

There are **3 main patterns**.

|Pattern|Purpose|
|---|---|
|Frequency Map|count occurrences|
|Complement Lookup|find pair sum|
|Index Mapping|store element positions|

---

# 4. Pattern 1 — Frequency Map

Used when the question involves **counting elements**.

Example

```text
Input:
[1,2,2,3,3,3]
```

Frequency map

```text
1 → 1
2 → 2
3 → 3
```

### Template

```java
Map<Integer,Integer> map = new HashMap<>();

for(int num : arr){
    map.put(num,map.getOrDefault(num,0)+1);
}
```

---

# Example Problem

### Top K Frequent Elements

Input

```text
nums = [1,1,1,2,2,3]
k = 2
```

Frequency map

```text
1 → 3
2 → 2
3 → 1
```

---

# 5. Pattern 2 — Complement Lookup

Used when we need to **find two numbers forming a target**.

Example:

```text
nums = [2,7,11,15]
target = 9
```

Idea:

```text
target = a + b
b = target - a
```

### Template

```java
Map<Integer,Integer> map = new HashMap<>();

for(int i=0;i<arr.length;i++){

    int needed = target - arr[i];

    if(map.containsKey(needed)){
        // solution found
    }

    map.put(arr[i],i);
}
```

---

# Example Problem

### Two Sum

Input

```text
[2,7,11,15]
```

Steps

```text
2 → store
7 → need 2 → found
```

---

# 6. Pattern 3 — Index Mapping

Used when we must track **previous occurrences**.

Example

```text
Longest substring without repeating characters
```

We store the **last seen index**.

### Template

```java
Map<Character,Integer> map = new HashMap<>();

for(int i=0;i<s.length();i++){

    char c = s.charAt(i);

    if(map.containsKey(c)){
        // update window
    }

    map.put(c,i);
}
```

---

# 7. Visual Representation

```text
Array
[2,7,11,15]

Map

2 → 0
7 → 1
11 → 2
15 → 3
```

Lookup becomes **instant**.

---

# 8. HashMap Pattern Flow

```mermaid
flowchart TD
A[Start Loop] --> B[Current Element]
B --> C{Exists in Map?}
C -->|Yes| D[Use stored value]
C -->|No| E[Insert into Map]
E --> F[Continue Loop]
D --> G[Return Result]
```

---

# 9. Complexity

|Operation|Time|
|---|---|
|Insertion|O(1)|
|Lookup|O(1)|

Overall algorithm complexity usually becomes:

```text
O(n)
```

---

# 10. Top 10 HashMap Interview Problems

1. Two Sum
    
2. Group Anagrams
    
3. Top K Frequent Elements
    
4. Longest Consecutive Sequence
    
5. Subarray Sum Equals K
    
6. First Unique Character
    
7. Valid Anagram
    
8. Find All Anagrams in a String
    
9. Majority Element
    
10. Longest Substring Without Repeating Characters
    

---

# 11. Interview Recognition Trick

If the question involves:

```text
frequency
pair matching
duplicate detection
grouping
previous occurrence
```

Think:

```text
HashMap
```

---

# 12. Real World Example

Imagine **counting website visits**:

```text
user visits

user1 → 10
user2 → 5
user3 → 12
```

HashMap helps **track counts instantly**.

---

# Interview Ready Explanation

> The HashMap pattern is used when we need constant-time lookup of previously seen elements. It helps solve problems involving frequency counting, complement lookup for target sums, and grouping elements efficiently. Using a HashMap typically reduces time complexity from O(n²) to O(n).

---

If you'd like, I can also show the **5 Core Coding Interview Patterns (with diagrams)** that solve **almost 80% of LeetCode problems**.