---
notion_page_id: 3f5db6aa-17a8-811b-8d84-da8aff42a1a2
---
## 🔥 LeetCode 424 — Longest Repeating Character Replacement

Let’s break this down the _right way_ — not just code, but **how to think like an interviewer expects**.

---

# 🧠 Problem Understanding (in simple words)

You’re given:

- A string `s` (only uppercase letters)
    
- An integer `k`
    

👉 You can **change at most k characters**

👉 Goal:

> Find the **length of the longest substring** where all characters can be made the same.

---

## 📌 Example

```
Input: s = "AABABBA", k = 1
Output: 4
```

👉 You can convert:

```
AABA → AAAA (change 1 'B')
```

---

# 🧠 Core Philosophy (IMPORTANT)

### ❌ Wrong Thinking (Most beginners)

- Try all substrings → brute force
    
- Replace characters → simulate
    

👉 Too slow (O(n²) or worse)

---

## ✅ Correct Thinking (Sliding Window Mindset)

> “Keep expanding the window as long as it's **valid**”

### 💡 What is a VALID window?

A window is valid if:

```
(window size - max frequency of a single char) ≤ k
```

---

## 🤯 Why this works?

Let’s say:

```
Window = AABAB
freq:
A = 3
B = 2
```

👉 Most frequent = 3 (A)

👉 To make all same:

```
Need to change remaining = 5 - 3 = 2
```

👉 If `k >= 2`, valid window

---

# 🧮 Key Formula

```
window_size - max_freq <= k
```

---

# 🧭 Algorithm (Sliding Window)

1. Use two pointers: `left`, `right`
    
2. Maintain frequency array `freq[26]`
    
3. Track `maxFreq`
    
4. Expand `right`
    
5. If invalid → shrink from `left`
    
6. Track max window size
    

---

# 💻 Code (Java)

```java
public int characterReplacement(String s, int k) {
    int[] freq = new int[26];
    int left = 0;
    int maxFreq = 0;
    int maxLength = 0;

    for (int right = 0; right < s.length(); right++) {
        char c = s.charAt(right);
        freq[c - 'A']++;

        maxFreq = Math.max(maxFreq, freq[c - 'A']);

        // If invalid window
        while ((right - left + 1) - maxFreq > k) {
            freq[s.charAt(left) - 'A']--;
            left++;
        }

        maxLength = Math.max(maxLength, right - left + 1);
    }

    return maxLength;
}
```

---

# ⚡ Dry Run (Important)

```
s = "AABABBA", k = 1
```

|Window|maxFreq|size|changes needed|valid?|
|---|---|---|---|---|
|AAB|2|3|1|✅|
|AABA|3|4|1|✅|
|AABAB|3|5|2|❌ shrink|

👉 Final answer = 4

---

# 🧠 Deep Insight (THIS IS INTERVIEW GOLD)

### ❗ Why we DON'T decrease maxFreq?

Even when window shrinks:

- `maxFreq` may become outdated
    

👉 BUT still works because:

- We only care about **valid window size**
    
- Overestimating maxFreq **doesn't break correctness**
    

👉 This is the trick most people miss 🔥

---

# 🧱 Brute Force Thinking (for interview explanation)

### Step-by-step thinking:

1. Generate all substrings
    
2. Count frequency
    
3. Check replacements needed
    
4. Track max length
    

👉 Time: **O(n² * 26)**

---

# 🚀 Optimized Approach

|Approach|Time|Space|
|---|---|---|
|Brute Force|O(n²)|O(1)|
|Sliding Window|**O(n)**|O(1)|

---

# 🧩 Pattern Recognition

This problem belongs to:

👉 **Sliding Window + Frequency Count**

---

# 🌍 Real-world Analogy

Imagine:

- You have a noisy signal (string)
    
- You can correct `k` errors
    

👉 Find the longest segment where signal becomes uniform

---

# 🎯 Interview-Ready Answer

> “We use a sliding window and maintain the count of the most frequent character.  
> If the number of characters to replace exceeds `k`, we shrink the window.  
> This ensures we always maintain the longest valid substring in O(n) time.”

---

# ❓ Common & Tricky Interview Questions

### 1. Why track only maxFreq?

👉 Because we only need dominant character

---

### 2. Why not recalculate maxFreq on shrink?

👉 Optimization — avoids O(26) every step

---

### 3. What if lowercase / Unicode?

👉 Use HashMap instead of array

---

### 4. Similar problems?

