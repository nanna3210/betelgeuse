---
notion_page_id: 3f5db6aa-17a8-817c-919f-f8c6245fb6fa
---
# 086 - Minimum Deletions to Make Two Strings Equal

## Summary
Minimum deletions to make two strings equal (only deletions allowed on both strings).

## Key Idea
Compute LCS length `L`. Answer is `(m - L) + (n - L)`.

## Java Skeleton
```java
int minDeletions(String a, String b) {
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
  A[LCS length] --> B[deletions = (m-L)+(n-L)]
```
