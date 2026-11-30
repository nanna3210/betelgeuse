---
notion_page_id: 3f5db6aa-17a8-817d-b019-fa62d403d357
---
# 015. Group Anagrams

## Summary
Group words that are anagrams of each other.

## Pattern
Hash map with a canonical key.

## Approach
Sort each word (or use letter counts) as the grouping key.

## Step-by-Step
1. Create map from key -> list of words.
2. For each word, compute key by sorting letters.
3. Append the word to map[key].
4. Return all lists from the map.

## Example
Input: ["eat", "tea", "tan", "ate", "nat", "bat"]
Output: [[eat, tea, ate], [tan, nat], [bat]]

## Code Skeleton (Java)
```java
List<List<String>> groupAnagrams(String[] strs) {
    Map<String, List<String>> map = new HashMap<>();
    for (String s : strs) {
        char[] arr = s.toCharArray();
        Arrays.sort(arr);
        String key = new String(arr);
        map.computeIfAbsent(key, k -> new ArrayList<>()).add(s);
    }
    return new ArrayList<>(map.values());
}
```

## Complexity
- Time: O(n * m log m)
- Space: O(n * m)
**Group Anagrams** is a classic **HashMap + String normalization** problem often asked in interviews.

---

# Problem

Given an array of strings, **group the anagrams together**.

Two words are **anagrams** if they contain the **same characters with the same frequency**, but possibly in different order.

Example:

```text
Input:
["eat","tea","tan","ate","nat","bat"]
```

Output:

```text
[
  ["eat","tea","ate"],
  ["tan","nat"],
  ["bat"]
]
```

---

# Key Idea

All anagrams become **identical after sorting their characters**.

Example:

|Word|Sorted|
|---|---|
|eat|aet|
|tea|aet|
|ate|aet|
|tan|ant|
|nat|ant|
|bat|abt|

So we can use the **sorted string as the key in a HashMap**.

---

# Approach

1. Create a **HashMap**
    
2. Key = **sorted word**
    
3. Value = **list of anagrams**
    
4. Add words into the list
    
5. Return all map values
    

---

# Java Implementation

```java
import java.util.*;

public class GroupAnagrams {

    public static void main(String[] args) {

        String[] strs = {"eat","tea","tan","ate","nat","bat"};

        Map<String, List<String>> map = new HashMap<>();

        for(String word : strs){

            char[] chars = word.toCharArray();
            Arrays.sort(chars);
            String key = new String(chars);

            map.putIfAbsent(key, new ArrayList<>());
            map.get(key).add(word);
        }

        System.out.println(map.values());
    }
}
```

Output:

```text
[[eat, tea, ate], [tan, nat], [bat]]
```

---

# Dry Run

Input

```text
["eat","tea","tan","ate","nat","bat"]
```

Step-by-step map:

```
eat → aet → {aet:[eat]}
tea → aet → {aet:[eat,tea]}
tan → ant → {aet:[eat,tea], ant:[tan]}
ate → aet → {aet:[eat,tea,ate], ant:[tan]}
nat → ant → {aet:[eat,tea,ate], ant:[tan,nat]}
bat → abt → {aet:[eat,tea,ate], ant:[tan,nat], abt:[bat]}
```

Final result

```
[[eat,tea,ate],[tan,nat],[bat]]
```

---

# Visualization

```
Strings
eat  tea  tan  ate  nat  bat

Sort characters
aet  aet  ant  aet  ant  abt

Group by key
aet → eat tea ate
ant → tan nat
abt → bat
```

---

# Complexity

|Metric|Value|
|---|---|
|Time Complexity|O(n * k log k)|
|Space Complexity|O(n)|

Where  
`n = number of words`  
`k = length of each word`

Sorting each word costs **k log k**.

---

# Optimized Idea (No Sorting)

Instead of sorting, we can use **character frequency count (26 letters)**.

Example key:

```
a1b0c0...t1
```

This reduces sorting cost.

Time becomes

```
O(n * k)
```

---

# Interview Ready Answer

> We use a HashMap where the key represents the normalized form of the word (sorted characters). Words with the same sorted form are anagrams, so we group them together in the map. Finally we return the values of the map.

---

# Common Interview Follow-ups

### 1️⃣ Can we solve without sorting?

Yes — using **character frequency array** as key.

---

### 2️⃣ What if input size is huge?

Use **frequency key instead of sorting**.

---

### 3️⃣ What if words contain Unicode characters?

Use **HashMap<Character,Integer>** instead of fixed 26 array.

---

# Similar Problems

These use the **same frequency-map idea**:

1. **Find All Anagrams in a String**
    
2. **Valid Anagram**
    
3. **Top K Frequent Words**
    
4. **Sort Characters by Frequency**
    

---

If you'd like, I can also show the **5 patterns behind HashMap interview problems** so you can instantly recognize problems like:

- Two Sum
    
- Group Anagrams
    
- Top K Frequent
    
- Longest Consecutive Sequence
    
- Subarray Sum = K.