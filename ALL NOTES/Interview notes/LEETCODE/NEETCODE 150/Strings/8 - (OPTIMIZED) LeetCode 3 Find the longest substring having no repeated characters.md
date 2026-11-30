---
notion_page_id: 3f5db6aa-17a8-8155-8332-f776b8e7b4cc
---
Great. Now let's see **how the O(n²) brute force naturally becomes O(n)**.

---

# O(n²) Approach Recap

```java
for (int i = 0; i < n; i++) {

    Set<Character> set = new HashSet<>();

    for (int j = i; j < n; j++) {

        if (set.contains(s.charAt(j))) {
            break;
        }

        set.add(s.charAt(j));
        maxLength = Math.max(maxLength, j - i + 1);
    }
}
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
abca ❌
```

Stop.

---

### i = 1

Again we start from scratch:

```text
b
bc
bca
bcab ❌
```

Notice something?

---

# The Waste

When moving from:

```text
abc
```

to

```text
bca
```

we are recomputing almost everything.

We already know:

```text
bc
```

was unique.

Why rebuild the set again?

---

# Key Observation

Instead of:

```text
Start over from every i
```

Can we simply:

```text
Move left pointer forward
```

and reuse the existing window?

---

# Sliding Window Idea

Maintain:

```text
[left .... right]
```

such that:

```text
All characters are unique
```

---

## Example

```text
abcabcbb
```

Initially:

```text
L
R
a b c a b c b b
```

Window:

```text
a
```

Set:

```text
[a]
```

Length = 1

---

Expand Right

```text
L
  R
a b c a b c b b
```

Window:

```text
ab
```

Set:

```text
[a,b]
```

Length = 2

---

Expand Right

```text
L
    R
a b c a b c b b
```

Window:

```text
abc
```

Set:

```text
[a,b,c]
```

Length = 3

---

Expand Again

```text
L
      R
a b c a b c b b
```

Current char:

```text
a
```

Already exists.

Duplicate ❌

---

# What Brute Force Would Do

Restart from:

```text
b
```

and build everything again.

---

# What Sliding Window Does

Remove from left until duplicate disappears.

Remove:

```text
a
```

Window becomes:

```text
bc
```

Set:

```text
[b,c]
```

Now add new:

```text
a
```

Window:

```text
bca
```

Set:

```text
[b,c,a]
```

Unique again ✅

---

# Why O(n)?

Look carefully.

---

## Right Pointer

Moves:

```text
0 → n-1
```

Exactly once.

---

## Left Pointer

Moves:

```text
0 → n-1
```

At most once.

---

### Important

Neither pointer moves backward.

```text
left  →→→→→→→
right →→→→→→→
```

Total movements:

```text
n + n
```

Therefore:

```text
O(2n)
```

which becomes:

```text
O(n)
```

---

# Visual Timeline

For:

```text
abcabcbb
```

```text
[a]
[ab]
[abc]

duplicate a

remove a
[bca]

duplicate b

remove b
[cab]

duplicate c

remove c
[abc]

duplicate b

remove a
[bcb]

remove b
[cb]

add b
[cb]
```

Notice:

Every character enters the window once and leaves the window once.

That's the magic.

---

# Code

```java
class Solution {

    public int lengthOfLongestSubstring(String s) {

        Set<Character> set = new HashSet<>();

        int left = 0;
        int maxLength = 0;

        for (int right = 0; right < s.length(); right++) {

            char ch = s.charAt(right);

            while (set.contains(ch)) {
                set.remove(s.charAt(left));
                left++;
            }

            set.add(ch);

            maxLength = Math.max(maxLength,
                                 right - left + 1);
        }

        return maxLength;
    }
}
```

---

# Interview Explanation

> We maintain a sliding window containing only unique characters. Whenever the character at the right pointer already exists in the window, we shrink the window from the left until the duplicate is removed. Since each character is added and removed at most once, both pointers traverse the string only once, giving O(n) time complexity.

---

## Pattern Recognition

Whenever you hear:

- Longest substring
    
- No repeating characters
    
- Unique elements
    
- At most K distinct characters
    

Think:

```text
Variable Size Sliding Window
+
HashSet / HashMap
```

This is one of the most important sliding window patterns and is the foundation for problems like:

- LeetCode 3
    
- LeetCode 159
    
- LeetCode 340
    
- LeetCode 424
    
- LeetCode 76 (Minimum Window Substring)