---
notion_page_id: 3f5db6aa-17a8-81f1-8337-ec706276ca6f
---
Great. The **biggest difficulty in interviews is not coding — it is recognizing the pattern quickly.**  
Senior engineers often identify the correct pattern in **a few seconds** by looking for **signals in the problem statement**.

I'll show you the **Pointer Pattern Recognition Trick**.

---

# The 5-Second Pattern Recognition Trick

When you read a problem, your brain should automatically check **these signals**.

```mermaid
flowchart TD
A[Read Problem] --> B{Is array sorted?}

B -->|Yes| C[Opposite Two Pointer]

B -->|No| D{Subarray or substring?}

D -->|Yes| E[Sliding Window]

D -->|No| F{Linked List?}

F -->|Yes| G[Fast Slow Pointer]

F -->|No| H{Rearranging elements?}

H -->|Yes| I[Partition Pointer]

H -->|No| J{Triplet or k elements sum?}

J -->|Yes| K[Multi Pointer Pattern]
```

This decision tree works for **a huge number of problems**.

---

# 1️⃣ Signal → Sorted Array

If the problem says:

```
sorted array
increasing order
non-decreasing order
```

Your brain should immediately think:

```
TWO POINTER
```

Example problems

- Two Sum II
    
- Container with Most Water
    
- Valid Palindrome
    

Example idea

```
smallest + largest
```

```mermaid
graph LR
A[small] --- B --- C --- D --- E[large]

L((left))
R((right))
```

---

# 2️⃣ Signal → Subarray / Substring

If you see words like

```
subarray
substring
window
continuous
longest
shortest
```

Your brain should trigger:

```
SLIDING WINDOW
```

Example problems

- Longest substring without repeating characters
    
- Minimum window substring
    
- Maximum sum subarray of size K
    

Visualization

```mermaid
graph LR
A[1] --- B[2] --- C[3] --- D[4] --- E[5]

L((left))
R((right))

L --> B
R --> D
```

The window grows and shrinks.

---

# 3️⃣ Signal → Linked List

If the problem involves

```
cycle
middle element
loop
duplicate detection
```

Think

```
FAST & SLOW POINTER
```

Visualization

```mermaid
graph LR
A[1] --> B[2] --> C[3] --> D[4] --> E[5] --> C

S((slow))
F((fast))
```

Fast moves twice as fast.

Eventually

```
fast catches slow
```

---

# 4️⃣ Signal → Rearranging Elements

If the problem says

```
move zeros
sort colors
partition
rearrange array
```

Think

```
PARTITION POINTER
```

Example

```
[0,1,0,3,12]
```

Goal

```
move zeros to end
```

Visualization

```mermaid
graph LR
A0[0] --- A1[1] --- A0b[0] --- A3[3] --- A12[12]

S((slow))
F((fast))
```

---

# 5️⃣ Signal → Triplets or K Elements

If problem says

```
3 numbers
triplet
4 sum
k sum
```

Think

```
FIX ONE + TWO POINTER
```

Example

```
3Sum
```

Visualization

```mermaid
graph LR
A[-4] --- B[-1] --- C[-1] --- D[0] --- E[1] --- F[2]

F1((fixed))
L((left))
R((right))
```

---

# The Ultimate Recognition Table

|If you see this|Think this|
|---|---|
|sorted array|two pointer|
|subarray / substring|sliding window|
|linked list|fast slow pointer|
|rearrange array|partition pointer|
|3sum / ksum|multi pointer|

---

# Real Interview Example

Problem

```
Find longest substring without repeating characters
```

Signal

```
substring
```

Brain instantly says

```
Sliding Window
```

---

# Senior Engineer Thought Process

When reading a problem:

```
1. Sorted?
2. Subarray?
3. Linked list?
4. Rearrangement?
5. K sum?
```

One of these **usually triggers the pattern**.

---

# Final Insight

Most array/string problems are combinations of:

```
Two pointer
Sliding window
HashMap
Binary search
```

Mastering these **4 patterns solves the majority of interview problems**.

---

If you'd like, I can also show you something **extremely powerful next**:

### The **“Sliding Window Master Pattern”**

It is considered **one of the most important algorithmic techniques**, and mastering it solves **dozens of hard interview problems**.