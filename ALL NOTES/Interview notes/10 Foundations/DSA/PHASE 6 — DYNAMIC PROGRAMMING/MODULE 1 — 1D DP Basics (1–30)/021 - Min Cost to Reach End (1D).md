---
notion_page_id: 3f5db6aa-17a8-816f-aca7-c7ec4bf796eb
---
# 021 - Min Cost to Reach End (1D)

## Summary
Find minimum cost to reach the last index with step options.

## Pattern
1D DP minimization.

## Approach
dp[i] = cost[i] + min(dp[i-1], dp[i-2]).

## Step-by-Step
1. Initialize dp for first steps.
2. Fill dp forward.
3. Return dp[n-1].

## Example
Input: cost=[1,100,1,1,1,100,1]
Output: 4

## Code Skeleton (Java)
```java
int minCost(int[] cost) {
    int n = cost.length;
    int[] dp = new int[n];
    dp[0] = cost[0];
    dp[1] = cost[1];
    for (int i = 2; i < n; i++) dp[i] = cost[i] + Math.min(dp[i-1], dp[i-2]);
    return dp[n-1];
}
```

## Complexity
- Time: O(n)
- Space: O(n)

## Diagram
```mermaid
flowchart LR
  A[dp[i]=cost[i]+min(dp[i-1],dp[i-2])] --> B[answer]
```
