---
notion_page_id: 3f5db6aa-17a8-817b-b69e-d33bb4522e37
---
# 144 - Minimum Cost to Make String Palindrome

## Summary
You can insert/delete characters to make string a palindrome. Find minimum operations.

## Key Idea
Minimum deletions = `n - LPS`. Same for insertions. If both allowed, min ops = `n - LPS`.

## Java Skeleton
```java
int minOpsPalindrome(String s) {
    int n = s.length();
    int[][] dp = new int[n][n];
    for (int i = 0; i < n; i++) dp[i][i] = 1;
    for (int len = 2; len <= n; len++) {
        for (int i = 0; i + len - 1 < n; i++) {
            int j = i + len - 1;
            if (s.charAt(i) == s.charAt(j)) dp[i][j] = (len == 2) ? 2 : dp[i+1][j-1] + 2;
            else dp[i][j] = Math.max(dp[i+1][j], dp[i][j-1]);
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
