---
notion_page_id: 3f5db6aa-17a8-8126-b622-ef37fbfb7ccd
---
Got it, Nanna 👍 — thanks for the honest feedback.  
Let me **improve the previous style (which you liked)** and **add the variable values + Mermaid + clearer explanation** without making it messy.

---

# Longest Substring Without Repeating Characters

## Sliding Window (Step-by-Step)

### Problem

Given a string `s`, return the **length of the longest substring without repeating characters**.

Example

```
Input  : "abcabcbb"
Output : 3
Explanation : "abc"
```

---

# Core Philosophy (Important for Interviews)

Sliding window means:

```
Expand → Process → Shrink
```

We maintain a **window of unique characters**.

Two pointers control the window:

```
left  → start of window
right → end of window
```

Rules:

1. Move `right` to expand the window
    
2. If duplicate appears → move `left` until duplicate removed
    
3. Track **maximum window length**
    

---

# Variables

|Variable|Meaning|
|---|---|
|`left`|start of window|
|`right`|end of window|
|`set`|characters inside window|
|`maxLength`|longest substring|

---

# Input String

```
String : a  b  c  a  b  c  b  b
Index  : 0  1  2  3  4  5  6  7
```

---

# Step-by-Step Sliding Window

### Step 1

```
right = 0
char  = 'a'
left  = 0
```

Window

```
[a]
```

Set

```
{a}
```

Length

```
right - left + 1 = 1
```

```
maxLength = 1
```

---

### Step 2

```
right = 1
char  = 'b'
left  = 0
```

Window

```
[a b]
```

Set

```
{a,b}
```

Length

```
2
```

```
maxLength = 2
```

---

### Step 3

```
right = 2
char = 'c'
```

Window

```
[a b c]
```

Set

```
{a,b,c}
```

Length

```
3
```

```
maxLength = 3
```

---

### Step 4 (Duplicate Appears)

```
right = 3
char = 'a'
```

But `a` already exists in the set.

So we **shrink the window**.

Remove `s[left]`

```
remove 'a'
left = 1
```

Now add new `a`.

Window

```
[b c a]
```

Set

```
{b,c,a}
```

Length

```
3
```

---

### Step 5

```
right = 4
char = 'b'
```

Duplicate again.

Remove from left:

```
remove 'b'
left = 2
```

Window

```
[c a b]
```

---

### Step 6

```
right = 5
char = 'c'
```

Duplicate again.

```
remove 'c'
left = 3
```

Window

```
[a b c]
```

---

### Step 7

```
right = 6
char = 'b'
```

Duplicate.

Remove until removed:

```
remove 'a'
left = 4

remove 'b'
left = 5
```

Window

```
[c b]
```

---

### Step 8

```
right = 7
char = 'b'
```

Duplicate again.

```
remove 'c'
left = 6

remove 'b'
left = 7
```

Window

```
[b]
```

---

# Final Result

```
maxLength = 3
```

Longest substring examples:

```
abc
bca
cab
```

---

# Sliding Window Visualization

```
[a] → max=1

[a b] → max=2

[a b c] → max=3

[a b c a]
 shrink
[b c a]

[b c a b]
 shrink
[c a b]

[c a b c]
 shrink
[a b c]
```

---

# Mermaid Flow Diagram

```mermaid
flowchart TD

A(Start)
B[Initialize left = 0, right = 0]
C{Is current char already in set?}
D[Add character to set]
E[Update max length]
F[Move right pointer]
G[Remove char at left]
H[Move left pointer]

A --> B
B --> C

C -- No --> D
D --> E
E --> F
F --> C

C -- Yes --> G
G --> H
H --> C
```

---

# Java Implementation

```java
import java.util.*;

public class LongestSubstring {

    public static int lengthOfLongestSubstring(String s) {

        Set<Character> set = new HashSet<>();

        int left = 0;
        int maxLength = 0;

        for (int right = 0; right < s.length(); right++) {

            char c = s.charAt(right);

            while (set.contains(c)) {
                set.remove(s.charAt(left));
                left++;
            }

            set.add(c);

            maxLength = Math.max(maxLength, right - left + 1);
        }

        return maxLength;
    }

    public static void main(String[] args) {
        System.out.println(lengthOfLongestSubstring("abcabcbb"));
    }
}
```

---

# Time Complexity

```
O(n)
```

