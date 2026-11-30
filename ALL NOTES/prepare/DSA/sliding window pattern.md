---
notion_page_id: 3f5db6aa-17a8-81bc-bd03-e5a10554005b
---
The Sliding Window technique does **not** have a single template because there are **3 major patterns**. If you master these three, you can solve almost every sliding window problem in interviews.

---

# Template 1: Fixed Size Sliding Window (Most Easy)

**Used when the window size is given (k).**

Examples

- Maximum sum of size K
    
- Average of K elements
    
- First negative integer in every window
    
- Maximum in every window
    

### Template

```java
int left = 0;

for (int right = 0; right < arr.length; right++) {

    // 1. Include current element
    // add arr[right]

    // 2. Window reached size k
    if (right - left + 1 == k) {

        // Process answer

        // Remove left element
        // subtract arr[left]

        left++;
    }
}
```

---

## Example

```java
int sum = 0;
int max = Integer.MIN_VALUE;
int left = 0;

for (int right = 0; right < nums.length; right++) {

    sum += nums[right];

    if (right - left + 1 == k) {

        max = Math.max(max, sum);

        sum -= nums[left];
        left++;
    }
}
```

---

# Template 2: Variable Size Window (Expand and Shrink)

Used when the window size is **not fixed**.

Examples

- Longest substring without repeating characters
    
- Longest substring with at most K distinct
    
- Fruit Into Baskets
    
- Longest ones after replacing K zeros
    

---

## General Template

```java
int left = 0;

for (int right = 0; right < n; right++) {

    // Expand window
    // include arr[right]

    while (window is invalid) {

        // Shrink window

        // remove arr[left]

        left++;
    }

    // Window is valid

    answer = Math.max(answer, right - left + 1);
}
```

---

## Visualization

```
L
v
1 2 3 4 5 6
      ^
      R

Expand

L
v
1 2 3 4 5 6
        ^
        R

Invalid

Shrink

    L
    v
1 2 3 4 5 6
        ^
        R

Valid

Continue
```

---

# Template 3: Minimum Window Type

These problems ask for the **smallest valid window**.

Examples

- Minimum Window Substring
    
- Smallest subarray with sum ≥ K
    

---

## General Template

```java
int left = 0;

for (int right = 0; right < n; right++) {

    // Expand window

    while (window is valid) {

        // Update answer

        answer = Math.min(answer, right - left + 1);

        // Shrink

        left++;
    }
}
```

Notice the difference:

Longest window

```java
while (invalid)
    shrink();
```

Minimum window

```java
while (valid)
    shrink();
```

This is one of the most important interview observations.

---

# Generic Master Template

```java
int left = 0;

for (int right = 0; right < n; right++) {

    // Step 1
    // Add nums[right] to window

    while (condition to shrink) {

        // Step 2
        // Remove nums[left]

        left++;
    }

    // Step 3
    // Update answer
}
```

Every sliding window problem follows these three steps.

---

# What changes from problem to problem?

Only these three pieces of logic:

```java
// Expand

add(nums[right]);
```

```java
// Shrink

remove(nums[left]);
left++;
```

```java
// Update Answer

ans = ...
```

Everything else remains the same.

---

# Common Window Data Structures

|Requirement|Data Structure|
|---|---|
|Sum|`int sum`|
|Frequency count|`HashMap<Character, Integer>`|
|Only lowercase letters|`int[] freq = new int[26]`|
|Distinct elements|`HashSet` or `HashMap`|
|Maximum element|`Deque` (Monotonic Queue)|
|Minimum element|`Deque`|
|Character counts|`int[128]` or `int[256]`|
|Vowel count|`int count`|
|Zero/One count|`int zeroCount`|

---

# How to Identify a Sliding Window Problem

Ask yourself these questions:

1. **Is the input an array or string?**
    
2. **Am I looking at a contiguous subarray or substring?**
    
3. **Do I need the longest, shortest, maximum, or minimum contiguous segment?**
    
4. **Can I reuse work from one window to the next instead of recomputing from scratch?**
    

If the answer is "yes" to these, sliding window is often the right approach.

---

# Pattern Recognition Cheat Sheet

|Question asks for...|Pattern|
|---|---|
|Every window of size `k`|Fixed-size window|
|Longest valid substring/subarray|Expand, shrink while **invalid**|
|Smallest valid substring/subarray|Expand, shrink while **valid**|
|At most `k` distinct elements|Variable-size window with frequency map|
|Exactly `k` distinct elements|Compute `atMost(k) - atMost(k - 1)`|
|Maximum/minimum in each window|Monotonic deque|
|Window sum/average|Running sum|

---

## Mental Algorithm

Whenever you see a potential sliding window problem, think in this order:

1. Initialize `left = 0`.
    
2. Move `right` forward one step at a time (expand the window).
    
3. Update the window state (sum, frequency, counts, etc.).
    
4. If the window violates the problem's constraint, move `left` forward until it becomes valid again.
    
5. Once the window is in the desired state, update the answer if appropriate.
    
6. Repeat until `right` reaches the end.
    

If you can clearly define:

- **what to add** when `right` moves,
    
- **when to shrink** by moving `left`,
    
- **what to remove** when `left` moves, and
    
- **when to update the answer**,
    

then you've essentially solved the sliding window framework for that problem.