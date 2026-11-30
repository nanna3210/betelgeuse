---
notion_page_id: 3f5db6aa-17a8-8147-8e27-db80ac3fa49b
---
# 053 - Gold Mine Problem

## Summary
Given a grid of gold, start from any cell in the first column and move to right-up, right, or right-down. Maximize gold collected.

## DP State
`dp[r][c]` = maximum gold collected when reaching `(r,c)`.

## Transition
`dp[r][c] = gold[r][c] + max(dp[r-1][c-1], dp[r][c-1], dp[r+1][c-1])`

## Base
`dp[r][0] = gold[r][0]`

## Answer
Max of last column.

## Java Skeleton
```java
int goldMine(int[][] g) {
    int m = g.length, n = g[0].length;
    int[][] dp = new int[m][n];
    for (int r = 0; r < m; r++) dp[r][0] = g[r][0];
    for (int c = 1; c < n; c++) {
        for (int r = 0; r < m; r++) {
            int best = dp[r][c-1];
            if (r > 0) best = Math.max(best, dp[r-1][c-1]);
            if (r+1 < m) best = Math.max(best, dp[r+1][c-1]);
            dp[r][c] = g[r][c] + best;
        }
    }
    int ans = 0;
    for (int r = 0; r < m; r++) ans = Math.max(ans, dp[r][n-1]);
    return ans;
}
```

## Complexity
Time: `O(m*n)`
Space: `O(m*n)`

## Diagram
```mermaid
flowchart LR
  A[left-up] --> D[max]
  B[left] --> D
  C[left-down] --> D
```
