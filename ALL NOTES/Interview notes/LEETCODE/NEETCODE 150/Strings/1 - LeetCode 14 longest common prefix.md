---
notion_page_id: 3f5db6aa-17a8-8167-98d4-fccf19bb3979
---
```java 
package com.nanna.jsr;  
  
public class Main {  
    public static void main(String[] args) {  
       String[] strings  = {"flower", "flow", "flight"};  
       String res = longestCommonPrefix ( strings );  
       System.out.println (res);  
       }  
    private static String longestCommonPrefix ( String[] strings ) {  
       if ( strings == null || strings.length == 0 ) {  
          return "";  
       }     
         String prefix = strings[ 0 ];  
       for ( int i = 1 ; i <strings.length  ; i++ ) {  
          while ( strings[i].indexOf ( prefix ) != 0 ) {  
             prefix = prefix.substring ( 0 , prefix.length () - 1 );  
          }  
          if (prefix.isEmpty ())  
             return " ";  
        }  
        
       return prefix;  
    }  
}
```


The **Longest Common Prefix (LeetCode 14)** problem is a classic string manipulation challenge. Let’s break it down in a way that matches your preference for step‑by‑step clarity and multiple variations.

---

## 🔑 Problem Statement

Given an array of strings, find the longest common prefix (LCP) among them.  
If no common prefix exists, return an empty string `""`.

---

## 🛠 Approaches

### 1. **Horizontal Scanning**

- Start with the first string as the prefix.
- Compare it with each subsequent string, shrinking the prefix until it matches.
- Time: (O(S)) where (S) = sum of all characters.

```java
public String longestCommonPrefix(String[] strs) {
    if (strs == null || strs.length == 0) return "";
    String prefix = strs[0];
    for (int i = 1; i < strs.length; i++) {
        while (strs[i].indexOf(prefix) != 0) {
            prefix = prefix.substring(0, prefix.length() - 1);
            if (prefix.isEmpty()) return "";
        }
    }
    return prefix;
}
```

---

### 2. **Vertical Scanning**

- Compare characters column by column across all strings.
- Stop when a mismatch is found.
- Time: (O(S)), Space: (O(1)).

```java
public String longestCommonPrefix(String[] strs) {
    if (strs == null || strs.length == 0) return "";
    for (int i = 0; i < strs[0].length(); i++) {
        char c = strs[0].charAt(i);
        for (int j = 1; j < strs.length; j++) {
            if (i == strs[j].length() || strs[j].charAt(i) != c) {
                return strs[0].substring(0, i);
            }
        }
    }
    return strs[0];
}
```

---

### 3. **Divide and Conquer**

- Split the array into halves.
- Recursively find LCP of each half.
- Merge results.
- Time: (O(S)), Space: (O(\log n)).

---

### 4. **Binary Search on Prefix Length**

- Find the shortest string length.
- Binary search on prefix length.
- Check if all strings share that prefix.
- Time: (O(S \log m)), where (m) = min string length.

---

### 5. **Trie-based Solution**

- Insert all strings into a Trie.
- Traverse until a node has more than one child or marks the end of a word.
- Time: (O(S)), Space: (O(S)).

---

## 📊 Comparison Table

|Approach|Time Complexity|Space Complexity|Notes|
|---|---|---|---|
|**Horizontal Scanning**|(O(S))|(O(1))|Simple, intuitive|
|**Vertical Scanning**|(O(S))|(O(1))|Efficient, direct|
|**Divide & Conquer**|(O(S))|(O(\log n))|Elegant recursion|
|**Binary Search**|(O(S \log m))|(O(1))|Good for large inputs|
|**Trie Solution**|(O(S))|(O(S))|Useful if many queries|

---

## 🎯 Example

Input: `["flower","flow","flight"]`  
Output: `"fl"`

---

Nav, since you’ve been exploring **prefix arrays** and **string problems**, would you like me to walk through a **visual diagram of how vertical scanning works** (characters aligned column by column), or a **step‑by‑step dry run of binary search on prefix length**? Both are great for interview prep.


Great choice — solving **Longest Common Prefix (LeetCode 14)** using **`startsWith`** makes the code clean and readable. Let’s walk through it.

---

## 🔹 Approach with `startsWith`

- Begin with the first string as the initial prefix.
- For each subsequent string, check if it **starts with** the current prefix.
- If not, shorten the prefix by removing the last character until it matches.
- Continue until all strings are checked.

---

## ✅ Java Implementation

