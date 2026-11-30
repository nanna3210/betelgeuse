---
notion_page_id: 3f5db6aa-17a8-81d2-b664-eb020d6f3fbb
---
# 070 - Delete Operation for Two Strings

## Summary
Minimum deletions to make two strings equal. Only deletions allowed.

## Key Idea
If LCS length is `L`, then deletions = `(m - L) + (n - L)`.

## Steps
1. Compute LCS length.
2. Apply formula.

## Example
`s1 = "sea"`, `s2 = "eat"`.
LCS = "ea" (length 2). Deletions = (3-2) + (3-2) = 2.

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
  A[LCS length] --> B[deletions = (m-L) + (n-L)]
```
