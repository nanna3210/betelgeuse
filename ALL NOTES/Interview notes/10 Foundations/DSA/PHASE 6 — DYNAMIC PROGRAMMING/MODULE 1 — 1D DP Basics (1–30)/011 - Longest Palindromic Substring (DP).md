---
notion_page_id: 3f5db6aa-17a8-81cb-bdfc-df3316ccddd0
---
# 011 - Longest Palindromic Substring (DP)

## Summary
Find the longest palindromic substring using DP.

## Pattern
2D DP (substring).

## Approach
dp[l][r] = true if s[l]==s[r] and inner substring is palindrome.

## Step-by-Step
1. Initialize dp[i][i]=true.
2. Expand length from 2..n.
3. Track longest valid window.

## Example
Input: "babad"
Output: "bab" or "aba"

## Code Skeleton (Java)
```java
String longestPalindrome(String s) {
    int n = s.length();
    boolean[][] dp = new boolean[n][n];
    int start = 0, maxLen = 1;
    for (int i = 0; i < n; i++) dp[i][i] = true;
    for (int len = 2; len <= n; len++) {
        for (int l = 0; l + len - 1 < n; l++) {
            int r = l + len - 1;
            if (s.charAt(l) == s.charAt(r) && (len == 2 || dp[l+1][r-1])) {
                dp[l][r] = true;
                if (len > maxLen) { maxLen = len; start = l; }
            }
        }
    }
    return s.substring(start, start + maxLen);
}
```

## Complexity
- Time: O(n^2)
- Space: O(n^2)

## Diagram
```mermaid
flowchart LR
  A[dp[l][r]] --> B[check s[l]==s[r]]
  B --> C[dp[l+1][r-1]]
```
