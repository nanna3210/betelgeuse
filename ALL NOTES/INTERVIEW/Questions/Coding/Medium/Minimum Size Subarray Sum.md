---
notion_page_id: 3f5db6aa-17a8-8174-85c3-e7e89d518f36
---
Absolutely! Let's break down the problem:

---

## 🧩 Problem: **Minimum Size Subarray Sum**

### ✅ Given:

- An array of **positive integers**, e.g. `nums = [2,3,1,2,4,3]`
    
- A **target sum**, e.g. `target = 7`
    

---

### 🎯 Goal:

Find the **smallest length** of a **contiguous subarray** of which the sum is **greater than or equal to** the target.

---

### 💡 Example:

```text
Input:
  nums = [2,3,1,2,4,3], target = 7

Possible subarrays with sum ≥ 7:
  - [4,3] → sum = 7, length = 2
  - [2,4,3] → sum = 9, length = 3
  - [3,1,2,4] → sum = 10, length = 4

Answer: 2 (because [4,3] is the smallest such subarray)
```

---

### ⚠️ Constraints:

- All numbers are **positive** ⇒ we can use a **sliding window**.
    
- If no such subarray exists, return **0**.
    

---

## 🪟 How Sliding Window Works Here:

We use two pointers `start` and `end` to form a window.  
As we move `end` to the right, we **add** values to the window sum.  
Once the `sum` becomes ≥ target, we **shrink** the window from the `start` side to find the minimal size.

---

### 🔁 Step-by-Step Walkthrough:

Let’s say `nums = [2,3,1,2,4,3]`, target = `7`.

|Step|start|end|Window|sum|Action|
|---|---|---|---|---|---|
|1|0|0|[2]|2|sum < 7 → expand `end`|
|2|0|1|[2,3]|5|sum < 7 → expand `end`|
|3|0|2|[2,3,1]|6|sum < 7 → expand `end`|
|4|0|3|[2,3,1,2]|8|sum ≥ 7 → check length = 4, try shrinking|
|5|1|3|[3,1,2]|6|sum < 7 → stop shrinking|
|6|1|4|[3,1,2,4]|10|sum ≥ 7 → length = 4 → shrink|
|7|2|4|[1,2,4]|7|length = 3 → shrink|
|8|3|4|[2,4]|6|sum < 7|
|9|3|5|[2,4,3]|9|sum ≥ 7 → length = 3|
|10|4|5|[4,3]|7|✅ length = 2 → best so far|
|11|5|5|[3]|3|sum < 7 → done|

---

## ✅ Final Answer: `2`

---

### 🧠 Time Complexity:

- **O(n)** — Each element is visited at most twice (`end` expands, `start` contracts)
    

---

Would you like the **Java code** for this solution?
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

