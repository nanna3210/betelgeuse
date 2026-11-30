---
notion_page_id: 3f5db6aa-17a8-8179-b0af-de27aefae5b9
---
# 018 - Longest Common Subsequence

## Summary
Find length of LCS between two strings.

## Pattern
2D DP.

## Approach
dp[i][j] = LCS length for prefixes i and j.

## Step-by-Step
1. dp[0][*]=0, dp[*][0]=0.
2. If chars match, dp[i][j]=1+dp[i-1][j-1].
3. Else dp[i][j]=max(dp[i-1][j], dp[i][j-1]).

## Example
Input: "abcde", "ace"
Output: 3

## Code Skeleton (Java)
```java
int lcs(String a, String b) {
    int m = a.length(), n = b.length();
    int[][] dp = new int[m+1][n+1];
    for (int i = 1; i <= m; i++) {
        for (int j = 1; j <= n; j++) {
            if (a.charAt(i-1) == b.charAt(j-1)) dp[i][j] = 1 + dp[i-1][j-1];
            else dp[i][j] = Math.max(dp[i-1][j], dp[i][j-1]);
        }
    }
    return dp[m][n];
}
```

## Complexity
- Time: O(m*n)
- Space: O(m*n)

## Diagram
```mermaid
flowchart LR
  A[dp[i][j]] --> B[match?]
  B --> C[+1]
```
