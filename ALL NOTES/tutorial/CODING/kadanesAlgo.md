---
notion_page_id: 3f5db6aa-17a8-812c-82ba-dbddb5e4addd
---
This problem is **not Sliding Window** because the window size is **not fixed**.  
It is solved using **Kadane’s Algorithm**.

---

# Problem

Given an integer array `nums`, find the **subarray with the largest sum** and return its sum.

Example

```
nums = [-2,1,-3,4,-1,2,1,-5,4]
```

Output

```
6
```

Subarray

```
[4,-1,2,1]
```

---

# Why Sliding Window Does NOT Work

Sliding window works when **window size is fixed (`k`)**.

Example

```
subarray size = k
substring length = k
every k elements
```

But here:

```
subarray size is variable
```

So we use **Dynamic Programming (Kadane's Algorithm)**.

---

# Core Idea

At each index we decide:

```
Should we continue the previous subarray
OR
start a new subarray
```

---

# Kadane’s Formula

currentSum = \max(nums[i],\ currentSum + nums[i])

This means:

- either **start new subarray**
    
- or **extend existing subarray**
    

---

# Java Implementation

```java
public class MaximumSubarray {

    public static void main(String[] args) {

        int nums[] = {-2,1,-3,4,-1,2,1,-5,4};

        int currentSum = nums[0];
        int maxSum = nums[0];

        for(int i = 1; i < nums.length; i++){

            currentSum = Math.max(nums[i], currentSum + nums[i]);

            maxSum = Math.max(maxSum, currentSum);
        }

        System.out.println(maxSum);
    }
}
```

Output

```
6
```

---

# Step-by-Step Dry Run

```
nums = [-2,1,-3,4,-1,2,1,-5,4]
```

|i|nums[i]|currentSum|maxSum|
|---|---|---|---|
|0|-2|-2|-2|
|1|1|max(1,-1)=1|1|
|2|-3|max(-3,-2)=-2|1|
|3|4|max(4,2)=4|4|
|4|-1|max(-1,3)=3|4|
|5|2|max(2,5)=5|5|
|6|1|max(1,6)=6|6|
|7|-5|max(-5,1)=1|6|
|8|4|max(4,5)=5|6|

Final

```
maxSum = 6
```

Subarray

```
[4,-1,2,1]
```

---

# Visualization

```
-2  1  -3   4  -1   2   1  -5   4
            |-----------|
               MAX SUM
```

---

# Time & Space Complexity

|Metric|Value|
|---|---|
|Time Complexity|O(n)|
|Space Complexity|O(1)|

---

# Real-World Example

Imagine:

```
daily profit/loss
```

```
[-2, +1, -3, +4, -1, +2, +1, -5, +4]
```

Kadane’s finds the **best continuous profit period**.

---

# Interview Ready Answer

> This problem is solved using **Kadane’s Algorithm**.  
> At each index we decide whether to **start a new subarray** or **extend the previous one**.  
> We track the current subarray sum and update the global maximum.  
> This gives an **O(n)** time solution with **O(1)** space.

---

# Common & Tricky Interview Questions

### 1️⃣ What if all numbers are negative?

Kadane still works if initialized with `nums[0]`.

---

### 2️⃣ Can we return the subarray also?

Yes, by tracking **start and end indices**.

---

### 3️⃣ What if we want **minimum subarray sum**?

Change

```
max → min
```

---

If you want, I can also show the **4 variations of Kadane’s Algorithm** that appear in interviews (very important).