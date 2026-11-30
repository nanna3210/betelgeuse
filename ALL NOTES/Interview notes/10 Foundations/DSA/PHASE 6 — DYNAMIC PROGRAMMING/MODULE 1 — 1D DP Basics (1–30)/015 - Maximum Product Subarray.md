---
notion_page_id: 3f5db6aa-17a8-816b-b1d7-f65ab9f7b944
---
# 015 - Maximum Product Subarray

## Summary
Find the maximum product of a contiguous subarray (DP version).

## Pattern
DP with max/min tracking.

## Approach
Track max and min ending at each index because negatives flip sign.

## Step-by-Step
1. Initialize max=min=nums[0].
2. For each x: swap if x<0.
3. max = max(x, max*x), min = min(x, min*x).
4. Track best.

## Example
Input: [2,3,-2,4]
Output: 6

## Code Skeleton (Java)
```java
int maxProduct(int[] nums) {
    int max = nums[0], min = nums[0], best = nums[0];
    for (int i = 1; i < nums.length; i++) {
        int x = nums[i];
        if (x < 0) { int t = max; max = min; min = t; }
        max = Math.max(x, max * x);
        min = Math.min(x, min * x);
        best = Math.max(best, max);
    }
    return best;
}
```

## Complexity
- Time: O(n)
- Space: O(1)

## Diagram
```mermaid
flowchart LR
  A[x] --> B[swap if x<0]
  B --> C[update max/min]
```
