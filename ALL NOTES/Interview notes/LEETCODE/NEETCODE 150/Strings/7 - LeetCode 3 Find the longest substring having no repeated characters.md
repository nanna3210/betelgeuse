---
notion_page_id: 3f5db6aa-17a8-812f-8c73-c4e8f8f76b3a
---
Perfect. Before learning the sliding window trick, let's think like someone seeing the problem for the first time.

# LeetCode 3 - Brute Force Approach

## Problem

```text
s = "abcabcbb"
```

Find the longest substring having **no repeated characters**.

---

# First Thought

To find the longest substring, let's generate **all possible substrings**.

For each substring:

1. Check if all characters are unique.
    
2. If yes, update answer.
    

---

# Example

```text
s = "abc"
```

All substrings:

```text
a
ab
abc
b
bc
c
```

Check each one.

---

# Visualizing Nested Loops

For every starting position:

```java
for(i = 0; i < n; i++)
```

Generate all substrings starting from `i`.

```java
for(j = i; j < n; j++)
```

---

## Example

```text
abcabcbb
```

### i = 0

```text
a
ab
abc
abca
abcab
abcabc
abcabcb
abcabcbb
```

---

### i = 1

```text
b
bc
bca
bcab
bcabc
bcabcb
bcabcbb
```

---

### i = 2

```text
c
ca
cab
cabc
cabcb
cabcbb
```

And so on...

---

# How to Check Uniqueness?

Suppose substring is:

```text
abca
```

Use a HashSet.

### Traverse characters

```text
a → add
b → add
c → add
a → already present
```

Duplicate found ❌

Not valid.

---

## Example

```text
abc
```

```text
a → add
b → add
c → add
```

No duplicates.

Valid ✅

Length = 3

---

# Brute Force Code

```java
class Solution {

    public int lengthOfLongestSubstring(String s) {

        int maxLength = 0;

        for (int i = 0; i < s.length(); i++) {

            for (int j = i; j < s.length(); j++) {

                Set<Character> set = new HashSet<>();

                boolean unique = true;

                for (int k = i; k <= j; k++) {

                    char ch = s.charAt(k);

                    if (set.contains(ch)) {
                        unique = false;
                        break;
                    }

                    set.add(ch);
                }

                if (unique) {
                    maxLength = Math.max(maxLength,
                                         j - i + 1);
                }
            }
        }

        return maxLength;
    }
}
```

---

# Complexity Analysis

## Outer Loop

```java
i = 0 → n-1
```

O(n)

---

## Inner Loop

```java
j = i → n-1
```

O(n)

---

## Uniqueness Check

```java
k = i → j
```

O(n)

---

Total:

```text
O(n × n × n)

O(n³)
```

---

# Slightly Better Brute Force

Instead of rebuilding a HashSet for every substring, we can extend the substring and stop immediately when a duplicate appears.

### Idea

For every starting position:

```java
i
```

Keep adding characters to a set.

The moment a duplicate appears:

```java
break;
```

because any longer substring starting from the same `i` will also be invalid.

---

## Example

```text
abcabcbb
```

Start at:

```text
i = 0
```

Set:

```text
a
ab
abc
```

Next:

```text
abca
```

Duplicate found.

Stop.

No need to check:

```text
abcab
abcabc
abcabcb
...
```

---

# Improved Brute Force

```java
class Solution {

    public int lengthOfLongestSubstring(String s) {

        int maxLength = 0;

        for (int i = 0; i < s.length(); i++) {

            Set<Character> set = new HashSet<>();

            for (int j = i; j < s.length(); j++) {

                char ch = s.charAt(j);

                if (set.contains(ch)) {
                    break;
                }

                set.add(ch);

                maxLength =
                    Math.max(maxLength, j - i + 1);
            }
        }

        return maxLength;
    }
}
```

---

# Complexity of Improved Brute Force

Outer loop:

```text
O(n)
```

Inner loop:

```text
O(n)
```

Total:

```text
O(n²)
```

---

# Philosophy

The improved brute force teaches the key observation:

> For a fixed starting point, keep extending until a duplicate appears.

This naturally evolves into:

```text
"Instead of restarting from every i,
can I reuse the previous work?"
```

That question leads directly to the **Sliding Window** solution (O(n)). 🚀

So the progression is:

```text
O(n³)  -> Generate all substrings
O(n²)  -> Extend until duplicate
O(n)   -> Sliding Window
```

This is exactly the thinking interviewers like to hear.