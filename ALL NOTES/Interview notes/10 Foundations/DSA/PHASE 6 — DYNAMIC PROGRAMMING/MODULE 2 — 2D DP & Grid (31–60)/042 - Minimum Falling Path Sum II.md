---
notion_page_id: 3f5db6aa-17a8-81a8-a418-c06d44e592ae
---
# 042 - Minimum Falling Path Sum II

## Summary
Like falling path, but you cannot choose the same column in consecutive rows.

## DP State
`dp[r][c]` = minimum sum to reach row `r` ending at column `c` with the constraint.

## Transition
`dp[r][c] = grid[r][c] + min(dp[r-1][k])` for all `k != c`.

## Optimization
Keep the smallest and second smallest values of previous row.
- If `c` is not the column of the smallest, use smallest.
- Else use second smallest.

## Steps
1. Initialize `dp` as first row.
2. For each next row, compute using min/second-min.
3. Answer is min of last row.

## Example
Grid:
```
1 2 3
4 5 6
7 8 9
```
Best = 13 (1→5→7 or 1→6→7 etc).

## Java Skeleton
```java
int minFallingPathSumII(int[][] grid) {
    int n = grid.length;
    int[] dp = new int[n];
    for (int c = 0; c < n; c++) dp[c] = grid[0][c];
    for (int r = 1; r < n; r++) {
        int min1 = Integer.MAX_VALUE, min2 = Integer.MAX_VALUE, idx1 = -1;
        for (int c = 0; c < n; c++) {
            if (dp[c] < min1) { min2 = min1; min1 = dp[c]; idx1 = c; }
            else if (dp[c] < min2) { min2 = dp[c]; }
        }
        int[] next = new int[n];
        for (int c = 0; c < n; c++) {
            int best = (c == idx1) ? min2 : min1;
            next[c] = grid[r][c] + best;
        }
        dp = next;
    }
    int ans = Integer.MAX_VALUE;
    for (int v : dp) ans = Math.min(ans, v);
    return ans;
}
```

## Complexity
Time: `O(n^2)`
Space: `O(n)`

## Diagram
```mermaid
flowchart LR
  A[min1] --> C[choose if different col]
  B[min2] --> D[use when same col]
```
