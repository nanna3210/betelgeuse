---
notion_page_id: 3f5db6aa-17a8-8100-8800-ef9d45620928
---
# 050 - Maximum Path Sum in Grid (Right/Down)

## Summary
Find maximum sum path from top-left to bottom-right (right/down only).

## DP State
`dp[r][c]` = maximum sum to reach `(r,c)`.

## Transition
`dp[r][c] = grid[r][c] + max(dp[r-1][c], dp[r][c-1])`

## Base
First row/col are cumulative sums.

## Java Skeleton
```java
int maxPathSum(int[][] grid) {
    int m = grid.length, n = grid[0].length;
    int[][] dp = new int[m][n];
    dp[0][0] = grid[0][0];
    for (int c = 1; c < n; c++) dp[0][c] = dp[0][c-1] + grid[0][c];
    for (int r = 1; r < m; r++) dp[r][0] = dp[r-1][0] + grid[r][0];
    for (int r = 1; r < m; r++) {
        for (int c = 1; c < n; c++) {
            dp[r][c] = grid[r][c] + Math.max(dp[r-1][c], dp[r][c-1]);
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
flowchart LR
  A[top] --> C[max]
  B[left] --> C
  C --> D[add grid value]
```
