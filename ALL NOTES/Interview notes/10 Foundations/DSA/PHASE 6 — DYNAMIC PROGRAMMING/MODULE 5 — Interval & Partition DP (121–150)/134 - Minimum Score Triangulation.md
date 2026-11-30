---
notion_page_id: 3f5db6aa-17a8-81f4-8e43-e24c591e9cc0
---
# 134 - Minimum Score Triangulation of Polygon

## Summary
Given polygon vertices with weights, triangulate to minimize sum of triangle products.

## DP State
`dp[i][j]` = min score to triangulate polygon chain `i..j`.

## Transition
`dp[i][j] = min(dp[i][k] + dp[k][j] + val[i]*val[k]*val[j])`

## Java Skeleton
```java
int minScoreTriangulation(int[] val) {
    int n = val.length;
    int[][] dp = new int[n][n];
    for (int len = 3; len <= n; len++) {
        for (int i = 0; i + len - 1 < n; i++) {
            int j = i + len - 1;
            dp[i][j] = Integer.MAX_VALUE;
            for (int k = i+1; k < j; k++) {
                dp[i][j] = Math.min(dp[i][j], dp[i][k] + dp[k][j] + val[i]*val[k]*val[j]);
            }
        }
    }
    return dp[0][n-1];
}
```

## Complexity
Time: `O(n^3)`
Space: `O(n^2)`

## Diagram
```mermaid
flowchart TD
  A[i..j] --> B[choose k]
  B --> C[min score]
```
