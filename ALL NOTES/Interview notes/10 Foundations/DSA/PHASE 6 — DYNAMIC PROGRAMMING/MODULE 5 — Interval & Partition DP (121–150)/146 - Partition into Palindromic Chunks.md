---
notion_page_id: 3f5db6aa-17a8-81cd-b6f4-fe29124792ac
---
# 146 - Partition Array into Palindromic Chunks

## Summary
Partition array/string into minimum number of palindromic chunks (interval DP).

## DP State
`dp[i]` = min chunks to partition prefix up to `i`.

## Transition
If `sub[j..i]` palindrome, `dp[i] = min(dp[i], dp[j-1] + 1)`.

## Java Skeleton
```java
int minPalindromeChunks(String s) {
    int n = s.length();
    boolean[][] pal = new boolean[n][n];
    for (int len = 1; len <= n; len++) {
        for (int i = 0; i + len - 1 < n; i++) {
            int j = i + len - 1;
            if (s.charAt(i) == s.charAt(j)) pal[i][j] = (len <= 2) || pal[i+1][j-1];
        }
    }
    int[] dp = new int[n];
    for (int i = 0; i < n; i++) {
        dp[i] = i + 1;
        for (int j = 0; j <= i; j++) {
            if (pal[j][i]) dp[i] = Math.min(dp[i], j == 0 ? 1 : dp[j-1] + 1);
        }
    }
    return dp[n-1];
}
```

## Complexity
Time: `O(n^2)`
Space: `O(n^2)`

## Diagram
```mermaid
flowchart TD
  A[prefix i] --> B[palindrome checks]
  B --> C[min chunks]
```
