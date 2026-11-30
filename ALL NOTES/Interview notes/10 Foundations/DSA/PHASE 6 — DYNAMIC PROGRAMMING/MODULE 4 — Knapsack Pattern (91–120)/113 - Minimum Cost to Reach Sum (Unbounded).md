---
notion_page_id: 3f5db6aa-17a8-81a4-9917-e236a29625ef
---
# 113 - Minimum Cost to Reach Sum (Unbounded)

## Summary
Given costs for each number, find minimum cost to reach total sum (unbounded items).

## DP State
`dp[x]` = min cost to make sum `x`.

## Transition
`dp[x] = min(dp[x], cost[i] + dp[x - val[i]])`.

## Java Skeleton
```java
int minCostToSum(int[] val, int[] cost, int S) {
    int INF = 1_000_000_000;
    int[] dp = new int[S+1];
    java.util.Arrays.fill(dp, INF);
    dp[0] = 0;
    for (int i = 0; i < val.length; i++) {
        for (int x = val[i]; x <= S; x++) {
            dp[x] = Math.min(dp[x], cost[i] + dp[x - val[i]]);
        }
    }
    return dp[S] == INF ? -1 : dp[S];
}
```

## Complexity
Time: `O(n*S)`
Space: `O(S)`

## Diagram
```mermaid
flowchart TD
  A[dp[x]] --> B[min(cost[i] + dp[x-val[i]])]
```
