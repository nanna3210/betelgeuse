---
notion_page_id: 3f5db6aa-17a8-8199-9f5a-d1863f31a6f5
---
Below are **7 Sliding Window problems** that together teach almost every variation of the technique.  
For each one you'll see:

- **Idea**
    
- **Why sliding window works**
    
- **Diagram**
    
- **Java template**
    
- **Interview insight**
    

---

# 1️⃣ Maximum Sum Subarray of Size K

_(Fixed Window)_

## Problem

Find the **maximum sum of a subarray of size k**.

Example

```
arr = [2,1,5,1,3,2]
k = 3
```

Answer

```
[5,1,3] → sum = 9
```

---

## Idea

Window size **always stays k**.

```
add new element
remove old element
```

---

## Visualization

```mermaid
graph LR
A2[2] --- A1[1] --- A5[5] --- A1b[1] --- A3[3] --- A2b[2]

L((L))
R((R))

L --> A2
R --> A5
```

Window

```
[2,1,5]
```

Next window

```
[1,5,1]
```

---

## Java

```java
int windowSum = 0;
int maxSum = 0;

for(int i=0;i<k;i++){
    windowSum += arr[i];
}

maxSum = windowSum;

for(int right=k; right<arr.length; right++){

    windowSum += arr[right];
    windowSum -= arr[right-k];

    maxSum = Math.max(maxSum, windowSum);
}
```

---

# 2️⃣ Longest Substring Without Repeating Characters

_(Dynamic Window)_

Example

```
abcabcbb
```

Answer

```
abc
length = 3
```

---

## Idea

If duplicate appears:

```
shrink window from left
```

---

## Visualization

```mermaid
graph LR
A[a] --- B[b] --- C[c] --- D[a] --- E[b] --- F[c]

L((L))
R((R))

L --> A
R --> C
```

Window

```
abc
```

Duplicate appears → move **left pointer**.

---

## Java

```java
Set<Character> set = new HashSet<>();

int left = 0;
int maxLen = 0;

for(int right=0; right<s.length(); right++){

    while(set.contains(s.charAt(right))){
        set.remove(s.charAt(left));
        left++;
    }

    set.add(s.charAt(right));

    maxLen = Math.max(maxLen, right-left+1);
}
```

| Step | left | right | Current char | Action                                                         | Window (set) | maxLen |
| ---- | ---- | ----- | ------------ | -------------------------------------------------------------- | ------------ | ------ |
| 1    | 0    | 0     | 'a'          | add 'a'                                                        | {a}          | 1      |
| 2    | 0    | 1     | 'b'          | add 'b'                                                        | {a,b}        | 2      |
| 3    | 0    | 2     | 'c'          | add 'c'                                                        | {a,b,c}      | 3      |
| 4    | 0    | 3     | 'a'          | duplicate → remove left='a' → left=1, then add 'a'             | {b,c,a}      | 3      |
| 5    | 1    | 4     | 'b'          | duplicate → remove left='b' → left=2, then add 'b'             | {c,a,b}      | 3      |
| 6    | 2    | 5     | 'c'          | duplicate → remove left='c' → left=3, then add 'c'             | {a,b,c}      | 3      |
| 7    | 3    | 6     | 'b'          | duplicate → remove left='a','b' until unique → left=5, add 'b' | {c,b}        | 2      |
| 8    | 5    | 7     | 'b'          | duplicate → remove left='c','b' → left=7, add 'b'              | {b}          | 2      |

- `right` **pointer** expands the window by adding new characters.
    
- `set` keeps track of characters currently in the window.
    
- If a duplicate is found (`set.contains(s.charAt(right))`), shrink the window from the left until the duplicate is removed.
    
- After ensuring the window has unique characters, update `maxLen` with the current window size (`right - left + 1`).
    

👉 This is the **sliding window template** applied to uniqueness.
# 3️⃣ Minimum Size Subarray Sum

Problem

``` java
find smallest subarray with sum ≥ target
```

Example

```java 
target = 7
arr = [2,3,1,2,4,3]
```

Answer

```java
[4,3]
length = 2
```

```java
public class MinSubArraySum {
    public static void main(String[] args) {
        int target = 7;
        int[] arr = {2, 3, 1, 2, 4, 3};

        int len = minimumSizeSubArraySum(arr, target);
        System.out.println("Minimum length = " + len);
    }

    private static int minimumSizeSubArraySum(int[] arr, int target) {
        int left = 0;
        int sum = 0;
        int minLen = Integer.MAX_VALUE;

        for (int right = 0; right < arr.length; right++) {
            // expand window
            sum += arr[right];

            // shrink window while valid
            while (sum >= target) {
                minLen = Math.min(minLen, right - left + 1);
                sum -= arr[left];
                left++;
            }
        }

        return minLen == Integer.MAX_VALUE ? 0 : minLen;
    }
}

```

## Idea

Expand window until

```java
sum >= target
```

