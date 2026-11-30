---
notion_page_id: 3f5db6aa-17a8-81fa-96a0-f5e22f39b054
---
## LeetCode 424 in One Sentence

Given a string and an integer `k`, find the **length of the longest substring that can be converted into a substring containing only one repeating character by replacing at most `k` characters.**

---

## Example 1

### Input

```text
s = "AABAB"
k = 1
```

### Can we take the entire string?

```text
A A B A B
```

To make all characters same:

```text
A A B A B
    ↓   ↓
A A A A A
```

Need:

```text
2 replacements
```

But:

```text
k = 1
```

❌ Not allowed

---

### Longest valid substring

```text
A A B A
```

Replace:

```text
B → A
```

Result:

```text
A A A A
```

Used:

```text
1 replacement
```

✅ Allowed

Length:

```text
4
```

### Output

```text
4
```

---

## Example 2

### Input

```text
s = "AABAB"
k = 2
```

Entire string:

```text
A A B A B
```

Replace:

```text
B → A
B → A
```

Result:

```text
A A A A A
```

Used:

```text
2 replacements
```

✅ Allowed

Length:

```text
5
```

### Output

```text
5
```

---

## Example 3

### Input

```text
s = "ABBB"
k = 1
```

Replace:

```text
A → B
```

Result:

```text
B B B B
```

Length:

```text
4
```

### Output

```text
4
```

---

## What the Problem is NOT Asking

❌ Not asking to modify the whole string.

❌ Not asking to return the substring.

❌ Not asking which character to replace.

---

## What It IS Asking

✅ Find the **maximum length** of a substring that can become:

```text
AAAAAA
```

or

```text
BBBBBB
```

or

```text
CCCCCC
```

This is exactly the right question to ask.

For interview problems, don't jump to the optimal solution. First ask:

> **If I knew nothing about sliding windows, how would I solve it?**

That's where the brute force comes from.

---

# Step 1: Understand What We Need

Input:

```text
s = "AABAB"
k = 1
```

Question:

> What is the longest substring that can be made entirely of one character using at most 1 replacement?

---

# Step 2: Think Like a Human

A human would say:

> "Let me check every possible substring."

For:

```text
AABAB
```

Substrings:

```text
A
AA
AAB
AABA
AABAB

A
AB
ABA
ABAB

B
BA
BAB

A
AB

B
```

---

# Step 3: For Each Substring

Ask:

> How many replacements do I need to make all characters identical?

Example:

```text
AABA
```

Frequency:

```text
A = 3
B = 1
```

Keep the majority:

```text
A
```

Replace:

```text
B -> A
```

Needed:

```text
1 replacement
```

Since:

```text
1 <= k
```

Valid.

Length:

```text
4
```

---

Another substring:

```text
AABAB
```

Frequency:

```text
A = 3
B = 2
```

Keep:

```text
A
```

Replace:

```text
2 B's
```

Need:

```text
2 replacements
```

But:

```text
k = 1
```

Invalid.

---

# The Philosophy

The most important observation is:

## Which character should I convert everything into?

Suppose:

```text
A A B A B
```

Options:

### Convert all to A

Need:

```text
2 replacements
```

### Convert all to B

Need:

```text
3 replacements
```

Which is better?

```text
Convert to A
```

because A occurs more often.

---

This leads to the insight:

> Always keep the most frequent character and replace everything else.

---

# The Magic Formula

For any substring:

```text
Length = total chars
MaxFreq = frequency of most common char
```

Needed replacements:

```text
Length - MaxFreq
```

Example:

```text
A A B A B
```

Length:

```text
5
```

Max frequency:

```text
3
```

Needed:

```text
5 - 3
=
2
```

---

# Brute Force Algorithm

For every substring:

```text
1. Build frequency map
2. Find max frequency
3. Calculate:

   replacementsNeeded =
   substringLength - maxFrequency

4. If replacementsNeeded <= k
      update answer
```

---

# Mermaid View

```mermaid
flowchart TD

A[Generate Substring] --> B[Count Frequency]

B --> C[Find Max Frequency]

C --> D[Length - MaxFreq]

D --> E{<= k ?}

E -->|Yes| F[Update Answer]

E -->|No| G[Discard]

F --> H[Next Substring]
G --> H
```

---

# Brute Force Code

```java
public int characterReplacement(String s, int k) {

    int maxLen = 0;

    for (int i = 0; i < s.length(); i++) {

        int[] freq = new int[26];

        int maxFreq = 0;

        for (int j = i; j < s.length(); j++) {

            char ch = s.charAt(j);

            freq[ch - 'A']++;

            maxFreq = Math.max(maxFreq,
                               freq[ch - 'A']);

            int len = j - i + 1;

            int replacementsNeeded =
                    len - maxFreq;

            if (replacementsNeeded <= k) {
                maxLen = Math.max(maxLen, len);
            }
        }
    }

    return maxLen;
}
```

---

# Time Complexity

Outer loop:

```text
N
```

Inner loop:

```text
N
```

Frequency update:

```text
O(1)
```

Total:

```text
O(N²)
```

---

# Interview Philosophy

The thought process should be:

```text
1. Try all substrings.
2. For each substring determine if it's valid.
3. Ask:
   "What makes a substring valid?"
4. Realize:

   replacementsNeeded
   =
   length - maxFrequency

5. Then optimize the substring generation
   using Sliding Window.
```

This is exactly how many interviewers expect you to arrive at the optimal solution. They care less about memorizing Sliding Window and more about discovering the formula:

```text
replacementsNeeded = windowLength - maxFrequency
```

Once you discover that formula, the sliding window solution becomes almost inevitable.