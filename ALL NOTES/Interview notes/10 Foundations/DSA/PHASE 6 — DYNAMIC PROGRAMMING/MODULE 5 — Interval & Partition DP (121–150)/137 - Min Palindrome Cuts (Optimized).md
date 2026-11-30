---
notion_page_id: 3f5db6aa-17a8-8185-b02e-eeeba3effb61
---
# 137 - Minimum Palindrome Partition Cuts (Optimize)

## Summary
Another framing of min palindrome partition cuts with optimized pal table.

## DP State
`dp[i]` = min cuts for prefix `s[0..i]`.

## Transition
If `s[j..i]` palindrome:
`dp[i] = min(dp[i], dp[j-1] + 1)`.

## Java Skeleton
```java
int minCutsPalindrome(String s) {
    int n = s.length();
    boolean[][] pal = new boolean[n][n];
    int[] dp = new int[n];
    for (int i = 0; i < n; i++) {
        dp[i] = i;
        for (int j = 0; j <= i; j++) {
            if (s.charAt(i) == s.charAt(j) && (i-j <= 2 || pal[j+1][i-1])) {
                pal[j][i] = true;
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
  A[expand palindrome] --> B[update min cuts]
```
