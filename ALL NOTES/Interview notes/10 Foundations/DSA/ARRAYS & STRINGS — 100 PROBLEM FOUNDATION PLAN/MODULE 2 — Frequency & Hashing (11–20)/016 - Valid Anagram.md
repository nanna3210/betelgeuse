---
notion_page_id: 3f5db6aa-17a8-81e6-a070-e60b604b8376
---
# 016. Valid Anagram

## Summary
Check if two strings are anagrams.

## Pattern
Frequency counting.

## Approach
Count characters in s, subtract with t; all counts must be zero.

## Step-by-Step
1. If lengths differ, return false.
2. Count each character in s.
3. Decrement counts for each character in t.
4. If any count goes negative, return false; else true.

## Example
Input: s = "anagram", t = "nagaram"
Output: true

## Code Skeleton (Java)
```java
boolean isAnagram(String s, String t) {
    if (s.length() != t.length()) return false;
    int[] count = new int[26];
    for (int i = 0; i < s.length(); i++) count[s.charAt(i) - 'a']++;
    for (int i = 0; i < t.length(); i++) {
        int idx = t.charAt(i) - 'a';
        count[idx]--;
        if (count[idx] < 0) return false;
    }
    return true;
}
```

## Complexity
- Time: O(n)
- Space: O(1)

## Diagram
```mermaid
flowchart LR
  A[Check length] --> B[Count s letters]
  B --> C[Subtract t letters]
  C --> D{Any negative?}
  D -->|Yes| E[Return false]
  D -->|No| F[Return true]
```

## checking Valid anagram or not using hashMap
Perfect, Nav — let’s check **anagrams using HashMap** step by step.

---

### 🧩 Idea

Two strings are anagrams if they have the **same frequency of characters**.  
So we can use a **HashMap<Character, Integer>** to count characters in each string and then compare.

---

### 🧱 Code Example

```java
import java.util.*;

public class AnagramCheck {
    public static boolean isAnagram(String s1, String s2) {
        // Quick length check
        if (s1.length() != s2.length()) return false;

        Map<Character, Integer> freqMap = new HashMap<>();

        // Count characters in s1
        for (char ch : s1.toCharArray()) {
            freqMap.put(ch, freqMap.getOrDefault(ch, 0) + 1);
        }

        // Subtract counts using s2
        for (char ch : s2.toCharArray()) {
            if (!freqMap.containsKey(ch)) return false;
            freqMap.put(ch, freqMap.get(ch) - 1);
            if (freqMap.get(ch) < 0) return false; // more chars in s2
        }

        // If all counts are zero → anagram
        for (int val : freqMap.values()) {
            if (val != 0) return false;
        }
        return true;
    }

    public static void main(String[] args) {
        System.out.println(isAnagram("racecar", "carrace")); // true
        System.out.println(isAnagram("hello", "olleh"));     // true
        System.out.println(isAnagram("java", "avaj"));       // true
        System.out.println(isAnagram("java", "jvaa"));       // false
    }
}
```

---

### 🧠 How it works

1. **Build frequency map for s1**
    - `'r' → 1`, `'a' → 2`, `'c' → 1`, `'e' → 1` …
2. **Subtract using s2**
    - For each char in s2, decrement the count.
    - If a char doesn’t exist or goes negative → not an anagram.
3. **Final check**
    - If all values are zero → strings are anagrams.

---

### 📊 Example: `"racecar"` vs `"carrace"`

- After s1: `{r=2, a=2, c=2, e=1}`
- After subtracting s2: `{r=0, a=0, c=0, e=0}`
- ✅ All zero → anagram.

---

👉 Would you like me to **draw a diagram showing the HashMap buckets filling with counts for `s1`, then being decremented by `s2`, and ending at zero**? That would make the flow crystal clear visually.
![bco.cb9dd44d-ccca-484d-b26c-8932122a60ae.png](.assets/obsidian-1796022676920/Interview-notes-BCO.cb9dd44d-ccca-484d-b26c-8932122a60ae.png)