## 📖 Correct Dry Run (target = 7, arr = [2,3,1,2,4,3])

**Initial state:** `left=0, sum=0, minLen=∞`

### Step by step:

- **right=0** → add `2` → sum=2 (<7) → no shrink Window = `[2]`
    
- **right=1** → add `3` → sum=5 (<7) → no shrink Window = `[2,3]`
    
- **right=2** → add `1` → sum=6 (<7) → no shrink Window = `[2,3,1]`
    
- **right=3** → add `2` → sum=8 (≥7) → **enter while loop**
    
    - minLen = min(∞, 4) = 4
        
    - remove arr[0]=2 → sum=6 → left=1 → exit while (sum < 7) Window after shrink = `[3,1,2]`
        
- **right=4** → add `4` → sum=10 (≥7) → **enter while loop**
    
    - minLen = min(4, 4) = 4
        
    - remove arr[1]=3 → sum=7 → minLen = min(4, 3) = 3
        
    - remove arr[2]=1 → sum=6 → left=3 → exit while (sum < 7) Window after shrink = `[2,4]`
        
- **right=5** → add `3` → sum=9 (≥7) → **enter while loop**
    
    - minLen = min(3, 3) = 3
        
    - remove arr[3]=2 → sum=7 → minLen = min(3, 2) = 2
        
    - remove arr[4]=4 → sum=3 → left=5 → exit while (sum < 7) Window after shrink = `[3]`
        

## ✅ Final Answer

`minLen = 2`, corresponding to subarray `[4,3]`.

## 📌 Key Insight

- **Expand with** `right` → add new element.
    
- **Enter while loop when sum ≥ target** → shrink from `left`.
    
- **Update minLen inside while loop** → only valid windows are considered.
    
- Each shrink step immediately recalculates `sum` and updates the window contents.
    

---

## Visualization

```mermaid
graph LR
A2[2] --- B3[3] --- C1[1] --- D2[2] --- E4[4] --- F3[3]

L((L))
R((R))

L --> B3
R --> E4
```

---

# 4️⃣ Longest Repeating Character Replacement

Problem

```java 
String s = "AABABBA"
k = 1
```

Replace at most **k characters**.

Longest substring becomes

```java 
AABA
length = 4
```



## Idea

Allow at most **k mismatches**.

If exceeded

```java 
shrink window
```

---

# 5️⃣ Maximum Consecutive Ones III

Example

```java
[1,1,1,0,0,0,1,1]
k = 2
```

You can flip **2 zeros**.

Goal

```java
longest 1s sequence
```

---

## Visualization

```mermaid
graph LR
A1[1] --- B1[1] --- C1[1] --- D0[0] --- E0[0] --- F0[0] --- G1[1] --- H1[1]

L((L))
R((R))
```

---

# 6️⃣ Fruit Into Baskets

Problem

```java
[1,2,1,2,3]
```

Two baskets.

Each basket holds **one fruit type**.

Find longest subarray containing **only two types**.

Answer

```java
[1,2,1,2]
```

---

## Idea

Window may contain **only 2 distinct numbers**.

Use

```java 
HashMap
+ sliding window
```

---

# 7️⃣ Minimum Window Substring

_(Hard but very famous)_

Problem

```java
s = "ADOBECODEBANC"
t = "ABC"
```

Answer

```java 
BANC
```

---

## Visualization

```mermaid
graph LR
A[A] --- B[D] --- C[O] --- D[B] --- E[E] --- F[C] --- G[O] --- H[D] --- I[E] --- J[B] --- K[A] --- L[N] --- M[C]

L1((L))
R1((R))
```

Window expands until it contains

```java 
A B C
```

Then shrinks.

---

# Master Sliding Window Pattern

Most problems follow this **core structure**.

```mermaid
flowchart TD

A[Start] --> B[Expand Right Pointer]

B --> C{Window Valid?}

C -->|Yes| D[Update Result]

C -->|No| E[Shrink Left Pointer]

D --> B
E --> B
```

---

# Interview Recognition Trick

Look for keywords.

| Keyword         | Pattern        |
| --------------- | -------------- |
| subarray size k | fixed window   |
| substring       | sliding window |
| longest         | expand window  |
| minimum         | shrink window  |

---

# Real Systems Use Sliding Window

Sliding windows power many **real systems**:

| System             | Example                     |
| ------------------ | --------------------------- |
| API Rate Limiting  | 100 requests/min            |
| Fraud Detection    | transactions in last 10 sec |
| Network Monitoring | packets in time window      |
| Kafka Streams      | windowed aggregations       |

---

# The Big Insight

Most **array/string interview problems** fall into:

```java 
Sliding Window
Two Pointer
HashMap
Binary Search
```

These **four patterns dominate algorithm interviews**.

---

✅ If you want, next I can show you something extremely useful:

**The “Ultimate Two Pointer + Sliding Window Cheat Sheet”**  
(a single diagram that helps you instantly decide which algorithm to use in interviews).