- Longest substring with at most K distinct chars
    
- Max consecutive ones III
    
- Minimum window substring
    

---

# 🧠 Final Philosophy

> 💡 “Don’t try to fix the string —  
> instead, find the largest window where fixing is possible.”

---

If you want, I can also:

- Show **visual sliding window animation**
    
- Solve using **HashMap approach**
    
- Compare with **Minimum Window Substring (very important)**

Let's do a **full dry run** for:

```text
s = "AAABBCCD"
k = 2
```

---

# Step 1: What are we trying to find?

Find the **longest substring** where we can replace at most `2` characters and make all characters the same.

---

## Window Notation

```text
[L........R]
```

We'll track:

```java
windowSize = right - left + 1
changesNeeded = windowSize - maxFreq
```

Valid if:

```java
changesNeeded <= k
```

---

# Initial State

```text
left = 0
right = 0

freq = {}
maxFreq = 0
maxLen = 0
```

---

# Iteration 1

```text
right = 0
A
```

Window:

```text
[A]
```

Frequency:

```text
A = 1
```

```text
maxFreq = 1
windowSize = 1

changesNeeded = 1 - 1 = 0
```

Valid ✅

```text
maxLen = 1
```

---

# Iteration 2

```text
right = 1
A
```

Window:

```text
[AA]
```

Frequency:

```text
A = 2
```

```text
maxFreq = 2
windowSize = 2

changesNeeded = 2 - 2 = 0
```

Valid ✅

```text
maxLen = 2
```

---

# Iteration 3

```text
right = 2
A
```

Window:

```text
[AAA]
```

Frequency:

```text
A = 3
```

```text
maxFreq = 3
windowSize = 3

changesNeeded = 3 - 3 = 0
```

Valid ✅

```text
maxLen = 3
```

---

# Iteration 4

```text
right = 3
B
```

Window:

```text
[AAAB]
```

Frequency:

```text
A = 3
B = 1
```

```text
maxFreq = 3
windowSize = 4

changesNeeded = 4 - 3 = 1
```

Valid ✅

Replace B → A

```text
AAAA
```

```text
maxLen = 4
```

---

# Iteration 5

```text
right = 4
B
```

Window:

```text
[AAABB]
```

Frequency:

```text
A = 3
B = 2
```

```text
maxFreq = 3
windowSize = 5

changesNeeded = 5 - 3 = 2
```

Valid ✅

Replace both B's

```text
AAAAA
```

```text
maxLen = 5
```

---

# Iteration 6

```text
right = 5
C
```

Window:

```text
[AAABBC]
```

Frequency:

```text
A = 3
B = 2
C = 1
```

```text
maxFreq = 3
windowSize = 6

changesNeeded = 6 - 3 = 3
```

Invalid ❌

Need shrink.

---

## Shrink Once

Remove leftmost A

```text
left = 1

Window:

[AABBC]
```

Frequency:

```text
A = 2
B = 2
C = 1
```

Notice:

```text
maxFreq still remains 3
```

(important trick)

```text
windowSize = 5

changesNeeded = 5 - 3 = 2
```

Valid again ✅

```text
maxLen = 5
```

---

# Iteration 7

```text
right = 6
C
```

Window:

```text
[AABBCC]
```

Frequency:

```text
A = 2
B = 2
C = 2
```

```text
windowSize = 6
maxFreq = 3

changesNeeded = 6 - 3 = 3
```

Invalid ❌

Shrink.

Remove A

```text
left = 2
```

Window:

```text
[ABBCC]
```

Frequency:

```text
A = 1
B = 2
C = 2
```

```text
windowSize = 5

changesNeeded = 5 - 3 = 2
```

Valid ✅

```text
maxLen = 5
```

---

# Iteration 8

```text
right = 7
D
```

Window:

```text
[ABBCCD]
```

Frequency:

```text
A = 1
B = 2
C = 2
D = 1
```

```text
windowSize = 6

changesNeeded = 6 - 3 = 3
```

Invalid ❌

Shrink.

Remove A

```text
left = 3
```

Window:

```text
[BBCCD]
```

Frequency:

```text
B = 2
C = 2
D = 1
```

```text
windowSize = 5

changesNeeded = 5 - 3 = 2
```

Valid ✅

---

# Final Answer

```text
maxLen = 5
```

---

# Visual Timeline

