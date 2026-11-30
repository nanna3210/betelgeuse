---
notion_page_id: 3f5db6aa-17a8-8114-a947-edf564c88985
---
# 087 - Minimum Insertions & Deletions to Convert String

## Summary
Convert `a` to `b` using only insertions and deletions. Find minimum operations.

## Key Idea
Let `L = LCS(a, b)`.
Deletions = `a.length - L`
Insertions = `b.length - L`
Total = sum.

## Java Skeleton
```java
int minInsertDelete(String a, String b) {
    int m = a.length(), n = b.length();
    int[][] dp = new int[m+1][n+1];
    for (int i = 1; i <= m; i++) {
        for (int j = 1; j <= n; j++) {
            if (a.charAt(i-1) == b.charAt(j-1)) dp[i][j] = dp[i-1][j-1] + 1;
            else dp[i][j] = Math.max(dp[i-1][j], dp[i][j-1]);
        }
    }
    int lcs = dp[m][n];
    return (m - lcs) + (n - lcs);
}
```

## Complexity
Time: `O(m*n)`
Space: `O(m*n)`

## Diagram
```mermaid
flowchart TD
  A[LCS length] --> B[del = m-L, ins = n-L]
  B --> C[total]
```
