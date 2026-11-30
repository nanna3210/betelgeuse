---
notion_page_id: 3f5db6aa-17a8-81dc-ae6e-c39ec6270f20
---
# 045. Maximum subarray (Kadane)

## Summary
Find the maximum sum of a contiguous subarray.

## Pattern
Kadane's algorithm.

## Approach
Track best ending here and global best.

## Step-by-Step
1. cur = nums[0], best = nums[0].
2. For each x: cur = max(x, cur + x).
3. best = max(best, cur).

## Example
Input: [-2,1,-3,4,-1,2,1,-5,4]
Output: 6

## Code Skeleton (Java)
```java
int maxSubArray(int[] nums) {
    int cur = nums[0], best = nums[0];
    for (int i = 1; i < nums.length; i++) {
        cur = Math.max(nums[i], cur + nums[i]);
        best = Math.max(best, cur);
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
  A[cur=nums[0], best=nums[0]] --> B[For each x]
  B --> C[cur = max(x, cur+x)]
  C --> D[best = max(best, cur)]
  D --> B
```
