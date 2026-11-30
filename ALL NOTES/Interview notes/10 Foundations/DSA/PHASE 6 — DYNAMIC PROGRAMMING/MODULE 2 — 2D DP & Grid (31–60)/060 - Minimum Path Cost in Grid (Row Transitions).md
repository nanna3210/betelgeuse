---
notion_page_id: 3f5db6aa-17a8-81ad-a6d4-f2cd68b3f6f1
---
# 060 - Minimum Path Cost in Grid (Row Transitions)

## Summary
You are given a grid and a `moveCost` table. From `(r,c)`, next row you can go to any column `nc` with cost `grid[r][c] + moveCost[grid[r][c]][nc]`. Find minimum cost to reach last row.

## DP State
`dp[r][c]` = minimum cost to reach cell `(r,c)` (include grid value).

## Transition
For each next column `nc`:
`dp[r+1][nc] = min(dp[r+1][nc], dp[r][c] + moveCost[grid[r][c]][nc] + grid[r+1][nc])`

## Base
`dp[0][c] = grid[0][c]`.

## Answer
Min over `dp[lastRow][c]`.

## Java Skeleton
```java
int minPathCost(int[][] grid, int[][] moveCost) {
    int m = grid.length, n = grid[0].length;
    int[][] dp = new int[m][n];
    for (int c = 0; c < n; c++) dp[0][c] = grid[0][c];
    for (int r = 0; r < m-1; r++) {
        java.util.Arrays.fill(dp[r+1], Integer.MAX_VALUE);
        for (int c = 0; c < n; c++) {
            for (int nc = 0; nc < n; nc++) {
                int val = dp[r][c] + moveCost[grid[r][c]][nc] + grid[r+1][nc];
                dp[r+1][nc] = Math.min(dp[r+1][nc], val);
            }
        }
    }
    int ans = Integer.MAX_VALUE;
    for (int c = 0; c < n; c++) ans = Math.min(ans, dp[m-1][c]);
    return ans;
}
```

## Complexity
Time: `O(m*n*n)`
Space: `O(m*n)`

## Diagram
```mermaid
flowchart TD
  A[cell] --> B[try all next columns]
  B --> C[add moveCost + next cell]
```
