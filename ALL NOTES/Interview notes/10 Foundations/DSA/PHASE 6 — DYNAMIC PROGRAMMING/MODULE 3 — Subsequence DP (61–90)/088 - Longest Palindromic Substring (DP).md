---
notion_page_id: 3f5db6aa-17a8-81be-93d3-fb3e9f5cbd84
---
# 088 - Longest Palindromic Substring (DP)

## Summary
Find the longest palindromic substring (contiguous).

## DP State
`dp[i][j]` = true if `s[i..j]` is palindrome.

## Transition
`dp[i][j] = (s[i] == s[j]) && (j - i < 2 || dp[i+1][j-1])`

## Steps
1. Initialize all length-1 substrings as true.
2. Increase length from 2..n.
3. Track longest.

## Java Skeleton
```java
String longestPalindrome(String s) {
    int n = s.length();
    boolean[][] dp = new boolean[n][n];
    int bestLen = 1, start = 0;
    for (int i = 0; i < n; i++) dp[i][i] = true;
    for (int len = 2; len <= n; len++) {
        for (int i = 0; i + len - 1 < n; i++) {
            int j = i + len - 1;
            if (s.charAt(i) == s.charAt(j) && (len <= 2 || dp[i+1][j-1])) {
                dp[i][j] = true;
                if (len > bestLen) { bestLen = len; start = i; }
            }
        }
    }
    return s.substring(start, start + bestLen);
}
```

## Complexity
Time: `O(n^2)`
Space: `O(n^2)`

## Diagram
```mermaid
flowchart TD
  A[s[i]==s[j]?] --> B[dp[i+1][j-1]]
  B --> C[palindrome]
```
