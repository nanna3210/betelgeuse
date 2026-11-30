---
notion_page_id: 3f5db6aa-17a8-819a-a72a-c971124508f7
---
# 067 - Palindrome Partitioning II

## Summary
Partition string into the fewest number of palindromic substrings (minimum cuts).

## Steps
1. Precompute `isPal[i][j]` for all substrings.
2. `dp[i]` = min cuts needed for substring `s[0..i]`.

## Transition
If `s[j..i]` is palindrome:
`dp[i] = min(dp[i], dp[j-1] + 1)`
Special case: if `j == 0`, then `dp[i] = 0`.

## Example
`s = "aab"` → cut as "aa" | "b" → 1.

## Java Skeleton
```java
int minCut(String s) {
    int n = s.length();
    boolean[][] pal = new boolean[n][n];
    for (int len = 1; len <= n; len++) {
        for (int i = 0; i + len - 1 < n; i++) {
            int j = i + len - 1;
            if (s.charAt(i) == s.charAt(j)) {
                pal[i][j] = (len <= 2) || pal[i+1][j-1];
            }
        }
    }
    int[] dp = new int[n];
    for (int i = 0; i < n; i++) {
        dp[i] = i; // max cuts
        for (int j = 0; j <= i; j++) {
            if (pal[j][i]) {
                dp[i] = (j == 0) ? 0 : Math.min(dp[i], dp[j-1] + 1);
            }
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
  A[precompute pal] --> B[dp cuts]
  B --> C[min cut]
```
