---
notion_page_id: 3f5db6aa-17a8-8157-ab42-d1fa272dfa50
---
# 081. Maximum product subarray

## Summary
Find the maximum product of a contiguous subarray.

## Pattern
Dynamic tracking (max/min so far).

## Approach
Track both max and min product ending at each index because negatives flip sign.

## Step-by-Step
1. Initialize maxProd = minProd = nums[0].
2. For each element, compute new max/min.
3. Update global best.

## Example
Input: [2,3,-2,4]
Output: 6

## Code Skeleton (Java)
```java
int maxProduct(int[] nums) {
    int maxProd = nums[0], minProd = nums[0], best = nums[0];
    for (int i = 1; i < nums.length; i++) {
        int x = nums[i];
        if (x < 0) { int tmp = maxProd; maxProd = minProd; minProd = tmp; }
        maxProd = Math.max(x, maxProd * x);
        minProd = Math.min(x, minProd * x);
        best = Math.max(best, maxProd);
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
  A[Init max=min=nums[0]] --> B[For each x]
  B --> C{ x < 0? }
  C -->|Yes| D[Swap max/min]
  C -->|No| E[Keep]
  D --> F[Update max/min]
  E --> F
  F --> G[Update best]
  G --> B
```
