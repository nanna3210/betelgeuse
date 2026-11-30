---
notion_page_id: 3f5db6aa-17a8-81cb-b8f9-c85dd341cd54
---
Good—now we step into a **core interview pattern**.

---

# 🟡 LEVEL 2 → 3 Bridge (IMPORTANT 🔥)

## 🔹 First Non-Repeating Character

---

## 📌 Problem Statement

Find the **first character** in a string that does **not repeat**.

👉 Examples:

```text
Input:  "leetcode"  
Output: 'l'

Input:  "aabbcdd"  
Output: 'c'
```

---

## 🧠 Step 1: Brute Force Thinking

👉 For each character:

- Check how many times it appears
    
- Return the first with count = 1
    

---

## ❌ Brute Force Code

```java
public char firstNonRepeating(String str) {
    for (int i = 0; i < str.length(); i++) {
        int count = 0;
        for (int j = 0; j < str.length(); j++) {
            if (str.charAt(i) == str.charAt(j)) {
                count++;
            }
        }
        if (count == 1) {
            return str.charAt(i);
        }
    }
    return '_';
}
```

---

## 🚨 Problem

- Time Complexity = **O(n²)** ❌
    
- Not scalable
    

👉 Interviewer hint: _“Can you do it in one pass?”_

---

# ✅ Optimized Approach (HashMap 🔥)

---

## 💡 Idea

1. Count frequency of each character
    
2. Traverse again → find first with count = 1
    

---

## 💻 Code (Most Asked Version)

```java
import java.util.*;

public char firstNonRepeating(String str) {
    Map<Character, Integer> map = new HashMap<>();

    // Step 1: count frequency
    for (char ch : str.toCharArray()) {
        map.put(ch, map.getOrDefault(ch, 0) + 1);
    }

    // Step 2: find first non-repeating
    for (char ch : str.toCharArray()) {
        if (map.get(ch) == 1) {
            return ch;
        }
    }

    return '_';
}
```

---

## ⏱ Complexity

- Time: **O(n)**
    
- Space: **O(n)**
    

---

## 🔍 Dry Run

Input: `"aabbcde"`

```text
Frequency Map:
a → 2  
b → 2  
c → 1  ✅  
d → 1  
e → 1  

First non-repeating = 'c'
```

---

# 🔥 Interview Upgrade (VERY IMPORTANT)

## ❓ Can we do it in ONE PASS?

👉 Yes, using **LinkedHashMap**

---

## 💻 Code (Advanced)

```java
import java.util.*;

public char firstNonRepeating(String str) {
    Map<Character, Integer> map = new LinkedHashMap<>();

    for (char ch : str.toCharArray()) {
        map.put(ch, map.getOrDefault(ch, 0) + 1);
    }

    for (Map.Entry<Character, Integer> entry : map.entrySet()) {
        if (entry.getValue() == 1) {
            return entry.getKey();
        }
    }

    return '_';
}
```

---

## 🧠 Why LinkedHashMap?

- Maintains **insertion order**
    
- Saves second traversal logic mentally
    

👉 This is a **senior-level touch**

---

# 🎯 Real-World Use Case

- Log processing → first unique event
    
- Streaming systems
    
- API deduplication logic
    

---

# ⚠️ Common Mistakes

- Using `HashMap` but forgetting order ❌
    
- Returning wrong index vs character ❌
    
- Not handling empty string ❌
    

---

# 🔁 Variations (VERY IMPORTANT 🔥)

- First non-repeating **index**
    
- First repeating character
    
- All non-repeating characters
    
- Stream version (characters coming one by one)
    

---

# 🧪 Your Turn

👉 Try this:

```text
Input: "swiss"
Output: 'w'
```

---

# STREAM
```JAVA 
String nanna = "racecarN";  
Map < Character, Long > collect =  
       nanna.chars ().mapToObj ( x -> ( char ) x ).collect ( Collectors.groupingBy ( Function.identity () ,  
             LinkedHashMap::new,  Collectors.counting () ) );  
List < Character > list = collect.entrySet ().stream ().filter ( x -> x.getValue () == 1 ).map ( x -> x.getKey () ).toList ();  
System.out.println (list);
```



# 🚀 Next Step

We now move into a **powerful pattern**:

👉 **Problem 4: Anagram Check (Hashing + Sorting 🔥)**

This is asked in:

- Amazon
    
- Flipkart
    
- Microsoft
    

---

Say **“next”** when ready 👇