---
notion_page_id: 3f5db6aa-17a8-81b7-b3a1-d7c69f540cb7
---
# 046 - Count All Paths (With Obstacles)

## Summary
Count total paths from top-left to bottom-right with right/down moves and obstacles.

## DP State
Same as Unique Paths II but generalized for clarity.
`dp[r][c]` = number of ways to reach `(r,c)`.

## Transition
If blocked: `dp[r][c] = 0`
Else: `dp[r][c] = dp[r-1][c] + dp[r][c-1]`.

## Edge Handling
Stop propagation past blocked cells in first row/col.

## Java Skeleton
```java
int countPaths(int[][] grid) {
    int m = grid.length, n = grid[0].length;
    int[][] dp = new int[m][n];
    if (grid[0][0] == 1) return 0;
    dp[0][0] = 1;
    for (int c = 1; c < n; c++) dp[0][c] = (grid[0][c] == 1) ? 0 : dp[0][c-1];
    for (int r = 1; r < m; r++) dp[r][0] = (grid[r][0] == 1) ? 0 : dp[r-1][0];
    for (int r = 1; r < m; r++) {
        for (int c = 1; c < n; c++) {
            dp[r][c] = (grid[r][c] == 1) ? 0 : dp[r-1][c] + dp[r][c-1];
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
  A[blocked?] -->|Yes| B[dp=0]
  A -->|No| C[sum top+left]
```
