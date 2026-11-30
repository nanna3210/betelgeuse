---
notion_page_id: 3f5db6aa-17a8-8134-9a5c-f396c4a60af6
---
# 091 - 0-1 Knapsack

## Summary
Given weights and values, pick items at most once to maximize value within capacity `W`.

## DP State
`dp[i][w]` = max value using first `i` items with capacity `w`.

## Transition
If `wt[i-1] <= w`:
`dp[i][w] = max(dp[i-1][w], val[i-1] + dp[i-1][w - wt[i-1]])`
Else:
`dp[i][w] = dp[i-1][w]`

## Base
`dp[0][*] = 0`, `dp[*][0] = 0`.

## Java Skeleton
```java
int knap01(int[] wt, int[] val, int W) {
    int n = wt.length;
    int[][] dp = new int[n+1][W+1];
    for (int i = 1; i <= n; i++) {
        for (int w = 0; w <= W; w++) {
            dp[i][w] = dp[i-1][w];
            if (wt[i-1] <= w) {
                dp[i][w] = Math.max(dp[i][w], val[i-1] + dp[i-1][w - wt[i-1]]);
            }
        }
    }
    return dp[n][W];
}
```

## Complexity
Time: `O(n*W)`
Space: `O(n*W)` (opt `O(W)`).

## Diagram
```mermaid
flowchart TD
  A[skip item] --> C[max]
  B[take item] --> C
```
