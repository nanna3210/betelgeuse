---
notion_page_id: 3f5db6aa-17a8-81fb-ab4b-ee3adcb03774
---
# 084 - Longest Repeating Subsequence

## Summary
Find the longest subsequence that appears at least twice in the string without using the same index twice.

## Key Idea
This is LCS of the string with itself, but indices must differ.

## DP State
`dp[i][j]` = LRS length between `s[0..i-1]` and `s[0..j-1]` with `i != j`.

## Transition
If `s[i-1] == s[j-1]` and `i != j`:
`dp[i][j] = dp[i-1][j-1] + 1`
Else:
`dp[i][j] = max(dp[i-1][j], dp[i][j-1])`

## Java Skeleton
```java
int longestRepeatingSubseq(String s) {
    int n = s.length();
    int[][] dp = new int[n+1][n+1];
    for (int i = 1; i <= n; i++) {
        for (int j = 1; j <= n; j++) {
            if (s.charAt(i-1) == s.charAt(j-1) && i != j) {
                dp[i][j] = dp[i-1][j-1] + 1;
            } else {
                dp[i][j] = Math.max(dp[i-1][j], dp[i][j-1]);
            }
        }
    }
    return dp[n][n];
}
```

## Complexity
Time: `O(n^2)`
Space: `O(n^2)`

## Diagram
```mermaid
flowchart TD
  A[i!=j and match] --> B[dp[i-1][j-1] + 1]
  A -->|else| C[max(dp[i-1][j], dp[i][j-1])]
```