```text
A                    len=1
AA                   len=2
AAA                  len=3
AAAB                 len=4
AAABB                len=5  ← best

AAABBC     invalid
 AABBC     valid

AABBCC     invalid
 ABBCC     valid

ABBCCD     invalid
 BBCCD     valid
```

---

# Most Important Observation

At the best window:

```text
AAABB
```

Frequency:

```text
A = 3
B = 2
```

To make all same:

```text
AAABB
↓↓
AAAAA
```

Need exactly:

```text
5 - 3 = 2 replacements
```

which equals `k`.

Therefore:

```text
Longest Repeating Character Replacement = 5
```

### Interview Philosophy

When solving Sliding Window problems, don't think:

> "How do I actually replace the characters?"

Think:

> "How many characters WOULD I need to replace?"

That count is:

```text
windowSize - maxFreq
```

and that single formula drives the entire solution. 🚀

This is the most confusing part of LeetCode 424.

---

# First, what is `maxFreq`?

```java
maxFreq = maximum frequency of any character seen in the current/previous window
```

Example:

```text
AAABB
```

Frequency:

```text
A = 3
B = 2
```

So:

```java
maxFreq = 3
```

---

# Normal Intuition

When we shrink:

```text
AAABB
↓ remove A
AABB
```

Frequency becomes:

```text
A = 2
B = 2
```

Actual max frequency is now:

```java
2
```

So many people think:

```java
maxFreq = 2;
```

must be updated.

---

# But the optimized solution DOES NOT do that

It keeps:

```java
maxFreq = 3;
```

even though current window has no character appearing 3 times.

This looks wrong.

---

# Let's see what happens

Suppose:

```text
Window = AABB
```

Actual frequencies:

```text
A = 2
B = 2
```

Actual:

```java
actualMaxFreq = 2
```

But our variable contains:

```java
maxFreq = 3
```

(stale value)

---

Now compute validity.

Actual calculation:

```java
windowSize - actualMaxFreq

4 - 2 = 2
```

---

Our calculation:

```java
windowSize - maxFreq

4 - 3 = 1
```

---

We are underestimating replacements needed.

So we may think:

```text
valid
```

when actually it isn't.

---

# Why doesn't this break the answer?

Because `maxFreq` only moves upward.

It never decreases.

Imagine timeline:

```text
A
AA
AAA
AAAB
AAABB
```

At some point:

```text
maxFreq = 3
```

was REAL.

A character actually appeared 3 times.

---

Later after shrinking:

```text
AABB
```

the 3 no longer exists.

But we keep:

```java
maxFreq = 3
```

---

# Key Observation

We never use `maxFreq` to compute the answer directly.

We only use it to decide:

```java
Should I shrink?
```

---

A stale `maxFreq` may allow a window to stay larger than it should.

But that's okay.

Why?

Because that large window could only exist because earlier we had a real character count of 3 that created it.

---

# Example

```text
AAABB
```

At this moment:

```java
maxFreq = 3
```

This is real.

Window size:

```java
5
```

Needed replacements:

```java
5 - 3 = 2
```

Valid.

Answer can be 5.

---

Later:

```text
AABB
```

Actual max:

```java
2
```

But stale max:

```java
3
```

Window size:

```java
4
```

Still okay.

Notice:

```java
answer = max(answer, 4)
```

But answer is already:

```java
5
```

from a genuinely valid window.

So no damage.

---

# The Big Proof Idea

A stale `maxFreq` can make us shrink **later**.

It cannot make us produce an answer larger than what was achievable when that frequency actually existed.

Therefore:

```text
stale maxFreq
=
may keep some invalid windows alive
=
never creates an impossible answer
```

---

# What if we recalculate maxFreq every shrink?

We can do it.

```java
while(invalid){
    freq[leftChar]--;
    left++;

    recompute maxFreq from freq[];
}
```

For uppercase letters:

```java
26 operations
```

every shrink.

Time:

```java
O(26 * n)
```

Still accepted.

---

# Why Interviewers Love This Trick

Because the optimized solution realizes:

> We don't need an exact max frequency.
> 
> We only need a frequency that is never smaller than the true best frequency we've seen.

That allows:

```java
maxFreq = Math.max(maxFreq, freq[currentChar]);
```

and never decreases.

---

## Mental Model

Think of `maxFreq` as:

```text
"Highest mountain ever seen"
```

not

```text
"Highest mountain currently inside the window"
```

When the window moves:

```text
current mountain may shrink
```

but we keep remembering:

```text
highest mountain ever reached
```

That memory is enough to correctly find the longest valid window in O(n). 🚀