```java
public class LongestCommonPrefix {
    public static String longestCommonPrefix(String[] strs) {
        if (strs == null || strs.length == 0) return "";

        String prefix = strs[0];
        for (int i = 1; i < strs.length; i++) {
            while (!strs[i].startsWith(prefix)) {
                prefix = prefix.substring(0, prefix.length() - 1);
                if (prefix.isEmpty()) return "";
            }
        }
        return prefix;
    }

    public static void main(String[] args) {
        String[] words1 = {"flower","flow","flight"};
        String[] words2 = {"dog","racecar","car"};

        System.out.println(longestCommonPrefix(words1)); // "fl"
        System.out.println(longestCommonPrefix(words2)); // ""
    }
}
```

---

## 🧩 Dry Run Example

Input: `["flower","flow","flight"]`

- Start prefix = `"flower"`
- Compare with `"flow"` → `"flower".startsWith("flow")`? ❌ → shrink to `"flowe"`, `"flow"`. ✅
- Compare with `"flight"` → `"flight".startsWith("flow")`? ❌ → shrink to `"flo"`, `"fl"`. ✅
- Result = `"fl"`

---

## 📊 Comparison

|Approach|Key Method|Notes|
|---|---|---|
|**indexOf**|`indexOf(prefix) == 0`|Works but less direct|
|**charAt**|Compare column by column|Efficient, avoids substring|
|**startsWith**|Direct prefix check|Clean, readable|

---

Nav, since you’ve already explored **`indexOf`** and **`charAt`**, this **`startsWith`** version is the most elegant. Would you like me to also show a **visual diagram of how the prefix shrinks step by step** (like `"flower"` → `"flow"` → `"fl"`), so you can see the process clearly?

Perfect, Nav — let’s build **Mermaid diagrams** to visually walk through how the three approaches work: **vertical scanning**, **startsWith**, and **indexOf**. These diagrams are syntax‑safe for Obsidian (no quotes, parentheses, or special characters inside labels).

---

## 🌐 Vertical Scanning (Column by Column)

```mermaid
flowchart TD
    A0[f] --> A1[l] --> A2[o] --> A3[w] --> A4[e] --> A5[r]
    B0[f] --> B1[l] --> B2[o] --> B3[w]
    C0[f] --> C1[l] --> C2[i] --> C3[g] --> C4[h] --> C5[t]

    subgraph Column0
        A0 --> B0 --> C0
    end
    subgraph Column1
        A1 --> B1 --> C1
    end
    subgraph Column2
        A2 --> B2 --> C2
    end

    style Column0 fill:#a2f3a2
    style Column1 fill:#a2f3a2
    style Column2 fill:#f3a2a2
```

- ✅ Column 0 (`f`) matches across all strings
- ✅ Column 1 (`l`) matches across all strings
- ❌ Column 2 mismatch (`o`, `o`, `i`) → stop

**Result:** `"fl"`

---

# Longest Common Prefix (Horizontal Scanning)

Your code:

```java
String prefix = strs[0];

for (int i = 1; i < strs.length; i++) {
    while (!strs[i].startsWith(prefix)) {
        prefix = prefix.substring(0, prefix.length() - 1);
        if (prefix.isEmpty()) return "";
    }
}
```

---

# Dry Run 1

```java
String[] strs = {"flower","flow","flight"};
```

Initial:

```text
prefix = "flower"
```

---

## Compare with "flow"

```mermaid
flowchart LR
    A["prefix = flower"] --> B["flow.startsWith(flower)?"]
    B -->|No| C["remove last char"]
    C --> D["prefix = flowe"]
    D --> E["flow.startsWith(flowe)?"]
    E -->|No| F["remove last char"]
    F --> G["prefix = flow"]
    G --> H["flow.startsWith(flow)?"]
    H -->|Yes| I["Move to next string"]
```

### State

```text
prefix = flow
```

---

## Compare with "flight"

```mermaid
flowchart LR
    A["prefix = flow"] --> B["flight.startsWith(flow)?"]
    B -->|No| C["prefix = flo"]

    C --> D["flight.startsWith(flo)?"]
    D -->|No| E["prefix = fl"]

    E --> F["flight.startsWith(fl)?"]
    F -->|Yes| G["Done"]
```

### State

```text
prefix = fl
```

---

## Final Answer

```text
fl
```

---

# Full Execution Timeline

