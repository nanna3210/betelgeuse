---
notion_page_id: 3f5db6aa-17a8-81ff-8c9c-e7aa7fe301d8
---
# 063 - Longest Palindromic Subsequence

## Summary
Find the length of the longest subsequence of a string that is a palindrome.

## DP State
`dp[i][j]` = length of LPS in substring `s[i..j]`.

## Transition
If `s[i] == s[j]`:
`dp[i][j] = dp[i+1][j-1] + 2`
Else:
`dp[i][j] = max(dp[i+1][j], dp[i][j-1])`

## Base
`dp[i][i] = 1` (single char).

## Fill Order
Increase substring length from 2 to n.

## Example
`s = "bbbab"`
LPS length = 4 ("bbbb").

## Java Skeleton
```java
int longestPalindromeSubseq(String s) {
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
    return dp[0][n-1];
}
```

## Complexity
Time: `O(n^2)`
Space: `O(n^2)`

## Diagram
```mermaid
flowchart TD
  A[i,j] --> B[s[i]==s[j]?]
  B -->|Yes| C[dp[i+1][j-1] + 2]
  B -->|No| D[max(dp[i+1][j], dp[i][j-1])]
```
