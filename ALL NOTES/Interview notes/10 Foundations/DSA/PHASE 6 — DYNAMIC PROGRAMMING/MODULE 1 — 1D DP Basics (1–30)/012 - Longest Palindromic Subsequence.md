---
notion_page_id: 3f5db6aa-17a8-8195-93dd-d880713925cb
---
# 012 - Longest Palindromic Subsequence

## Summary
Find length of longest palindromic subsequence.

## Pattern
2D DP (subsequence).

## Approach
dp[l][r] = longest pal subseq in s[l..r].

## Step-by-Step
1. dp[i][i]=1.
2. For len from 2..n:
3. If s[l]==s[r], dp[l][r]=2+dp[l+1][r-1].
4. Else dp[l][r]=max(dp[l+1][r], dp[l][r-1]).

## Example
Input: "bbbab"
Output: 4

## Code Skeleton (Java)
```java
int longestPalindromeSubseq(String s) {
    int n = s.length();
    int[][] dp = new int[n][n];
    for (int i = 0; i < n; i++) dp[i][i] = 1;
    for (int len = 2; len <= n; len++) {
        for (int l = 0; l + len - 1 < n; l++) {
            int r = l + len - 1;
            if (s.charAt(l) == s.charAt(r)) dp[l][r] = 2 + dp[l+1][r-1];
            else dp[l][r] = Math.max(dp[l+1][r], dp[l][r-1]);
        }
    }
    return dp[0][n-1];
}
```

## Complexity
- Time: O(n^2)
- Space: O(n^2)

## Diagram
```mermaid
flowchart LR
  A[dp[l][r]] --> B[same ends?]
  B --> C[2 + dp[l+1][r-1]]
```
