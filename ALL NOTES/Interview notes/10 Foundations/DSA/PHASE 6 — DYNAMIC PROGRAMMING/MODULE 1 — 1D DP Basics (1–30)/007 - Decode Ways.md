---
notion_page_id: 3f5db6aa-17a8-819e-98d5-c46bbc848cf1
---
# 007 - Decode Ways

## Summary
Count ways to decode a digit string where 1-26 map to A-Z.

## Pattern
1D DP with single/double step.

## Approach
dp[i] = ways to decode up to i, using one-digit and two-digit checks.

## Step-by-Step
1. dp[0]=1 (empty string).
2. For i from 1..n:
3. If s[i-1] != '0', add dp[i-1].
4. If two-digit valid (10-26), add dp[i-2].

## Example
Input: "226"
Output: 3

## Code Skeleton (Java)
```java
int numDecodings(String s) {
    int n = s.length();
    if (n == 0) return 0;
    int[] dp = new int[n + 1];
    dp[0] = 1;
    dp[1] = s.charAt(0) != '0' ? 1 : 0;
    for (int i = 2; i <= n; i++) {
        char c = s.charAt(i - 1);
        if (c != '0') dp[i] += dp[i - 1];
        int two = Integer.parseInt(s.substring(i - 2, i));
        if (two >= 10 && two <= 26) dp[i] += dp[i - 2];
    }
    return dp[n];
}
```

## Complexity
- Time: O(n)
- Space: O(n)

## Diagram
```mermaid
flowchart LR
  A[dp[i]] --> B[one-digit]
  A --> C[two-digit]
```
