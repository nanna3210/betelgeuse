---
notion_page_id: 3f5db6aa-17a8-811b-844b-eac02258573c
---
# 031 - Unique Paths

## Summary
Count how many ways to go from top-left to bottom-right in an `m x n` grid if you can only move Right or Down.

## When To Use
Use when a path count problem has fixed moves and no obstacles.

## DP State
`dp[r][c]` = number of ways to reach cell `(r, c)`.

## Transition
`dp[r][c] = dp[r-1][c] + dp[r][c-1]`

## Base
First row and first column have only 1 way.

## Steps
1. Create `dp` array `m x n`.
2. Fill row 0 and column 0 with 1.
3. Fill the rest using the transition.
4. Answer is `dp[m-1][n-1]`.

## Example
Grid 3 x 3.

## Dry Run (3x3)
`dp` after fill:

```
1 1 1
1 2 3
1 3 6
```
Answer = 6.

## Java Skeleton
```java
int uniquePaths(int m, int n) {
    int[][] dp = new int[m][n];
    for (int r = 0; r < m; r++) dp[r][0] = 1;
    for (int c = 0; c < n; c++) dp[0][c] = 1;
    for (int r = 1; r < m; r++) {
        for (int c = 1; c < n; c++) {
            dp[r][c] = dp[r-1][c] + dp[r][c-1];
        }
    }
    return dp[m-1][n-1];
}
```

## Complexity
Time: `O(m*n)`
Space: `O(m*n)` (can be optimized to `O(n)`).

## Diagram
```mermaid
flowchart TD
  A[dp[r-1][c]] --> C[dp[r][c]]
  B[dp[r][c-1]] --> C
```
