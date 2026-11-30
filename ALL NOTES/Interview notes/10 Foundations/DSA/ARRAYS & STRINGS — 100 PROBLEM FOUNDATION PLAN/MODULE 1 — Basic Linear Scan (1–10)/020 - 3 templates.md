---
notion_page_id: 3f5db6aa-17a8-81b0-8c19-c9108ce7fd25
---
Excellent 👍  
Most **sliding window problems** can be solved using **only 3 templates**.  
Once you memorize these patterns, solving problems becomes almost **mechanical**.

---

# The 3 Sliding Window Templates

|Template|Used For|Window Type|
|---|---|---|
|Fixed Window|window size fixed|constant|
|Expand-Shrink Window|condition based|dynamic|
|Longest Window|maximize window|dynamic|

---

# 1️⃣ Fixed Size Sliding Window

## Idea

The window size **never changes**.

```
window size = k
```

We move the window forward by:

```
add new element
remove old element
```

---

## Visualization

Example

```
arr = [2,1,5,1,3,2]
k = 3
```

First window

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

```mermaid
graph LR
A2[2] --- A1[1] --- A5[5] --- A1b[1] --- A3[3] --- A2b[2]

L((L))
R((R))

L --> A1
R --> A1b
```

Window

```
[1,5,1]
```

---

## Template Code

```java
int windowSum = 0;

for(int i=0;i<k;i++){
    windowSum += arr[i];
}

for(int right=k; right<arr.length; right++){

    windowSum += arr[right];
    windowSum -= arr[right-k];

}
```

---
## Version 2 (single loop with left/right pointers)
```java
int left = 0;
int windowSum = 0;

for (int right = 0; right < arr.length; right++) {
    windowSum += arr[right];

    if (right - left + 1 == k) {
        System.out.println(windowSum); // process window
        windowSum -= arr[left];        // remove leftmost
        left++;                        // slide window
    }
}

```

## Dry Run

### Step 1: First loop (initialize)

- `i=0` → windowSum = 2
    
- `i=1` → windowSum = 2+1 = 3
    
- `i=2` → windowSum = 3+5 = 8
    

👉 First window `[2,1,5]` → sum = **8**

### Step 2: Second loop (slide)

- `right=3` → add `arr[3]=1` → sum = 9 subtract `arr[0]=2` → sum = 7 👉 window `[1,5,1]` → sum = **7**
    
- `right=4` → add `arr[4]=3` → sum = 10 subtract `arr[1]=1` → sum = 9 👉 window `[5,1,3]` → sum = **9**
    
- `right=5` → add `arr[5]=2` → sum = 11 subtract `arr[2]=5` → sum = 6 👉 window `[1,3,2]` → sum = **6**

## Problems

- Maximum sum subarray of size K
    
- Average of subarray size K
    

---

# 2️⃣ Expand–Shrink Sliding Window

## Idea

The window expands until a **condition breaks**, then shrinks.

```
expand → until invalid
shrink → until valid
```

---

## Visualization

Example

```
longest substring without repeating characters
```

String

```
abcabcbb
```

Window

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

When duplicate appears

```
move left pointer
```

---

## Template Code

```java
int left = 0;

for(int right = 0; right < arr.length; right++){

    add arr[right] to window

    while(window invalid){
        remove arr[left]
        left++
    }

}
```



## General Sliding Window Template

```java
int left = 0;
int windowSum = 0;

for (int right = 0; right < arr.length; right++) {
    // 1. Expand window by including arr[right]
    windowSum += arr[right];

    // 2. Shrink window while it's invalid
    while (/* condition: window invalid */) {
        windowSum -= arr[left]; // remove arr[left] from window
        left++;                 // move left boundary forward
    }

    // 3. At this point, window [left..right] is valid
    //    You can process it (e.g., record max length, sum, etc.)
}

```


## Examples of "window invalid" Conditions

- **Longest substring without repeating characters**

    ``` java
    while (freqMap.get(arr[right]) > 1) {
        freqMap.put(arr[left], freqMap.get(arr[left]) - 1);
        left++;
    }
    ```
    
- **Subarray sum ≤ K**
    ```java
    while (windowSum > K) {
        windowSum -= arr[left];
        left++;
    }
    ```
    
- **Max consecutive ones with at most K zero flips**
    ```java
    while (zeroCount > K) {
        if (arr[left] == 0) zeroCount--;
        left++;
    }
    ```

## Problems

- Longest substring without repeating characters
    
- Minimum window substring
    
- Fruit into baskets
    

---

# 3️⃣ Longest Window Template

## Idea

We try to **expand window as much as possible**.

Shrink only when **constraint violated**.

Goal

```
maximize window size
```

---

## Visualization

Example

```
max consecutive ones with k flips
```

Array

```
1 1 0 0 1 1 1
```

Window

```mermaid
graph LR
A1[1] --- B1[1] --- C0[0] --- D0[0] --- E1[1] --- F1[1] --- G1[1]

L((L))
R((R))

L --> A1
R --> E1
```

If zeros exceed allowed flips

```
move left pointer
```

---

## Template Code

```java
int left = 0;

for(int right=0; right<arr.length; right++){

    if(condition violated){

        while(condition violated){
            left++;
        }

    }

    maxLength = Math.max(maxLength, right-left+1);
}
```

---

# Master Sliding Window Decision Flow

```mermaid
flowchart TD

A[Sliding Window Problem] --> B{Window size fixed?}

B -->|Yes| C[Fixed Window]

B -->|No| D{Need longest window?}

D -->|Yes| E[Longest Window Template]

D -->|No| F[Expand Shrink Template]
```

---

# Interview Trick

When reading the problem statement look for keywords.

|Keyword|Pattern|
|---|---|
|subarray size k|fixed window|
|substring / unique|expand shrink|
|longest / maximum|longest window|

---

# Example Pattern Recognition

Problem

```
Longest substring without repeating characters
```

Signals

```
substring
longest
```

Pattern

```
Expand Shrink Sliding Window
```

---

# Real Engineering Use Case

Sliding windows are used heavily in **distributed systems**.

Example

### Rate Limiting

Allow

```
100 requests per minute
```

System stores timestamps in a window

```
[left time ........ right time]
```

Old timestamps removed continuously.

Used in

- API gateways
    
- Cloudflare
    
- Kafka Streams
    
- Fraud detection
    

---

# The Big Insight

Most **medium / hard LeetCode problems** use combinations of:

```
Sliding Window
Two Pointer
HashMap
Binary Search
```

Master these and **80% of problems become manageable**.

---

If you'd like, I can also show you something extremely valuable for interviews:

### **The 7 Most Important Sliding Window Problems**

These problems teach **almost every variation** of the technique.