---
notion_page_id: 3f5db6aa-17a8-8170-a660-c41bae859e9b
---
# 025 - Maximum Circular Subarray

## Summary
Find maximum subarray sum in a circular array.

## Pattern
Kadane + min-subarray.

## Approach
Max circular = max(normal max, total - min subarray).

## Step-by-Step
1. Compute max subarray.
2. Compute min subarray.
3. Answer = max(maxSub, total - minSub).

## Example
Input: [5,-3,5]
Output: 10

## Code Skeleton (Java)
```java
int maxSubarraySumCircular(int[] nums) {
    int total = 0;
    int maxSum = nums[0], curMax = 0;
    int minSum = nums[0], curMin = 0;
    for (int x : nums) {
        curMax = Math.max(curMax + x, x);
        maxSum = Math.max(maxSum, curMax);
        curMin = Math.min(curMin + x, x);
        minSum = Math.min(minSum, curMin);
        total += x;
    }
    return maxSum < 0 ? maxSum : Math.max(maxSum, total - minSum);
}
```

## Complexity
- Time: O(n)
- Space: O(1)

## Diagram
```mermaid
flowchart LR
  A[max/min subarray] --> B[total-min]
```