```mermaid
flowchart TD

A["prefix = flower"]

A --> B["Compare with flow"]

B --> C["flower ❌"]
C --> D["flowe ❌"]
D --> E["flow ✅"]

E --> F["prefix = flow"]

F --> G["Compare with flight"]

G --> H["flow ❌"]
H --> I["flo ❌"]
I --> J["fl ✅"]

J --> K["Return fl"]
```

---

# Visual Shrinking

```text
flower
flowe
flow
flo
fl
```

The algorithm keeps shrinking the prefix until the current string starts with it.

---

# Dry Run 2

```java
String[] strs = {"dog","racecar","car"};
```

Initial:

```text
prefix = dog
```

---

## Compare with "racecar"

```mermaid
flowchart LR

A["prefix = dog"] --> B["racecar.startsWith(dog)?"]
B -->|No| C["prefix = do"]

C --> D["racecar.startsWith(do)?"]
D -->|No| E["prefix = d"]

E --> F["racecar.startsWith(d)?"]
F -->|No| G["prefix = ''"]

G --> H["Empty -> Return ''"]
```

---

Good question.

There are actually **two popular solutions** for LeetCode 14:

## 1. `startsWith()` Approach (Your Code)

```java
while (!strs[i].startsWith(prefix)) {
    prefix = prefix.substring(0, prefix.length() - 1);
}
```

### How it works

Start with:

```text
flower
```

Compare with:

```text
flight
```

Keep shrinking:

```text
flower ❌
flowe  ❌
flow   ❌
flo    ❌
fl     ✅
```

---

### Visualization

```mermaid
flowchart TD
    A["flower"] --> B["flowe"]
    B --> C["flow"]
    C --> D["flo"]
    D --> E["fl"]
    E --> F["Match Found"]
```

---

## 2. `indexOf()` Approach

Many older solutions use:

```java
while (strs[i].indexOf(prefix) != 0) {
    prefix = prefix.substring(0, prefix.length() - 1);
}
```

### Complete Code

```java
public String longestCommonPrefix(String[] strs) {

    if (strs == null || strs.length == 0) {
        return "";
    }

    String prefix = strs[0];

    for (int i = 1; i < strs.length; i++) {

        while (strs[i].indexOf(prefix) != 0) {
            prefix = prefix.substring(0, prefix.length() - 1);
        }
    }

    return prefix;
}
```

---

## Why `indexOf(prefix) == 0`?

Example:

```java
String s = "flight";
```

```java
s.indexOf("fl");    // 0
s.indexOf("lig");   // 1
s.indexOf("ght");   // 3
s.indexOf("abc");   // -1
```

For a **prefix**, the substring must start at position `0`.

Therefore:

```java
s.indexOf(prefix) == 0
```

means

```java
s.startsWith(prefix)
```

---

## Dry Run

```java
prefix = "flower"
current = "flow"
```

Check:

```java
flow.indexOf("flower")
```

Result:

```text
-1
```

Shrink:

```java
prefix = "flowe"
```

Again:

```text
-1
```

Shrink:

```java
prefix = "flow"
```

Now:

```java
flow.indexOf("flow")
```

Result:

```text
0
```

Stop shrinking.

---

## Are They Different?

Practically:

```java
str.startsWith(prefix)
```

and

```java
str.indexOf(prefix) == 0
```

achieve the same result.

---

## Which One Is Better?

### Preferred

```java
str.startsWith(prefix)
```

Reason:

- More readable
    
- Intent is obvious
    
- Designed specifically for prefix checking
    

### Less Preferred

```java
str.indexOf(prefix) == 0
```

Reason:

- Uses a more general search method
    
- Less expressive
    

---

## Interview Answer

If asked:

> Why use `startsWith()` instead of `indexOf() == 0`?

You can say:

> Both work. `startsWith()` is semantically clearer because it directly expresses that we're checking whether a string begins with a prefix. `indexOf()` is a more general substring search operation, so `startsWith()` is usually preferred for readability and intent.

In modern Java code, most interviewers expect:

```java
while (!strs[i].startsWith(prefix))
```

rather than:

```java
while (strs[i].indexOf(prefix) != 0)
```

---

# Interview Answer

> Start with the first string as the candidate prefix. For every other string, check whether it starts with the current prefix. If not, repeatedly remove the last character from the prefix until it becomes a valid prefix. After processing all strings, the remaining prefix is the longest common prefix.

### Complexity

```text
Time  : O(N × M)
Space : O(1)
```

where:

- `N` = number of strings
    
- `M` = length of the shortest string.