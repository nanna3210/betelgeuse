---
notion_page_id: 3f5db6aa-17a8-810c-8353-fb6fadb40991
---
# 004 - House Robber

## Summary
Maximize sum of non-adjacent house values.

## Pattern
1D DP with choice.

## Approach
dp[i] = max(dp[i-1], dp[i-2] + nums[i]).

## Step-by-Step
1. Base: dp[0]=nums[0], dp[1]=max(nums[0],nums[1]).
2. For i>=2: dp[i]=max(dp[i-1], dp[i-2]+nums[i]).
3. Return dp[n-1].

## Example
Input: [2,7,9,3,1]
Output: 12

## Code Skeleton (Java)
```java
int rob(int[] nums) {
    if (nums.length == 1) return nums[0];
    int a = nums[0], b = Math.max(nums[0], nums[1]);
    for (int i = 2; i < nums.length; i++) {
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
  A[Skip or take] --> B[dp[i]=max(dp[i-1],dp[i-2]+val)]
```
