---
notion_page_id: 3f5db6aa-17a8-8156-b657-c370651925c1
---
# 005 - House Robber II

## Summary
Maximize non-adjacent sum in a circular arrangement.

## Pattern
1D DP on two ranges.

## Approach
Compute max for [0..n-2] and [1..n-1], take max.

## Step-by-Step
1. If n==1 return nums[0].
2. Compute robRange(0,n-2).
3. Compute robRange(1,n-1).
4. Return max.

## Example
Input: [2,3,2]
Output: 3

## Code Skeleton (Java)
```java
int rob(int[] nums) {
    if (nums.length == 1) return nums[0];
    return Math.max(robRange(nums, 0, nums.length - 2), robRange(nums, 1, nums.length - 1));
}

int robRange(int[] nums, int l, int r) {
    int a = 0, b = 0;
    for (int i = l; i <= r; i++) {
        int c = Math.max(b, a + nums[i]);
        a = b; b = c;
    }
    return b;
}
```

## Complexity
- Time: O(n)
- Space: O(1)

## Diagram
```mermaid
flowchart LR
  A[Case1: exclude last] --> B
  A --> C[Case2: exclude first]
  B --> D[max]
  C --> D
```
