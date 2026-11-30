---
notion_page_id: 3f5db6aa-17a8-81cd-9144-d187d4c34e7a
---
# 011. Two Sum

## Summary
Use a hash map to find a pair that sums to target in one pass.

## Pattern
Hash map (value -> index).

## Approach
While scanning, check if target - current exists, then return the pair.

## Step-by-Step
1. Initialize an empty map from value to index.
2. For each index i, compute need = target - nums[i].
3. If need is in the map, return [map[need], i].
4. Otherwise store nums[i] -> i and continue.

## Example
Input: nums = [2, 7, 11, 15], target = 9
Output: [0, 1]

## Code Skeleton (Java)
```java
int[] twoSum(int[] nums, int target) {
    Map<Integer, Integer> map = new HashMap<>();
    for (int i = 0; i < nums.length; i++) {
        int need = target - nums[i];
        if (map.containsKey(need)) {
            return new int[] { map.get(need), i };
        }
        map.put(nums[i], i);
    }
    return new int[0];
}
```

```mermaid

```




## Complexity
- Time: O(n)
- Space: O(n)

	Below is the **structured problem-solving format** using **Two Sum** as an example, following the method you asked for.

---

# 1. Problem Analysis

### Problem

Given an integer array `nums` and an integer `target`, return **indices of two numbers** such that:

```text
nums[i] + nums[j] = target
```

Constraints usually include:

- Exactly **one solution exists**
    
- Cannot use the same element twice
    

Example

```text
nums = [2,7,11,15]
target = 9
```

Output

```text
[0,1]
```

---

# 2. What is the Question Demanding?

The problem requires:

1. Find **two elements**
    
2. Their **sum equals target**
    
3. Return **indices**
    

Important observation:

```text
target = a + b
b = target - a
```

So if we know `a`, we just need to check whether `b` exists.

---

# 3. Possible Approaches

There are **3 approaches**.

|Approach|Idea|Time|Space|
|---|---|---|---|
|Brute Force|check every pair|O(n²)|O(1)|
|HashMap|store numbers seen|O(n)|O(n)|
|Two Pointer|move from ends|O(n)|O(1)|

---

# 4. When to Use Which Approach

### 1️⃣ Brute Force

Works when:

```text
no constraints
small input size
```

Array **can be sorted or unsorted**.

---

### 2️⃣ HashMap (Most common)

Works when:

```text
array is NOT sorted
need fast lookup
```

Idea:

```text
check complement = target - num
```

---

### 3️⃣ Two Pointer

Works **only if array is sorted**.

Example

```text
nums = [1,2,3,4,6]
target = 6
```

Then we can move pointers.

If array is **not sorted**, we must:

```text
sort array OR use hashmap
```

---

# 5. Approach 1 — Brute Force

### Idea

Check all pairs.

### Algorithm

```text
for each element
   check with every other element
```

### Java Code

```java
for(int i=0;i<nums.length;i++){
    for(int j=i+1;j<nums.length;j++){
        if(nums[i]+nums[j]==target)
            return new int[]{i,j};
    }
}
```

### Complexity

```
Time  O(n²)
Space O(1)
```

---

# 6. Approach 2 — Optimal (HashMap)

### Core Idea

Use **complement lookup**.

```
target = a + b
b = target - a
```

While iterating:

```
check if complement already exists
```

---

# 7. Step-by-Step Algorithm

1. Create `HashMap`
    
2. Traverse array
    
3. Compute complement
    
4. If complement exists → solution found
    
5. Otherwise store current number
    

---

# 8. Optimal Java Code

```java
import java.util.*;

class TwoSum{
    public static int[] twoSum(int[] nums,int target){

        Map<Integer,Integer> map = new HashMap<>();

        for(int i=0;i<nums.length;i++){

            int complement = target - nums[i];

            if(map.containsKey(complement))
                return new int[]{map.get(complement),i};

            map.put(nums[i],i);
        }

        return new int[]{};
    }
}
```

---

# 9. Optimal Algorithm Template

This template solves **many problems**.

```java
Map<Integer,Integer> map = new HashMap<>();

for(int i=0;i<arr.length;i++){

    int needed = target - arr[i];

    if(map.containsKey(needed)){
        // solution found
    }

    map.put(arr[i],i);
}
```

Pattern name:

```text
Complement Lookup Pattern
```

---

# 10. Top 5 Problems Using Same Template

1. **Two Sum**
    
2. **Subarray Sum Equals K**
    
3. **Contains Duplicate**
    
4. **Top K Frequent Elements**
    
5. **Longest Consecutive Sequence**
    

All rely on:

```
HashMap lookup
```

---

# 11. Step-by-Step Dry Run

Input

```
nums = [2,7,11,15]
target = 9
```

|i|nums[i]|complement|map|action|
|---|---|---|---|---|
|0|2|7|{}|store 2|
|1|7|2|{2:0}|found|

Result

```
[0,1]
```

---

# 12. Variable Tracking

|Step|i|num|complement|map|
|---|---|---|---|---|
|Start|—|—|—|{}|
|Step1|0|2|7|{2:0}|
|Step2|1|7|2|match found|

---

# 13. Visual Diagram

```
nums
[2, 7, 11, 15]
 ↑

target = 9
```

Step 1

```
2

needed = 7
map = {2:0}
```

Step 2

```
7

needed = 2
map contains 2
```

Solution

```
2 + 7 = 9
```

---

# 14. Mermaid Diagram

```mermaid
flowchart TD

A[Start Loop] --> B[Pick number nums[i]]
B --> C[Compute complement = target - nums[i]]
C --> D{Complement in map?}

D -->|Yes| E[Return indices]
D -->|No| F[Store nums[i] in map]

F --> G[Move to next element]
G --> B
```

---

# 15. Interview Ready Answer

> The brute force solution checks every pair which takes O(n²).  
> The optimal approach uses a HashMap to store numbers and their indices.  
> For each number we compute its complement `target - num`.  
> If the complement exists in the map we return the indices.  
> This reduces time complexity to **O(n)** with **O(n)** space.

---

If you'd like, I can also show the **complete interview cheat sheet for the 5 core patterns**:

1. HashMap pattern
    
2. Two Pointer pattern
    
3. Sliding Window pattern
    
4. Prefix Sum pattern
    
5. Kadane pattern
    

These **cover ~80% of coding interview problems**.