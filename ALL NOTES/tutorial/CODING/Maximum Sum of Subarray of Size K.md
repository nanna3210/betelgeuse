---
notion_page_id: 3f5db6aa-17a8-811f-bc09-cb96e2f2ef0e
---
The problem **Maximum Sum of Subarray of Size K** is a **classic Sliding Window problem**. Since the window size is fixed (`k`), we don't need nested loops.

---

# 1. Problem

Given an array and an integer `k`, find:

- The **maximum sum of any subarray of size k**
    
- **Return the subarray itself**
    

Example:

```
Input:
arr = [2, 1, 5, 1, 3, 2]
k = 3

Output:
Max Sum = 9
Subarray = [5,1,3]
```

Because:

```
[2,1,5] = 8
[1,5,1] = 7
[5,1,3] = 9   ← MAX
[1,3,2] = 6
```

---

# 2. Idea (Sliding Window)

Instead of recalculating every subarray sum:

1. Compute sum of **first k elements**
    
2. Slide the window
    
3. Remove left element
    
4. Add next element
    

```
windowSum = windowSum - arr[i-k] + arr[i]
```

This reduces complexity from **O(n*k) → O(n)**.

---

# 3. Sliding Window Visualization

```
Array
2   1   5   1   3   2
|---window---|

Step1
[2,1,5] sum = 8

Slide →

    [1,5,1] sum = 7

Slide →

        [5,1,3] sum = 9  ← max

Slide →

            [1,3,2] sum = 6
```

---

# 4. Java Implementation (Return Subarray)

```java
import java.util.Arrays;

public class MaxSubarraySizeK {

    public static void main(String[] args) {

        int[] arr = {2,1,5,1,3,2};
        int k = 3;

        int windowSum = 0;
        int maxSum = 0;
        int startIndex = 0;

        // first window
        for(int i=0;i<k;i++){
            windowSum += arr[i];
        }

        maxSum = windowSum;

        for(int i=k;i<arr.length;i++){

            windowSum = windowSum + arr[i] - arr[i-k];

            if(windowSum > maxSum){
                maxSum = windowSum;
                startIndex = i - k + 1;
            }
        }

        int[] result = Arrays.copyOfRange(arr, startIndex, startIndex + k);

        System.out.println("Max Sum: " + maxSum);
        System.out.println("Subarray: " + Arrays.toString(result));
    }
}
```

---

# 5. Dry Run

```
arr = [2,1,5,1,3,2]
k = 3
```

### First window

```
2+1+5 = 8
maxSum = 8
```

---

### Slide 1

Remove `2`, add `1`

```
8 - 2 + 1 = 7
```

---

### Slide 2

Remove `1`, add `3`

```
7 - 1 + 3 = 9
maxSum = 9
startIndex = 2
```

---

### Slide 3

Remove `5`, add `2`

```
9 - 5 + 2 = 6
```

---

Final result

```
Subarray = arr[2..4]

[5,1,3]
```

---

# 6. Time & Space Complexity

|Metric|Value|
|---|---|
|Time Complexity|**O(n)**|
|Space Complexity|**O(1)**|

---

# 7. Real-World Example

Imagine:

```
Daily sales = [20, 30, 50, 10, 40, 25]
```

Find **best 3-day sales window**

```
[20,30,50] = 100
[30,50,10] = 90
[50,10,40] = 100
[10,40,25] = 75
```

So the business finds **best marketing period**.

---

# 8. Interview Ready Answer

> Use **Sliding Window Technique** when the subarray size is fixed.  
> First compute the sum of the initial window of size `k`.  
> Then slide the window by subtracting the outgoing element and adding the incoming element.  
> Track the maximum sum and its start index to return the subarray.  
> This reduces time complexity from **O(n*k) to O(n)**.

---

# 9. Common & Tricky Interview Questions

### 1️⃣ What if array contains negative numbers?

Still works.

---

### 2️⃣ What if we need **minimum sum subarray of size k**?

Just change:

```
if(windowSum < minSum)
```

---

### 3️⃣ What if `k > array length`?

Return error / empty array.

---

### 4️⃣ When NOT to use sliding window?

When window size is **not fixed**.

Example:

```
Longest substring without repeating characters
```

---

If you want, I can also show you the **3 most important Sliding Window problems asked in FAANG**:

1️⃣ **Maximum Sum Subarray of Size K**  
2️⃣ **First Negative Number in Every Window of Size K**  
3️⃣ **Count Occurrences of Anagrams**

These **3 problems build 90% sliding window intuition.** 🚀

Let’s **dry run every variable** so the line

```java
startIndex = i - k + 1;
```

becomes crystal clear.

---

# Example

```text
arr = [2,1,5,1,3,2]
k = 3
```

---

# Step 1 — First Window (Before Loop)

We calculate the first window separately.

```
[2,1,5]
```

```
windowSum = 8
maxSum = 8
startIndex = 0
```

|variable|value|
|---|---|
|i|—|
|windowSum|8|
|maxSum|8|
|startIndex|0|

---

# Step 2 — Loop Starts

Loop starts from

```java
for(int i = k; i < arr.length; i++)
```

So

```
i = 3
```

---

# Iteration 1

### Window moves

```
[2,1,5]  →  [1,5,1]
```

### Calculation

```
windowSum = 8 + arr[3] - arr[0]
windowSum = 8 + 1 - 2
windowSum = 7
```

### Compare

```
7 > 8 ?  NO
```

### Variables

|variable|value|
|---|---|
|i|3|
|arr[i]|1|
|arr[i-k]|2|
|windowSum|7|
|maxSum|8|
|startIndex|0|

---

# Iteration 2

```
i = 4
```

### Window

```
[1,5,1] → [5,1,3]
```

### Calculation

```
windowSum = 7 + arr[4] - arr[1]
windowSum = 7 + 3 - 1
windowSum = 9
```

### Compare

```
9 > 8 → YES
```

### Update

```
maxSum = 9
startIndex = i - k + 1
```

Substitute values

```
startIndex = 4 - 3 + 1
startIndex = 2
```

### Variables

|variable|value|
|---|---|
|i|4|
|arr[i]|3|
|arr[i-k]|1|
|windowSum|9|
|maxSum|9|
|startIndex|2|

Window is

```
arr[2..4] = [5,1,3]
```

---

# Iteration 3

```
i = 5
```

### Window

```
[5,1,3] → [1,3,2]
```

### Calculation

```
windowSum = 9 + arr[5] - arr[2]
windowSum = 9 + 2 - 5
windowSum = 6
```

### Compare

```
6 > 9 ? NO
```

### Variables

|variable|value|
|---|---|
|i|5|
|arr[i]|2|
|arr[i-k]|5|
|windowSum|6|
|maxSum|9|
|startIndex|2|

---

# Final Result

```
startIndex = 2
k = 3
```

Subarray

```
arr[2], arr[3], arr[4]
```

```
[5,1,3]
```

```
Max Sum = 9
```

---

# Why `i - k + 1`

`i` = **right side of window**

Example when `i = 4`

```
Index
0 1 2 3 4 5
2 1 5 1 3 2
    |-----|
```

Window size = 3

Start position

```
4 - 3 + 1 = 2
```

So window is

```
arr[2..4]
```

---

# Interview One-Line Explanation

> `i` represents the **right boundary of the sliding window**, so the **start index** of a window of size `k` is `i - k + 1`.

---

If you want, I can also show you a **visual trick that makes Sliding Window + `i-k` instantly intuitive** (most people struggle with this).