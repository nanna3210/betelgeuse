---
notion_page_id: 3f5db6aa-17a8-8116-b977-fe7c3a7fcfb8
---
# 047 - Minimum Cost to Reach Bottom-Right (0-1 Grid)

## Summary
Grid has costs 0 or 1. Find minimum cost path from top-left to bottom-right (right/down).

## DP State
`dp[r][c]` = minimum cost to reach `(r,c)`.

## Transition
`dp[r][c] = grid[r][c] + min(dp[r-1][c], dp[r][c-1])`

## Note
If moves allowed all 4 directions, use 0-1 BFS. Here it's 2D DP.

## Java Skeleton
```java
int minCost01(int[][] grid) {
    int m = grid.length, n = grid[0].length;
    int[][] dp = new int[m][n];
    dp[0][0] = grid[0][0];
    for (int c = 1; c < n; c++) dp[0][c] = dp[0][c-1] + grid[0][c];
    for (int r = 1; r < m; r++) dp[r][0] = dp[r-1][0] + grid[r][0];
    for (int r = 1; r < m; r++) {
        for (int c = 1; c < n; c++) {
            dp[r][c] = grid[r][c] + Math.min(dp[r-1][c], dp[r][c-1]);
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
  A[top] --> C[min]
  B[left] --> C
  C --> D[add cost]
```
