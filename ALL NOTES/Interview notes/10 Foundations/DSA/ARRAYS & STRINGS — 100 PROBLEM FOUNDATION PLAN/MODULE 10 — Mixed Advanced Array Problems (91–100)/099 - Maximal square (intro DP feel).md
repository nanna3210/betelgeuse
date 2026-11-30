---
notion_page_id: 3f5db6aa-17a8-8147-8358-c86f7ca24063
---
# 099. Maximal square (intro DP feel)

## Summary
Find the largest square containing only 1s in a binary matrix.

## Pattern
Dynamic programming.

## Approach
dp[i][j] = min(top, left, diag) + 1 if cell is 1.

## Step-by-Step
1. Use dp table with same size.
2. For each cell with '1', compute dp.
3. Track maximum side length.

## Example
Input:
[ ["1","0","1","0","0"],
  ["1","0","1","1","1"],
  ["1","1","1","1","1"],
  ["1","0","0","1","0"] ]
Output: 4 (2x2 square)

## Code Skeleton (Java)
```java
int maximalSquare(char[][] matrix) {
    int m = matrix.length, n = matrix[0].length;
    int[][] dp = new int[m+1][n+1];
    int max = 0;
    for (int i = 1; i <= m; i++) {
        for (int j = 1; j <= n; j++) {
            if (matrix[i-1][j-1] == '1') {
                dp[i][j] = Math.min(dp[i-1][j], Math.min(dp[i][j-1], dp[i-1][j-1])) + 1;
                max = Math.max(max, dp[i][j]);
            }
        }
    }
    return max * max;
}
```

## Complexity
- Time: O(m*n)
- Space: O(m*n)

## Diagram
```mermaid
flowchart LR
  A[For each cell] --> B[dp = min(top,left,diag)+1]
  B --> C[Update max]
```
