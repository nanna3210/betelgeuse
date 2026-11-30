---
notion_page_id: 3f5db6aa-17a8-8160-af52-eb79945e94ce
---
# 074 - Minimum Insertions to Make String Palindrome

## Summary
Minimum insertions required to make a string a palindrome.

## Key Idea
If `LPS` is longest palindromic subsequence length, then
`insertions = n - LPS`.

## Steps
1. Compute LPS using DP on subsequence.
2. Return `n - LPS`.

## Java Skeleton
```java
int minInsertions(String s) {
    int n = s.length();
    int[][] dp = new int[n][n];
    for (int i = 0; i < n; i++) dp[i][i] = 1;
    for (int len = 2; len <= n; len++) {
        for (int i = 0; i + len - 1 < n; i++) {
            int j = i + len - 1;
            if (s.charAt(i) == s.charAt(j)) {
                dp[i][j] = (len == 2) ? 2 : dp[i+1][j-1] + 2;
            } else {
                dp[i][j] = Math.max(dp[i+1][j], dp[i][j-1]);
            }
        }
    }
    return n - dp[0][n-1];
}
```

## Complexity
Time: `O(n^2)`
Space: `O(n^2)`

## Diagram
```mermaid
flowchart TD
  A[LPS length] --> B[n - LPS]
```
