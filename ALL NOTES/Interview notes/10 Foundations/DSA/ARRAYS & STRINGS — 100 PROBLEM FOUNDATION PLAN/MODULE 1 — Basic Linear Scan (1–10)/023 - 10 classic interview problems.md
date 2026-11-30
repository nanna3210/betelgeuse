---
notion_page_id: 3f5db6aa-17a8-8160-b67d-c1364ce1f09b
---
Below are **10 classic interview problems** that map directly to the pointer patterns you learned.  
For each one you’ll see:

- **Signal in the problem**
    
- **Pattern to use**
    
- **Idea**
    
- **Visualization**
    

This will train your brain to **recognize patterns instantly**.

---

# 1️⃣ Two Sum II (Sorted Array)

## Problem

Find two numbers whose sum equals target.

```java
[2,7,11,15]
target = 9
```

Answer

```java
2 + 7
```

---

## Signal

```java
sorted array
pair sum
```

Pattern

```java
Opposite Two Pointer
```

---

## Visualization

```mermaid
graph LR
A2[2] --- A7[7] --- A11[11] --- A15[15]

L((Left))
R((Right))

L --> A2
R --> A15
```

Logic

```java
sum > target → move right
sum < target → move left
```

---

# 2️⃣ Container With Most Water

## Problem

```java
[1,8,6,2,5,4,8,3,7]
```

Find two lines that form **maximum water container**.

---

## Signal

```java
choose two ends
maximize area
```

Pattern

```java
Opposite Two Pointer
```

---

## Visualization

```mermaid
graph LR
A1[1] --- A8[8] --- A6[6] --- A2[2] --- A5[5] --- A4[4] --- A8b[8] --- A3[3] --- A7[7]

L((Left))
R((Right))
```

Move pointer with **smaller height**.

---

# 3️⃣ Valid Palindrome

Example

```java
racecar
```

---

## Signal

```java
compare characters from ends
```

Pattern

```java
Two pointer
```

---

## Visualization

```mermaid
graph LR
Ar[r] --- Aa[a] --- Ac[c] --- Ae[e] --- Ac2[c] --- Aa2[a] --- Ar2[r]

L((Left))
R((Right))
```

---

# 4️⃣ Maximum Sum Subarray of Size K

```java
[2,1,5,1,3,2]
k = 3
```

Answer

```java
[5,1,3]
```

---

## Signal

```java
subarray size k
```

Pattern

```java
Fixed Sliding Window
```

---

## Visualization

```mermaid
graph LR
A2[2] --- A1[1] --- A5[5] --- A1b[1] --- A3[3] --- A2b[2]

L((L))
R((R))
```

---

# 5️⃣ Longest Substring Without Repeating Characters

Example

```java
abcabcbb
```

Answer

```java
abc
```

---

## Signal

```java
substring
longest
no repeating
```

Pattern

```java
Dynamic Sliding Window
```

---

## Visualization

```mermaid
graph LR
Aa[a] --- Bb[b] --- Cc[c] --- Da[a] --- Eb[b] --- Fc[c]

L((L))
R((R))
```

---

# 6️⃣ Minimum Size Subarray Sum

Example

```java
target = 7
[2,3,1,2,4,3]
```

Answer

```java
[4,3]
```

---

## Signal

```java
minimum length
subarray sum
```

Pattern

```java
Sliding window shrink
```

---

# 7️⃣ Move Zeros

Example

```java
[0,1,0,3,12]
```

Result

```java
[1,3,12,0,0]
```

---

## Signal

```java
rearrange array
move elements
```

Pattern

```java
Partition pointer
```

---

## Visualization

```mermaid
graph LR
A0[0] --- A1[1] --- A0b[0] --- A3[3] --- A12[12]

S((slow))
F((fast))
```

---

# 8️⃣ Linked List Cycle

Example

```java
1 → 2 → 3 → 4 → 5
        ↑       ↓
        ←-------
```

---

## Signal

```java
cycle
linked list
```

Pattern

```java
Fast Slow Pointer
```

---

## Visualization

```mermaid
graph LR
A1[1] --> B2[2] --> C3[3] --> D4[4] --> E5[5] --> C3

S((Slow))
F((Fast))
```

---

# 9️⃣ 3Sum

Example

```java
[-1,0,1,2,-1,-4]
```

Triplets

```java
[-1,-1,2]
[-1,0,1]
```

---

## Signal

```java
triplet
3 numbers
```

Pattern

```java
Fix one + two pointers
```

---

## Visualization

```mermaid
graph LR
A-4[-4] --- A-1[-1] --- A-1b[-1] --- A0[0] --- A1[1] --- A2[2]

F((Fixed))
L((Left))
R((Right))
```

---

# 🔟 Fruit Into Baskets

Example

```java
[1,2,1,2,3]
```

Longest subarray with **2 types**.

Answer

```java
[1,2,1,2]
```

---

## Signal

```java
two types
longest subarray
```

Pattern

```java
Sliding window + hashmap
```

---

# Master Pattern Map

```mermaid
flowchart TD

A[Array or String Problem] --> B{Sorted?}

B -->|Yes| C[Two Pointer]

B -->|No| D{Subarray or substring?}

D -->|Yes| E[Sliding Window]

D -->|No| F{Linked List?}

F -->|Yes| G[Fast Slow Pointer]

F -->|No| H{Rearrange array?}

H -->|Yes| I[Partition Pointer]

H -->|No| J{Triplets?}

J -->|Yes| K[Multi Pointer]
```

---

# Final Insight

If you master these **4 core techniques**:

```java
Two Pointer
Sliding Window
HashMap
Binary Search
```

you can solve **most array/string interview problems**.

---

✅ If you'd like, I can also show you something **extremely valuable for mastering algorithms**:

**The 8 Core Algorithm Patterns that solve ~80% of LeetCode / FAANG interview questions.**