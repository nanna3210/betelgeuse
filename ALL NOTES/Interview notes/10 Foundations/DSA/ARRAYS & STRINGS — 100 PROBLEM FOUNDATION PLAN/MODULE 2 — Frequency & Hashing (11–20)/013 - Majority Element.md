---
notion_page_id: 3f5db6aa-17a8-813c-9958-c6e6cea0da64
---
# 013. Majority Element

## Summary
Find the element that appears more than n/2 times.

## Pattern
Boyer-Moore voting.

## Approach
Keep a candidate and a counter; cancel out different values.

## Step-by-Step
1. Set candidate = null, count = 0.
2. For each number: if count == 0, set candidate = number.
3. If number == candidate, increment count else decrement.
4. At the end, candidate is the majority element.

## Example
Input: [2, 2, 1, 1, 1, 2, 2]
Output: 2

## Code Skeleton (Java)
```java
int majorityElement(int[] nums) {
    int candidate = 0;
    int count = 0;
    for (int x : nums) {
        if (count == 0) candidate = x;
        if (x == candidate) count++;
        else count--;
    }
    return candidate;
}
```

## Complexity
- Time: O(n)
- Space: O(1)

## Diagram
```mermaid
flowchart LR
  A[Start] --> B[Scan array]
  B --> C{count == 0?}
  C -->|Yes| D[Set candidate = x]
  C -->|No| E[Use current candidate]
  D --> F{x == candidate?}
  E --> F
  F -->|Yes| G[count++]
  F -->|No| H[count--]
  G --> B
  H --> B
  B --> I[Return candidate]
```

This problem is solved using the **Boyer–Moore Voting Algorithm**, which is optimal for finding the **majority element (> n/2 occurrences)**.

---

# Problem

Given an integer array `nums`, find the element that appears **more than n/2 times**.

Example

```text
nums = [2,2,1,1,1,2,2]
```

Output

```text
2
```

Because

```text
2 appears 4 times
n = 7
n/2 = 3.5
```

So **4 > 3.5**.

---

# Key Idea

If an element appears **more than half of the array**, it **cannot be completely cancelled by other elements**.

The algorithm works like **voting**:

- Same element → **increase vote**
    
- Different element → **decrease vote**
    

When vote becomes **0**, choose a **new candidate**.

---

# Algorithm Formula

Maintain two variables:

```text
candidate
count
```

Rules:

```text
if count == 0 → candidate = current element
if element == candidate → count++
else → count--
```

---

# Java Implementation

```java
public class MajorityElement {

    public static void main(String[] args) {

        int nums[] = {2,2,1,1,1,2,2};

        int candidate = 0;
        int count = 0;

        for(int num : nums){

            if(count == 0)
                candidate = num;

            if(num == candidate)
                count++;
            else
                count--;
        }

        System.out.println(candidate);
    }
}
```

Output

```text
2
```

---

# Dry Run

```text
nums = [2,2,1,1,1,2,2]
```

|num|candidate|count|
|---|---|---|
|2|2|1|
|2|2|2|
|1|2|1|
|1|2|0|
|1|1|1|
|2|1|0|
|2|2|1|

Final

```text
candidate = 2
```

---

# Visualization

```text
Array
2 2 1 1 1 2 2

Vote process
2 +1
2 +1
1 -1
1 -1
1 +1
2 -1
2 +1
```

Remaining candidate → **2**

---

# Time & Space Complexity

|Metric|Value|
|---|---|
|Time Complexity|**O(n)**|
|Space Complexity|**O(1)**|

---

# Why This Works

Because the majority element appears **more than half**, all other elements combined **cannot cancel it out completely**.

---

# Interview Ready Answer

> The problem can be solved using the **Boyer–Moore Voting Algorithm**.  
> We maintain a candidate and a count. If the count becomes zero, we select a new candidate.  
> Matching elements increase the count and different elements decrease it.  
> Since the majority element appears more than n/2 times, it will remain as the final candidate.  
> The solution runs in **O(n) time and O(1) space**.

---

# Common Interview Follow-up

### 1️⃣ What if majority element is **not guaranteed**?

Run a **second pass to verify**.

```java
int freq = 0;
for(int num : nums)
    if(num == candidate)
        freq++;
```

Check

```text
freq > n/2
```

---

### 2️⃣ What if element appears **more than n/3 times**?

Use **extended Boyer–Moore** with **two candidates**.

---

### 3️⃣ Alternative Solution

Using HashMap:

```java
Map<Integer,Integer> map = new HashMap<>();
```

But space complexity becomes

```text
O(n)
```

---

If you'd like, I can also show **the 5 classic problems related to Boyer–Moore voting that appear in interviews**.