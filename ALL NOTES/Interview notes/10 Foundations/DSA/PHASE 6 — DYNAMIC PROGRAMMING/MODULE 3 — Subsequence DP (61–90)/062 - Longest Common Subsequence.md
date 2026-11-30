---
notion_page_id: 3f5db6aa-17a8-81a8-9492-fbfca519bb82
---
# 062 - Longest Common Subsequence

## Summary
Given two strings, find the length of the longest sequence of characters that appears in both (order preserved, not necessarily contiguous).

## DP State
`dp[i][j]` = LCS length of `s1[0..i-1]` and `s2[0..j-1]`.

## Transition
If `s1[i-1] == s2[j-1]`:
`dp[i][j] = dp[i-1][j-1] + 1`
Else:
`dp[i][j] = max(dp[i-1][j], dp[i][j-1])`

## Base
`dp[0][*] = 0`, `dp[*][0] = 0`.

## Steps
1. Build a `(m+1) x (n+1)` table.
2. Fill row by row.
3. Answer is `dp[m][n]`.

## Example
`s1 = "abcde"`, `s2 = "ace"`
LCS = "ace", length = 3.

## Java Skeleton
```java
int lcs(String a, String b) {
    int m = a.length(), n = b.length();
    int[][] dp = new int[m+1][n+1];
    for (int i = 1; i <= m; i++) {
        for (int j = 1; j <= n; j++) {
            if (a.charAt(i-1) == b.charAt(j-1)) {
                dp[i][j] = dp[i-1][j-1] + 1;
            } else {
                dp[i][j] = Math.max(dp[i-1][j], dp[i][j-1]);
            }
        }
    }
    return dp[m][n];
}
```

## Complexity
Time: `O(m*n)`
Space: `O(m*n)` (opt `O(n)`).

## Diagram
```mermaid
flowchart TD
  A[match?] -->|Yes| B[dp[i-1][j-1] + 1]
  A -->|No| C[max(dp[i-1][j], dp[i][j-1])]
```
