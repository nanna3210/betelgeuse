---
notion_page_id: 3f5db6aa-17a8-8102-b174-c1777cc5a346
---
# 048 - Number of Paths with Exactly K Turns

## Summary
Count paths from top-left to bottom-right with exactly `K` turns. Moves are Right and Down only.

## DP State
`dp[r][c][k][d]` = number of ways to reach `(r,c)` with `k` turns and last direction `d` (0=R,1=D).

## Transition
If moving Right:
`dp[r][c][k][R] += dp[r][c-1][k][R] + dp[r][c-1][k-1][D]`

If moving Down:
`dp[r][c][k][D] += dp[r-1][c][k][D] + dp[r-1][c][k-1][R]`

## Base
Starting moves from `(0,0)` have 0 turns.

## Notes
This is heavier DP; for large grids, optimize to 3D by merging direction into layers.

## Java Skeleton
```java
long countPathsTurns(int m, int n, int K) {
    long[][][][] dp = new long[m][n][K+1][2];
    // start by moving right along first row
    for (int c = 1; c < n; c++) dp[0][c][0][0] = 1;
    // start by moving down along first col
    for (int r = 1; r < m; r++) dp[r][0][0][1] = 1;

    for (int r = 1; r < m; r++) {
        for (int c = 1; c < n; c++) {
            for (int k = 0; k <= K; k++) {
                dp[r][c][k][0] += dp[r][c-1][k][0];
                if (k > 0) dp[r][c][k][0] += dp[r][c-1][k-1][1];

                dp[r][c][k][1] += dp[r-1][c][k][1];
                if (k > 0) dp[r][c][k][1] += dp[r-1][c][k-1][0];
            }
        }
    }
    return dp[m-1][n-1][K][0] + dp[m-1][n-1][K][1];
}
```

## Complexity
Time: `O(m*n*K)`
Space: `O(m*n*K)`

## Diagram
```mermaid
flowchart TD
  A[last=R] --> B[continue R or turn from D]
  C[last=D] --> D[continue D or turn from R]
```