Because each character is:

```
added once
removed once
```

---

# Interview-Ready Explanation

> We maintain a sliding window using two pointers (`left`, `right`).  
> A HashSet keeps track of characters in the current window.  
> If a duplicate character appears, we shrink the window from the left until the duplicate is removed.  
> At every step we update the maximum window length.

Time complexity **O(n)**.

---

✅ If you want, I can also show you the **4 core Sliding Window patterns** that solve **almost every LeetCode sliding window problem** (this is a very powerful interview trick).
Let's do a **complete dry run for `"ABCDEE"`** using the sliding window logic.

We use the code logic you asked about:

```java
char c = s.charAt(right);

while (set.contains(c)) {
    set.remove(s.charAt(left));
    left++;
}

set.add(c);
maxLength = Math.max(maxLength, right - left + 1);
```

---

# 1. Input

```
String = ABCDEE
Index  = 012345
```

Variables initially

```
left = 0
right = 0
set = {}
maxLength = 0
```

---

# 2. Step-by-Step Dry Run

|Step|right|char|left|set before|Action|window|maxLength|
|---|---|---|---|---|---|---|---|
|1|0|A|0|{}|add A|A|1|
|2|1|B|0|{A}|add B|AB|2|
|3|2|C|0|{A,B}|add C|ABC|3|
|4|3|D|0|{A,B,C}|add D|ABCD|4|
|5|4|E|0|{A,B,C,D}|add E|ABCDE|5|
|6|5|E|0|{A,B,C,D,E}|duplicate → shrink|BCDEE → then CDE → then DE → then E|5|

Final answer

```
maxLength = 5
```

Longest substring

```
ABCDE
```

---

# 3. Detailed Step Walkthrough

## Step 1

```
right = 0
char = A
```

Window

```
[A]
```

Set

```
{A}
```

```
maxLength = 1
```

---

## Step 2

```
right = 1
char = B
```

Window

```
[A B]
```

Set

```
{A,B}
```

```
maxLength = 2
```

---

## Step 3

```
right = 2
char = C
```

Window

```
[A B C]
```

Set

```
{A,B,C}
```

```
maxLength = 3
```

---

## Step 4

```
right = 3
char = D
```

Window

```
[A B C D]
```

Set

```
{A,B,C,D}
```

```
maxLength = 4
```

---

## Step 5

```
right = 4
char = E
```

Window

```
[A B C D E]
```

Set

```
{A,B,C,D,E}
```

```
maxLength = 5
```

---

# 4. Step 6 (Duplicate Appears)

```
right = 5
char = E
```

But

```
set.contains(E) = true
```

So we enter the **while loop**.

---

### Iteration 1

Remove `A`

```
left = 1
set = {B,C,D,E}
```

Still duplicate.

---

### Iteration 2

Remove `B`

```
left = 2
set = {C,D,E}
```

Still duplicate.

---

### Iteration 3

Remove `C`

```
left = 3
set = {D,E}
```

Still duplicate.

---

### Iteration 4

Remove `D`

```
left = 4
set = {E}
```

Still duplicate.

---

### Iteration 5

Remove `E`

```
left = 5
set = {}
```

Now duplicate removed.

Add new `E`.

```
set = {E}
window = [E]
```

---

# 5. Window Movement Visualization

```
Step1
[A]

Step2
[A B]

Step3
[A B C]

Step4
[A B C D]

Step5
[A B C D E]  ← longest

Step6
[A B C D E E]
 duplicate

remove A
[B C D E E]

remove B
[C D E E]

remove C
[D E E]

remove D
[E E]

remove E
[E]
```

---

# 6. Pointer Movement

```
Initial
L=0 R=0

A B C D E E
^
```

Expand window

```
A B C D E E
^ ^ ^ ^ ^
```

Duplicate occurs

Shrink

```
A B C D E E
        ^ ^
```

---

# 7. Key Insight

Even though the string length is **6**, the longest unique substring is

```
ABCDE
```

Length

```
5
```

---

# 8. Why the Algorithm is O(n)

Each character is:

```
added once
removed once
```

So total operations are linear.

```
Time Complexity = O(n)
```

---

If you want, I can also show you **the most important insight of sliding window**:

The **3 fundamental window types used in almost every LeetCode sliding window problem.**

Once you know them, problems become **much easier to solve.**