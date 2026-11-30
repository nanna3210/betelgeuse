---
notion_page_id: 3f5db6aa-17a8-8126-b321-ef189a72637a
---
## Longest Substring Without Repeating Characters

**LeetCode #3**  
Difficulty: **Medium**

### Problem

Given a string `s`, find the length of the **longest substring** without repeating characters.

### Example 1

```text
Input: s = "abcabcbb"

Output: 3

Explanation:
"abc" is the longest substring without repeating characters.
```

### Example 2

```text
Input: s = "bbbbb"

Output: 1

Explanation:
"b"
```

### Example 3

```text
Input: s = "pwwkew"

Output: 3

Explanation:
"wke"
```

---

# Brute Force

Generate all substrings and check whether each has unique characters.

```text
Time  : O(N³)
Space : O(N)
```

Not acceptable for interviews.

---

# Optimal Solution — Sliding Window

### Idea

Maintain a window:

```text
[left ... right]
```

Expand `right`.

If duplicate found:

```text
Move left until duplicate removed.
```

Track maximum window size.

---

## Visualization

String:

```text
abcabcbb
```

### Step 1

```text
[a]
```

Length = 1

---

### Step 2

```text
[ab]
```

Length = 2

---

### Step 3

```text
[abc]
```

Length = 3

---

### Step 4

Next character = `a`

```text
[abca]
     ^
duplicate
```

Move left:

```text
[bca]
```

Continue.

Maximum remains:

```text
3
```

---

## Java Solution (HashSet)

```java
public int lengthOfLongestSubstring(String s) {

    int left = 0;
    int max = 0;

    Set<Character> set = new HashSet<>();

    for (int right = 0; right < s.length(); right++) {

        char ch = s.charAt(right);

        while (set.contains(ch)) {
            set.remove(s.charAt(left));
            left++;
        }

        set.add(ch);

        max = Math.max(max, right - left + 1);
    }

    return max;
}
```

### Complexity

```text
Time  : O(N)
Space : O(N)
```

---

# Better Interview Solution (HashMap)

Instead of removing one-by-one, jump directly.

### Example

```text
abba
```

When second `b` arrives:

```text
a b b a
    ^
```

Jump left directly after previous `b`.

---

```java
public int lengthOfLongestSubstring(String s) {

    Map<Character, Integer> map = new HashMap<>();

    int left = 0;
    int max = 0;

    for (int right = 0; right < s.length(); right++) {

        char ch = s.charAt(right);

        if (map.containsKey(ch)) {
            left = Math.max(left, map.get(ch) + 1);
        }

        map.put(ch, right);

        max = Math.max(max, right - left + 1);
    }

    return max;
}
```

### Complexity

```text
Time  : O(N)
Space : O(N)
```

---

# Mermaid Diagram

```mermaid
flowchart LR

A[right moves] --> B{duplicate?}

B -- No --> C[expand window]
B -- Yes --> D[move left]

C --> E[update max]
D --> E
E --> A
```

---

# Real-Time Example

Imagine a Wi-Fi router that can connect devices only if each device has a unique MAC address in the current session.

```text
A B C A D E
```

When the second `A` arrives:

```text
Remove old A's window portion
Continue expanding
```

Exactly how the sliding window works.

---

# Interview Answer

> We use a Sliding Window with two pointers. The right pointer expands the window, and whenever a duplicate character is encountered, the left pointer moves forward until the window again contains unique characters. We maintain the maximum window size seen so far. This gives O(N) time complexity because each character enters and leaves the window at most once.

---

# Common & Tricky Interview Questions

### Q1: Substring vs Subsequence?

```text
Substring  -> Continuous
Subsequence -> Not necessarily continuous
```

```text
abcde

Substring  -> bcd
Subsequence -> ace
```

---

### Q2: Why Sliding Window?

Because we're looking for a **contiguous** portion of the string.

---

### Q3: Why O(N)?

Each character is:

- Added once
    
- Removed once
    

So total operations ≤ 2N.

---

### Q4: Follow-up

Return the actual substring instead of length.

Keep track of:

```java
startIndex
maxLength
```

Then return:

```java
s.substring(startIndex, startIndex + maxLength);
```

This is one of the most frequently asked Sliding Window problems and is considered a foundational pattern for problems like:

- Minimum Window Substring
    
- Longest Repeating Character Replacement
    
- Permutation in String
    
- Find All Anagrams in a String
    
- Maximum Consecutive Ones III