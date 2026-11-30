---
notion_page_id: 3f5db6aa-17a8-816e-8aba-ff49f22711d2
---
# 117 - Maximum Value Subset with Exact Sum

## Summary
Given weights and values, pick a subset with total weight exactly `S` that maximizes value.

## DP State
`dp[s]` = max value with weight sum `s`, or `-INF` if impossible.

## Transition
`dp[s] = max(dp[s], val + dp[s - wt])` (0/1, backward).

## Java Skeleton
```java
int maxValueExactSum(int[] wt, int[] val, int S) {
    int NEG = -1_000_000_000;
    int[] dp = new int[S+1];
    java.util.Arrays.fill(dp, NEG);
    dp[0] = 0;
    for (int i = 0; i < wt.length; i++) {
        for (int s = S; s >= wt[i]; s--) {
            if (dp[s - wt[i]] != NEG) {
                dp[s] = Math.max(dp[s], val[i] + dp[s - wt[i]]);
            }
        }
    }
    return dp[S] == NEG ? -1 : dp[S];
}
```

## Complexity
Time: `O(n*S)`
Space: `O(S)`

## Diagram
```mermaid
flowchart TD
  A[exact sum] --> B[max value]
```
