---
notion_page_id: 3f5db6aa-17a8-814d-a750-cc22ca11f8bd
---
# 042. Pivot index

## Summary
Find an index where left sum equals right sum.

## Pattern
Prefix sum / total sum.

## Approach
Compute total sum, track left sum, compare with right sum at each index.

## Step-by-Step
1. total = sum(nums).
2. left = 0.
3. For each i: right = total - left - nums[i].
4. If left == right, return i. Else left += nums[i].

## Example
Input: [1,7,3,6,5,6]
Output: 3

## Code Skeleton (Java)
```java
int pivotIndex(int[] nums) {
    int total = 0;
    for (int x : nums) total += x;
    int left = 0;
    for (int i = 0; i < nums.length; i++) {
        int right = total - left - nums[i];
        if (left == right) return i;
        left += nums[i];
    }
    return -1;
}
```

## Complexity
- Time: O(n)
- Space: O(1)

## Diagram
```mermaid
flowchart LR
  A[total sum] --> B[scan i]
  B --> C[right = total - left - nums[i]]
  C --> D{left == right?}
  D -->|Yes| E[Return i]
  D -->|No| F[left += nums[i]]
  F --> B
```
