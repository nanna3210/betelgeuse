---
notion_page_id: 3f5db6aa-17a8-819f-b502-e2e454f7efa0
---
# 082 - Shortest Common Supersequence Length

## Summary
Find length of shortest string that contains both strings as subsequences.

## Key Idea
Let `L = LCS(a, b)`.
`SCS length = a.length + b.length - L`.

## Java Skeleton
```java
int scsLength(String a, String b) {
    int m = a.length(), n = b.length();
    int[][] dp = new int[m+1][n+1];
    for (int i = 1; i <= m; i++) {
        for (int j = 1; j <= n; j++) {
            if (a.charAt(i-1) == b.charAt(j-1)) dp[i][j] = dp[i-1][j-1] + 1;
            else dp[i][j] = Math.max(dp[i-1][j], dp[i][j-1]);
        }
    }
    int lcs = dp[m][n];
    return m + n - lcs;
}
```

## Complexity
Time: `O(m*n)`
Space: `O(m*n)`

## Diagram
```mermaid
flowchart TD
  A[LCS length] --> B[m+n-LCS]
```
