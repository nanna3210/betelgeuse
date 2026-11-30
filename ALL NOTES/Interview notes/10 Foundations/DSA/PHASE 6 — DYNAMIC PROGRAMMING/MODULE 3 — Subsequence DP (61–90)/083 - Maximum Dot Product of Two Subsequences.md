---
notion_page_id: 3f5db6aa-17a8-81dc-bcf7-dbce8225584d
---
# 083 - Maximum Dot Product of Two Subsequences

## Summary
Pick non-empty subsequences from two arrays to maximize dot product.

## DP State
`dp[i][j]` = max dot product using `nums1[0..i]` and `nums2[0..j]` with non-empty constraint.

## Transition
`dp[i][j] = max(
  nums1[i]*nums2[j],
  nums1[i]*nums2[j] + dp[i-1][j-1],
  dp[i-1][j],
  dp[i][j-1]
)`

## Java Skeleton
```java
int maxDotProduct(int[] a, int[] b) {
    int m = a.length, n = b.length;
    int[][] dp = new int[m][n];
    for (int i = 0; i < m; i++) {
        for (int j = 0; j < n; j++) {
            int prod = a[i] * b[j];
            int best = prod;
            if (i > 0 && j > 0) best = Math.max(best, prod + dp[i-1][j-1]);
            if (i > 0) best = Math.max(best, dp[i-1][j]);
            if (j > 0) best = Math.max(best, dp[i][j-1]);
            dp[i][j] = best;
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
  A[i,j] --> B[prod]
  B --> C[max with dp neighbors]
```
