---
notion_page_id: 3f5db6aa-17a8-817e-bfbf-c8629716bd99
---
# 056 - Count Paths with Obstacles and Diagonal Moves

## Summary
Count paths from top-left to bottom-right when you can move Right, Down, or Diagonal (down-right), with obstacles.

## DP State
`dp[r][c]` = number of ways to reach `(r,c)`.

## Transition
If blocked: `dp[r][c] = 0`
Else: `dp[r][c] = dp[r-1][c] + dp[r][c-1] + dp[r-1][c-1]`.

## Java Skeleton
```java
long countPathsDiag(int[][] grid) {
    int m = grid.length, n = grid[0].length;
    long[][] dp = new long[m][n];
    if (grid[0][0] == 1) return 0;
    dp[0][0] = 1;
    for (int r = 0; r < m; r++) {
        for (int c = 0; c < n; c++) {
            if (grid[r][c] == 1) { dp[r][c] = 0; continue; }
            if (r == 0 && c == 0) continue;
            long ways = 0;
            if (r > 0) ways += dp[r-1][c];
            if (c > 0) ways += dp[r][c-1];
            if (r > 0 && c > 0) ways += dp[r-1][c-1];
            dp[r][c] = ways;
        }
    }
    return dp[m-1][n-1];
}
```

## Complexity
Time: `O(m*n)`
Space: `O(m*n)`

## Diagram
```mermaid
flowchart TD
  A[top] --> D[sum]
  B[left] --> D
  C[diag] --> D
```
