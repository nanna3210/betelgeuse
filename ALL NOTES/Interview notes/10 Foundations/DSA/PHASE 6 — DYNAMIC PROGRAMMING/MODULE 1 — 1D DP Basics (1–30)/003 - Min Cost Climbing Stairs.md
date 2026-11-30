---
notion_page_id: 3f5db6aa-17a8-8122-9c14-f4e9b6d85d9d
---
# 003 - Min Cost Climbing Stairs

## Summary
Find minimal cost to reach the top with costs per step.

## Pattern
1D DP.

## Approach
dp[i] = cost[i] + min(dp[i-1], dp[i-2]).

## Step-by-Step
1. Initialize dp[0]=cost[0], dp[1]=cost[1].
2. For i from 2..n-1: dp[i]=cost[i]+min(dp[i-1],dp[i-2]).
3. Answer = min(dp[n-1], dp[n-2]).

## Example
Input: [10,15,20]
Output: 15

## Code Skeleton (Java)
```java
int minCostClimbingStairs(int[] cost) {
    int n = cost.length;
    int a = cost[0], b = cost[1];
    for (int i = 2; i < n; i++) {
        int c = cost[i] + Math.min(a, b);
        a = b; b = c;
    }
    return Math.min(a, b);
}
```

## Complexity
- Time: O(n)
- Space: O(1)

## Diagram
```mermaid
flowchart LR
  A[dp[i]=cost[i]+min(dp[i-1],dp[i-2])] --> B[Answer min last two]
```
