---
notion_page_id: 3f5db6aa-17a8-81b6-a7ec-ca3b1d2b9bfc
---
# 110 - Maximum Sum with Exact K Items

## Summary
Select exactly `K` items with total weight <= W to maximize value.

## DP State
`dp[i][w][k]` = max value using first `i` items, weight `w`, choosing exactly `k`.

## Transition
`dp[i][w][k] = max(dp[i-1][w][k], val[i-1] + dp[i-1][w-wt[i-1]][k-1])`

## Java Skeleton
```java
int maxValueExactK(int[] wt, int[] val, int W, int K) {
    int n = wt.length;
    int[][][] dp = new int[n+1][W+1][K+1];
    for (int i = 0; i <= n; i++) {
        for (int w = 0; w <= W; w++) {
            for (int k = 0; k <= K; k++) {
                dp[i][w][k] = Integer.MIN_VALUE / 4;
            }
        }
    }
    for (int i = 0; i <= n; i++) dp[i][0][0] = 0;

    for (int i = 1; i <= n; i++) {
        for (int w = 0; w <= W; w++) {
            for (int k = 0; k <= K; k++) {
                dp[i][w][k] = Math.max(dp[i][w][k], dp[i-1][w][k]);
                if (k > 0 && w >= wt[i-1]) {
                    dp[i][w][k] = Math.max(dp[i][w][k], val[i-1] + dp[i-1][w-wt[i-1]][k-1]);
                }
            }
        }
    }
    int best = 0;
    for (int w = 0; w <= W; w++) best = Math.max(best, dp[n][w][K]);
    return best;
}
```

## Complexity
Time: `O(n*W*K)`
Space: `O(n*W*K)`

## Diagram
```mermaid
flowchart TD
  A[skip item] --> C[max]
  B[take item (k-1)] --> C
```
