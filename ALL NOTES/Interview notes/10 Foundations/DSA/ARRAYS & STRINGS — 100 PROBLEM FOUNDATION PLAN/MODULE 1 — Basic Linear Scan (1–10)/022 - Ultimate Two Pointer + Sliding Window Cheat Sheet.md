---
notion_page_id: 3f5db6aa-17a8-81da-a21c-da5e2ad27cc6
---
Below is a **compact cheat sheet** to quickly decide between **Two Pointers** and **Sliding Window** when solving array/string problems.

---

# Ultimate Two Pointer + Sliding Window Cheat Sheet

```mermaid
flowchart TD
A[Problem on Array or String] --> B{Does problem mention subarray or substring?}

B -->|Yes| C{Is window size fixed?}
C -->|Yes| D[Fixed Sliding Window]
C -->|No| E[Dynamic Sliding Window]

B -->|No| F{Is array sorted?}

F -->|Yes| G[Opposite Two Pointer]

F -->|No| H{Need rearrangement or partition?}

H -->|Yes| I[Partition Pointer]

H -->|No| J{Triplets or k-sum?}

J -->|Yes| K[Multi Pointer]

J -->|No| L[Use HashMap or other technique]
```

---

# 1️⃣ Opposite Two Pointers

_(When array is sorted)_

### Signals

```java
sorted array
two numbers
pair sum
palindrome
```

### Idea

Start from **both ends**.

```java
left → small value
right → large value
```

### Visualization

```mermaid
graph LR
A1[1] --- A3[3] --- A4[4] --- A6[6] --- A8[8] --- A10[10]

L((Left))
R((Right))

L --> A1
R --> A10
```

---

# 2️⃣ Fixed Sliding Window

### Signals

```java
subarray size k
average of k elements
maximum sum of k
```

### Idea

Window size stays constant.

```java
add next element
remove previous element
```

### Visualization

```mermaid
graph LR
A2[2] --- A1[1] --- A5[5] --- A1b[1] --- A3[3]

L((L))
R((R))

L --> A2
R --> A5
```

---

# 3️⃣ Dynamic Sliding Window

### Signals

```java
longest substring
minimum window
continuous elements
```

### Idea

```java
expand window
shrink when invalid
```

### Visualization

```mermaid
graph LR
Aa[a] --- Bb[b] --- Cc[c] --- Da[a] --- Eb[b]

L((L))
R((R))
```

---

# 4️⃣ Fast & Slow Pointer

### Signals

```java
linked list
cycle
middle element
duplicate detection
```

### Idea

```java
slow → 1 step
fast → 2 steps
```

### Visualization

```mermaid
graph LR
A1[1] --> B2[2] --> C3[3] --> D4[4] --> E5[5] --> C3

S((Slow))
F((Fast))
```

---

# 5️⃣ Partition Pointer

### Signals

```java
rearrange array
move zeros
sort colors
partition
```

### Idea

```java
fast scans array
slow maintains correct position
```

### Visualization

```mermaid
graph LR
A0[0] --- A1[1] --- A0b[0] --- A3[3] --- A12[12]

S((slow))
F((fast))
```

---

# Quick Recognition Table

| Problem Signal       | Pattern           |
| -------------------- | ----------------- |
| sorted array         | two pointer       |
| subarray / substring | sliding window    |
| linked list cycle    | fast slow pointer |
| rearrange elements   | partition pointer |
| 3sum / ksum          | multi pointer     |

---

# Mental Model Used by Experienced Engineers

When reading a problem, quickly check:

```java
1️⃣ Sorted?
2️⃣ Subarray/substring?
3️⃣ Linked list?
4️⃣ Rearrangement?
5️⃣ Triplets?
```

One of these usually triggers the **correct pointer pattern**.

---

# Why These Patterns Matter

These techniques are extremely common in:

- **Algorithm interviews**
    
- **Streaming data processing**
    
- **Rate limiting**
    
- **Log analytics**
    
- **Fraud detection systems**
    

Because they process data in **O(n) time with minimal memory**.

---

✅ **Next step that will make everything click:**  
If you'd like, I can show you **10 classic interview problems where these pointer patterns are applied step-by-step**, including how to recognize the pattern instantly.