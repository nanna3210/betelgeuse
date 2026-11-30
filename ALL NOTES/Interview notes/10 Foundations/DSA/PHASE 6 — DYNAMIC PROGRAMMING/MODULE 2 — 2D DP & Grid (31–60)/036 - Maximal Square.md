---
notion_page_id: 3f5db6aa-17a8-815e-8e61-d16c758fd8a7
---
# 036 - Maximal Square

## Summary
Find the area of the largest square containing only `1`s in a binary matrix.

## DP State
`dp[r][c]` = size of largest square ending at `(r, c)`.

## Transition
If `matrix[r][c] == 1`:
`dp[r][c] = 1 + min(dp[r-1][c], dp[r][c-1], dp[r-1][c-1])`
Else `dp[r][c] = 0`.

## Answer
`maxSize^2`

## Example
Matrix:
```
1 0 1 0 0
1 0 1 1 1
1 1 1 1 1
1 0 0 1 0
```
Max square size = 2, area = 4.

## Java Skeleton
```java
int maximalSquare(char[][] matrix) {
    int m = matrix.length, n = matrix[0].length;
    int[][] dp = new int[m][n];
    int max = 0;
    for (int r = 0; r < m; r++) {
        for (int c = 0; c < n; c++) {
            if (matrix[r][c] == '1') {
                if (r == 0 || c == 0) dp[r][c] = 1;
                else dp[r][c] = 1 + Math.min(dp[r-1][c], Math.min(dp[r][c-1], dp[r-1][c-1]));
                max = Math.max(max, dp[r][c]);
            }
        }
    }
    return max * max;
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
  D --> E[dp = 1 + min]
```
