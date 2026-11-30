---
notion_page_id: 3f5db6aa-17a8-8144-a86e-c22ec5b88647
---
# 032 - Unique Paths II

## Summary
Count paths in a grid with obstacles. Cells with `1` are blocked.

## DP State
`dp[r][c]` = number of ways to reach `(r, c)`.

## Transition
If cell is blocked, `dp[r][c] = 0`.
Else `dp[r][c] = dp[r-1][c] + dp[r][c-1]`.

## Base
If start is blocked, answer is 0. First row/col must stop after a block.

## Steps
1. If `grid[0][0] == 1`, return 0.
2. Initialize first row and column carefully.
3. Fill remaining cells with transition.

## Example
Grid:
```
0 0 0
0 1 0
0 0 0
```
Answer = 2.

## Dry Run
`dp`:
```
1 1 1
1 0 1
1 1 2
```

## Java Skeleton
```java
int uniquePathsWithObstacles(int[][] grid) {
    int m = grid.length, n = grid[0].length;
    int[][] dp = new int[m][n];
    if (grid[0][0] == 1) return 0;
    dp[0][0] = 1;
    for (int c = 1; c < n; c++) {
        dp[0][c] = (grid[0][c] == 1) ? 0 : dp[0][c-1];
    }
    for (int r = 1; r < m; r++) {
        dp[r][0] = (grid[r][0] == 1) ? 0 : dp[r-1][0];
    }
    for (int r = 1; r < m; r++) {
        for (int c = 1; c < n; c++) {
            if (grid[r][c] == 1) dp[r][c] = 0;
            else dp[r][c] = dp[r-1][c] + dp[r][c-1];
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
  X[Obstacle?] -->|Yes| Z[dp=0]
  X -->|No| Y[dp[r-1][c] + dp[r][c-1]]
```
