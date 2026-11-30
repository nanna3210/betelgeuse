---
notion_page_id: 3f5db6aa-17a8-81bd-b479-e96d2e427548
---
# 038 - Count Square Submatrices

## Summary
Count all square submatrices with all `1`s.

## DP State
`dp[r][c]` = size of largest square ending at `(r, c)`.

## Transition
If `matrix[r][c] == 1`:
`dp[r][c] = 1 + min(top, left, diag)`
Else `dp[r][c] = 0`.

## Answer
Sum of all `dp[r][c]` values.

## Example
Matrix:
```
1 0 1
1 1 0
1 1 0
```
`dp`:
```
1 0 1
1 1 0
1 2 0
```
Sum = 6.

## Java Skeleton
```java
int countSquares(int[][] matrix) {
    int m = matrix.length, n = matrix[0].length;
    int[][] dp = new int[m][n];
    int total = 0;
    for (int r = 0; r < m; r++) {
        for (int c = 0; c < n; c++) {
            if (matrix[r][c] == 1) {
                if (r == 0 || c == 0) dp[r][c] = 1;
                else dp[r][c] = 1 + Math.min(dp[r-1][c], Math.min(dp[r][c-1], dp[r-1][c-1]));
                total += dp[r][c];
            }
        }
    }
    return total;
}
```

## Complexity
Time: `O(m*n)`
Space: `O(m*n)`

## Diagram
```mermaid
flowchart TD
  A[top] --> D[min]
  B[left] --> D
  C[diag] --> D
  D --> E[dp size]
```
