---
notion_page_id: 3f5db6aa-17a8-814b-8c6a-dd4c4d5612d7
---
# Maximum Subarray Problem (Sliding Window / Kadane’s Algorithm)

This is a **very famous interview problem**.

Problem from **Maximum Subarray Problem**

---

# 1. Problem

Given an integer array `nums`, find the **contiguous subarray with the largest sum** and return that sum.

### Example

```text
Input  : [-2,1,-3,4,-1,2,1,-5,4]
Output : 6
```

Explanation

```text
[4,-1,2,1] = 6
```

---

# 2. Brute Force Idea

Check **every possible subarray**.

Example

```
[-2]
[-2,1]
[-2,1,-3]
...

[4]
[4,-1]
[4,-1,2]
[4,-1,2,1]
```

Find maximum sum.

### Complexity

```
Time = O(n²)
```

Too slow.

---

# 3. Optimization Idea

Key observation:

If the **current sum becomes negative**, keeping it will **reduce future sums**.

Example

```
-5 + 4 = -1
```

Better to **start fresh from 4**.

So whenever sum becomes negative:

```
reset sum
```

This is the idea behind **Kadane's Algorithm**.

---

# 4. Sliding Window Intuition

Think of a **window expanding from left to right**.

Two variables:

```
currentSum → sum of current window
maxSum     → best answer so far
```

Rules:

```
1. Add element to window
2. Update maxSum
3. If currentSum < 0 → reset window
```

---

# 5. Step-by-Step Dry Run

Array

```
[-2,1,-3,4,-1,2,1,-5,4]
```

|i|num|currentSum|maxSum|
|---|---|---|---|
|0|-2|-2|-2|
|1|1|1|1|
|2|-3|-2|1|
|3|4|4|4|
|4|-1|3|4|
|5|2|5|5|
|6|1|6|6|
|7|-5|1|6|
|8|4|5|6|

Final Answer

```
6
```

Subarray

```
[4,-1,2,1]
```

---

# 6. Visualization

```
Array

-2  1  -3  4  -1  2  1  -5  4
            └────Best Window────┘
```

Best window grows like this:

```
4
4 -1
4 -1 2
4 -1 2 1
```

---

# 7. Algorithm

```
currentSum = 0
maxSum = smallest number

for each number
    currentSum += number
    maxSum = max(maxSum , currentSum)

    if currentSum < 0
        currentSum = 0
```

---

# 8. Java Implementation

```java
public class MaximumSubarray {

    public static int maxSubArray(int[] nums) {

        int currentSum = 0;
        int maxSum = Integer.MIN_VALUE;

        for(int num : nums){

            currentSum += num;

            maxSum = Math.max(maxSum, currentSum);

            if(currentSum < 0){
                currentSum = 0;
            }
        }

        return maxSum;
    }

    public static void main(String[] args) {

        int[] nums = {-2,1,-3,4,-1,2,1,-5,4};

        System.out.println(maxSubArray(nums));
    }
}
```

Output

```
6
```

---

# 9. Flow Diagram

```mermaid
flowchart TD
A(Start) --> B[currentSum = 0]
B --> C[Add element to currentSum]
C --> D[Update maxSum]
D --> E{currentSum < 0?}
E -- Yes --> F[Reset currentSum = 0]
E -- No --> G[Continue]
F --> G
G --> C
```

---

# 10. Time Complexity

|Type|Complexity|
|---|---|
|Time|O(n)|
|Space|O(1)|

Only **one pass through array**.

---

# 11. Real-World Analogy

Imagine **daily profit/loss**.

```
-2  +1  -3  +4  -1  +2  +1  -5  +4
```

You want the **best period to invest** where profit is maximum.

The best period is

```
4 -1 2 1
```

Profit = **6**

---

# 12. Interview-Ready Answer

> The Maximum Subarray problem is solved using Kadane's Algorithm.  
> We maintain a running sum (`currentSum`). If it becomes negative, we reset it because a negative prefix would decrease future sums.  
> We track the maximum sum seen so far (`maxSum`).  
> This gives an optimal **O(n)** solution.

---

✅ If you want, I can also show you:

- **How to return the actual subarray (not just sum)**
    
- **Why Kadane’s algorithm works mathematically**
    
- **The sliding-window vs Kadane difference (many people confuse this)**
    
- **5 variations asked in interviews**.
No problem Nanna 👍 — this problem becomes clear when you **see the thinking process**. Let’s slow down and build the intuition step-by-step.

---

# 1️⃣ Problem

Find the **contiguous subarray** with the **maximum sum**.

Example:

```text
[-2, 1, -3, 4, -1, 2, 1, -5, 4]
```

Goal → find the **best continuous segment**.

Correct answer:

```text
[4, -1, 2, 1] = 6
```

---

# 2️⃣ Core Idea (Very Important)

At every element we ask:

> **Should I continue the current subarray or start a new one?**

Rule:

```text
If currentSum becomes negative → drop it and start fresh
```

Because a negative prefix will **reduce future sums**.

Example:

```text
-2 + 4 = 2
```

But starting fresh:

```text
4
```

So keeping `-2` is bad.

---

# 3️⃣ Visual Walkthrough

Array

```text
-2   1   -3   4   -1   2   1   -5   4
```

We maintain:

```
currentSum → sum of current subarray
maxSum → best sum found so far
```

Initial:

```
currentSum = 0
maxSum = -∞
```

---

# 4️⃣ Step-by-Step (Simple)

### Step 1

Element:

```
-2
```

```
currentSum = 0 + (-2) = -2
maxSum = -2
```

