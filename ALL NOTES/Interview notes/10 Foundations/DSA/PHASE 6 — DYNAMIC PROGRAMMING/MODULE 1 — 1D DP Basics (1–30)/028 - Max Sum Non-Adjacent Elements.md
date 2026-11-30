---
notion_page_id: 3f5db6aa-17a8-8161-95fd-ed99aad3d013
---
# 028 - Max Sum Non-Adjacent Elements

## Summary
Maximum sum of elements with no adjacent picks.

## Pattern
House Robber style.

## Approach
dp[i] = max(dp[i-1], dp[i-2] + nums[i]).

## Step-by-Step
1. Initialize dp.
2. Fill forward.
3. Return dp[n-1].

## Example
Input: [3,2,5,10,7]
Output: 15

## Code Skeleton (Java)
```java
int maxNonAdjacentSum(int[] nums) {
    int a = 0, b = 0;
    for (int x : nums) {
        int c = Math.max(b, a + x);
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
  A[choose/skip] --> B[dp update]
```
