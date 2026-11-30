---
notion_page_id: 3f5db6aa-17a8-816e-b163-cc7ff427fd8a
---
Sliding Window is one of the **most powerful pointer techniques**.  
Many **medium and hard interview problems** reduce to this pattern.

I'll explain it in the structure you prefer:

- What it is
    
- Why it exists
    
- Philosophy
    
- Diagram
    
- Real example
    
- Real-world use
    
- Interview answer
    
- Common tricky questions
    

---

# 1. What is Sliding Window

Sliding Window is a technique where we maintain a **dynamic range of elements** inside an array or string.

Instead of checking **all subarrays (O(n²))**, we maintain a **window that expands and shrinks**.

```
[left ........ right]
```

Both pointers move forward.

---

# 2. Why Sliding Window Exists

Suppose we want to find:

```
maximum sum of subarray of size 3
```

Brute force approach

```
check every subarray
```

Example

```
[2,1,5,1,3,2]
```

Subarrays

```
2,1,5
1,5,1
5,1,3
1,3,2
```

Brute force complexity

```
O(n*k)
```

Sliding window reduces this to

```
O(n)
```

---

# 3. Philosophy Behind Sliding Window

The key idea:

```
Reuse previous computation
```

Instead of recalculating the entire window.

Example

```
[2,1,5]
```

Sum = 8

Next window

```
[1,5,1]
```

Instead of recomputing:

```
remove 2
add 1
```

---

# 4. Sliding Window Visualization

Array

```
[2,1,5,1,3,2]
```

Window size = 3

```mermaid
graph LR
A2[2] --- A1[1] --- A5[5] --- A1b[1] --- A3[3] --- A2b[2]

L((left))
R((right))

L --> A2
R --> A5
```

Current window

```
[2,1,5]
```

Move window

```mermaid
graph LR
A2[2] --- A1[1] --- A5[5] --- A1b[1] --- A3[3] --- A2b[2]

L((left))
R((right))

L --> A1
R --> A1b
```

Window becomes

```
[1,5,1]
```

---

# 5. Sliding Window Flow

```mermaid
flowchart TD
A[Start] --> B[Expand right pointer]

B --> C{Window valid?}

C -->|Yes| D[Update result]

C -->|No| E[Move left pointer]

D --> B
E --> B
```

Key idea

```
Right pointer expands window
Left pointer shrinks window
```

---

# 6. Java Example

Problem

```
Maximum sum of subarray size k
```

Code

```java
public class SlidingWindow {

    public static void main(String[] args) {

        int arr[] = {2,1,5,1,3,2};
        int k = 3;

        int windowSum = 0;
        int maxSum = 0;

        for(int i = 0; i < k; i++){
            windowSum += arr[i];
        }

        maxSum = windowSum;

        for(int right = k; right < arr.length; right++){

            windowSum += arr[right];
            windowSum -= arr[right-k];

            maxSum = Math.max(maxSum, windowSum);
        }

        System.out.println(maxSum);
    }
}
```

Output

```
9
```

Subarray

```
[5,1,3]
```

---

# 7. Real World Use Case

Sliding window is used in many real systems.

### Network Traffic Monitoring

Find requests within a **10-second window**.

```
[left timestamp ...... right timestamp]
```

As new requests arrive

```
move right pointer
remove old timestamps
```

Used in

- rate limiting
    
- fraud detection
    
- streaming analytics
    
- Kafka window processing
    

---

# 8. Two Types of Sliding Window

### Fixed Window

Window size is constant.

Example

```
subarray size k
```

Window

```
[1,2,3]
```

always size = 3

---

### Dynamic Window

Window grows and shrinks.

Example

```
longest substring without repeating characters
```

Window changes size.

---

# 9. Dynamic Sliding Window Visualization

Example

```
abcabcbb
```

```mermaid
graph LR
A[a] --- B[b] --- C[c] --- D[a] --- E[b] --- F[c] --- G[b] --- H[b]

L((left))
R((right))

L --> A
R --> C
```

Window

```
abc
```

When duplicate appears

```
move left
```

---

# 10. Interview Ready Answer

If interviewer asks:

**What is Sliding Window?**

Answer:

> Sliding Window is an algorithmic technique used to process contiguous subarrays or substrings efficiently. It maintains a dynamic window defined by two pointers. Instead of recomputing values for every window, we expand and shrink the window to reuse previous computations, reducing time complexity from O(n²) to O(n).

---

# 11. Common Sliding Window Problems

|Problem|Idea|
|---|---|
|Maximum sum subarray|fixed window|
|Longest substring without repeating|dynamic window|
|Minimum window substring|dynamic window|
|Max consecutive ones|window|
|Fruit into baskets|window|

---

# 12. Key Insight

Whenever you see words like

```
subarray
substring
continuous
window
range
longest
shortest
```

Think

```
SLIDING WINDOW
```

---

If you want, I can show you something **very interesting next**:

### The **Three Sliding Window Templates**

These **3 templates solve almost every sliding window problem** and make solving them almost mechanical.