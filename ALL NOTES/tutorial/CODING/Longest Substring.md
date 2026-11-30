---
notion_page_id: 3f5db6aa-17a8-81cc-9fce-ceda801fd03c
---
## Longest Substring Without Repeating Characters — **Sliding Window**

This is a **classic sliding window problem** and very common in interviews.

---

# 1. Problem

Given a string `s`, find the **length of the longest substring without repeating characters**.

### Example

```
Input:  "abcabcbb"
Output: 3
Explanation: "abc"
```

```
Input: "bbbbb"
Output: 1
Explanation: "b"
```

```
Input: "pwwkew"
Output: 3
Explanation: "wke"
```

---

# 2. Core Idea (Philosophy)

We maintain a **window of unique characters**.

Two pointers:

```
left  -> start of window
right -> end of window
```

The window expands when characters are unique.

If a duplicate appears → **shrink window from left** until duplicate is removed.

---

## Visual Idea

String

```
abcabcbb
```

Step-by-step window movement

```
[a] -> unique
[ab] -> unique
[abc] -> unique (length = 3)

[a b c a] -> duplicate 'a'
move left pointer
[b c a]
```

The window always maintains **unique characters**.

---

# 3. Sliding Window Diagram

```
String :  a  b  c  a  b  c  b  b
Index  :  0  1  2  3  4  5  6  7

Step 1
left=0 right=0
[a]

Step 2
[a b]

Step 3
[a b c]  -> max = 3

Step 4 (duplicate a)
[b c a]

Step 5
[c a b]

Step 6
[a b c]

Step 7 (duplicate b)
[c b]
```

---

# 4. Java Implementation

```java
import java.util.*;

public class LongestSubstring {

    public static int lengthOfLongestSubstring(String s) {

        Set<Character> set = new HashSet<>();

        int left = 0;
        int maxLength = 0;

        for (int right = 0; right < s.length(); right++) {

            while (set.contains(s.charAt(right))) {
                set.remove(s.charAt(left));
                left++;
            }

            set.add(s.charAt(right));

            maxLength = Math.max(maxLength, right - left + 1);
        }

        return maxLength;
    }

    public static void main(String[] args) {
        String s = "abcabcbb";
        System.out.println(lengthOfLongestSubstring(s));
    }
}
```

---

# 5. Dry Run

```
s = "abcabcbb"
```

|right|char|window|max|
|---|---|---|---|
|0|a|a|1|
|1|b|ab|2|
|2|c|abc|3|
|3|a|bca|3|
|4|b|cab|3|
|5|c|abc|3|
|6|b|cb|3|
|7|b|b|3|

Result = **3**

---

# 6. Complexity

|Type|Complexity|
|---|---|
|Time|**O(n)**|
|Space|**O(k)** (character set)|

Because each character is visited **at most twice**.

---

# 7. Real-World Example

Imagine:

```
Network packet stream
```

You want the **longest sequence of packets with unique IDs** before a duplicate appears.

Sliding window keeps track of the **current valid sequence**.

---

# 8. Interview-Ready Explanation

> We use a sliding window with two pointers (`left`, `right`).  
> A HashSet stores characters currently in the window.  
> If a duplicate character appears, we shrink the window from the left until the duplicate is removed.  
> At each step we update the maximum window length.

Time complexity is **O(n)**.

---

# 9. Even Better Solution (Using HashMap)

Avoids repeated removals.

```java
public int lengthOfLongestSubstring(String s) {

    Map<Character, Integer> map = new HashMap<>();
    int left = 0;
    int max = 0;

    for (int right = 0; right < s.length(); right++) {

        char c = s.charAt(right);

        if (map.containsKey(c)) {
            left = Math.max(left, map.get(c) + 1);
        }

        map.put(c, right);
        max = Math.max(max, right - left + 1);
    }

    return max;
}
```

This is the **most optimal interview solution**.

---

# 10. Pattern You Should Recognize

This belongs to the **Sliding Window Pattern:**

```
Expand window -> process -> shrink window
```

Problems using this same idea:

1️⃣ Longest substring without repeating characters  
2️⃣ Longest substring with **k distinct characters**  
3️⃣ Minimum window substring  
4️⃣ Permutation in string  
5️⃣ Longest repeating character replacement

---

If you want, I can also show you:

**The 5 most important Sliding Window patterns used in FAANG interviews** with diagrams and Java templates.