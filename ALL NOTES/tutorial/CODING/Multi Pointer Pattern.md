---
notion_page_id: 3f5db6aa-17a8-81ca-8b95-df02bedd89e3
---
## Multi Pointer Pattern (3Sum Pattern)

The **multi-pointer pattern** extends the **two-pointer technique**.  
Instead of two pointers, we use **3 or more pointers** to solve problems efficiently.

A classic example is the problem:

**3Sum**

---

# 1️⃣ Problem

Given an array `nums`, find all **triplets**:

```text
a + b + c = 0
```

Example

```text
nums = [-1,0,1,2,-1,-4]
```

Output

```text
[-1,-1,2]
[-1,0,1]
```

---

# 2️⃣ Brute Force Idea

Try every triplet.

```text
for i
  for j
    for k
```

Complexity

```text
O(n³)
```

Very slow.

---

# 3️⃣ Optimization Idea

Steps:

1️⃣ **Sort the array**  
2️⃣ Fix one number  
3️⃣ Use **two pointers** to find the remaining two numbers

So we use **3 pointers**:

```text
i      → fixed element
left   → next element
right  → last element
```

---

# 4️⃣ Example

Array

```text
[-1,0,1,2,-1,-4]
```

After sorting

```text
[-4,-1,-1,0,1,2]
```

Indexes

```text
 0   1   2   3   4   5
```

---

# 5️⃣ Pointer Layout

```text
i       left         right
↓        ↓            ↓
[-4,   -1,   -1,   0,   1,   2]
```

We check

```text
sum = nums[i] + nums[left] + nums[right]
```

---

# 6️⃣ Step-by-Step Example

## Step 1

```text
i = 0 → -4
left = 1 → -1
right = 5 → 2
```

```text
sum = -4 + (-1) + 2 = -3
```

Too small → move `left`.

---

## Step 2

```text
left = 2
```

```text
sum = -4 + (-1) + 2 = -3
```

Move `left`.

---

## Step 3

```text
left = 3
```

```text
sum = -4 + 0 + 2 = -2
```

Move `left`.

---

## Step 4

```text
left = 4
```

```text
sum = -4 + 1 + 2 = -1
```

Move `left`.

Now

```text
left >= right
```

Stop.

---

## Step 5

Next `i`

```text
i = 1 → -1
left = 2
right = 5
```

```text
sum = -1 + (-1) + 2 = 0
```

Triplet found

```text
[-1,-1,2]
```

Move both pointers.

---

## Step 6

```text
left = 3
right = 4
```

```text
sum = -1 + 0 + 1 = 0
```

Triplet found

```text
[-1,0,1]
```

---

# 7️⃣ Visualization

```text
Sorted Array

[-4,-1,-1,0,1,2]
  i   L        R
```

Then

```text
[-4,-1,-1,0,1,2]
       i L    R
```

Triplets found

```text
[-1,-1,2]
[-1,0,1]
```

---

# 8️⃣ Java Implementation

```java
import java.util.*;

public class ThreeSum {

    public static List<List<Integer>> threeSum(int[] nums) {

        Arrays.sort(nums);

        List<List<Integer>> result = new ArrayList<>();

        for(int i = 0; i < nums.length - 2; i++) {

            int left = i + 1;
            int right = nums.length - 1;

            while(left < right){

                int sum = nums[i] + nums[left] + nums[right];

                if(sum == 0){

                    result.add(Arrays.asList(nums[i], nums[left], nums[right]));

                    left++;
                    right--;

                } else if(sum < 0){
                    left++;
                } else{
                    right--;
                }
            }
        }

        return result;
    }
}
```

---

# 9️⃣ Time Complexity

|Step|Complexity|
|---|---|
|Sorting|O(n log n)|
|Two pointer scan|O(n²)|

Total

```text
O(n²)
```

Much better than

```text
O(n³)
```

---

# 🔟 Why This Pattern is Important

This **multi-pointer idea** appears in many problems:

- **3Sum**
    
- **4Sum**
    
- **Closest 3Sum**
    
- **Triangle count**
    
- **Container with most water**
    

---

# Interview Explanation

> In the 3Sum problem we sort the array, fix one element, and use a two-pointer approach to find the remaining pair whose sum equals the target. This reduces the complexity from O(n³) to O(n²).

---

✅ If you want, I can also show you a **very powerful insight**:

**How the entire pointer family connects**

```
Two Pointer
Sliding Window
Partition Pointer
Fast-Slow Pointer
Multi Pointer (3Sum)
```

Once you understand that connection, **most array interview problems become predictable.**