Diagram

```
[-2]
```

Since negative → **reset next step**

---

### Step 2

Element:

```
1
```

Start new subarray

```
[1]
```

```
currentSum = 1
maxSum = 1
```

---

### Step 3

Add next number

```
1 + (-3)
```

```
currentSum = -2
maxSum = 1
```

Diagram

```
[1, -3]
```

Negative again → reset.

---

### Step 4

Element:

```
4
```

Start fresh

```
[4]
```

```
currentSum = 4
maxSum = 4
```

---

### Step 5

Add next number

```
4 + (-1)
```

```
currentSum = 3
maxSum = 4
```

Window

```
[4, -1]
```

---

### Step 6

Add next number

```
3 + 2 = 5
```

Window

```
[4, -1, 2]
```

```
maxSum = 5
```

---

### Step 7

Add next number

```
5 + 1 = 6
```

Window

```
[4, -1, 2, 1]
```

```
maxSum = 6
```

This is **the best subarray**.

---

### Step 8

Add next number

```
6 + (-5) = 1
```

Window

```
[4, -1, 2, 1, -5]
```

Still positive → continue.

---

### Step 9

Add next number

```
1 + 4 = 5
```

Window

```
[4]
```

But best sum is still **6**.

---

# 5️⃣ Final Diagram

```
-2   1   -3   4   -1   2   1   -5   4
           └───────────────┘
            best subarray
```

Sum

```
4 + (-1) + 2 + 1 = 6
```

---

# 6️⃣ Code

```java
int currentSum = 0;
int maxSum = Integer.MIN_VALUE;

for(int num : nums){

    currentSum += num;

    maxSum = Math.max(maxSum, currentSum);

    if(currentSum < 0){
        currentSum = 0;
    }
}
```

---

# 7️⃣ One-Line Intuition (Remember This)

> If the running sum becomes **negative**, discard it and start a **new subarray**.

---

✅ If you want, I can also show you **the simplest possible visualization of Kadane’s Algorithm** (a 3-line mental trick interviewers expect).  
Most people understand it instantly after seeing that.
Great 👍 Nanna — this **3-line mental trick** is the easiest way to understand **Kadane’s Algorithm (Maximum Subarray)**.

Once you see this, the problem becomes **very intuitive**.

---

# 1️⃣ The Golden Formula

At every element we decide:

```
currentSum = max(num, currentSum + num)
maxSum     = max(maxSum, currentSum)
```

Meaning:

> Either **start a new subarray from this element**  
> OR **extend the previous subarray**

Choose whichever gives **larger sum**.

---

# 2️⃣ Visual Intuition

Array

```
-2   1   -3   4   -1   2   1   -5   4
```

At each step we ask:

```
Should I start fresh here?
OR
Add this number to my previous subarray?
```

---

# 3️⃣ Step-by-Step With Decision

### Element = -2

```
currentSum = max(-2 , 0 + -2)
           = -2
```

```
maxSum = -2
```

Diagram

```
[-2]
```

---

### Element = 1

Two choices:

```
start new → 1
extend    → -2 + 1 = -1
```

Choose bigger:

```
currentSum = 1
```

Diagram

```
[1]
```

```
maxSum = 1
```

---

### Element = -3

Two choices:

```
start new → -3
extend    → 1 + (-3) = -2
```

Choose bigger:

```
currentSum = -2
```

Diagram

```
[1,-3]
```

```
maxSum = 1
```

---

### Element = 4

Two choices:

```
start new → 4
extend    → -2 + 4 = 2
```

Choose bigger:

```
currentSum = 4
```

Diagram

```
[4]
```

```
maxSum = 4
```

---

### Element = -1

```
start new → -1
extend    → 4 + (-1) = 3
```

Choose

```
currentSum = 3
```

Window grows

```
[4,-1]
```

---

### Element = 2

```
start new → 2
extend    → 3 + 2 = 5
```

Choose

```
currentSum = 5
```

```
[4,-1,2]
```

```
maxSum = 5
```

---

### Element = 1

```
start new → 1
extend    → 5 + 1 = 6
```

Choose

```
currentSum = 6
```

Window

```
[4,-1,2,1]
```

```
maxSum = 6
```

BEST WINDOW FOUND.

---

### Element = -5

```
start new → -5
extend    → 6 + (-5) = 1
```

Choose

```
currentSum = 1
```

Window

```
[4,-1,2,1,-5]
```

---

### Element = 4

```
start new → 4
extend    → 1 + 4 = 5
```

Choose

```
currentSum = 5
```

---

# 4️⃣ Final Result

Best subarray

```
[4,-1,2,1]
```

Sum

```
6
```

Diagram

```
-2  1  -3   4  -1  2  1  -5  4
          └──────────────┘
             max subarray
```

---

# 5️⃣ Java Code (Kadane)

```java
public int maxSubArray(int[] nums) {

    int currentSum = nums[0];
    int maxSum = nums[0];

    for(int i = 1; i < nums.length; i++){

        currentSum = Math.max(nums[i], currentSum + nums[i]);

        maxSum = Math.max(maxSum, currentSum);
    }

    return maxSum;
}
```

---

# 6️⃣ The Interview One-Sentence Explanation

> At each element we decide whether to **start a new subarray** or **extend the previous one**.  
> We choose whichever gives the larger sum and track the maximum seen so far.

Time Complexity

```
O(n)
```

---

✅ If you want, I can also show you **a beautiful geometric intuition of Kadane’s algorithm** (why it works mathematically).  
Many senior engineers use that explanation in interviews.