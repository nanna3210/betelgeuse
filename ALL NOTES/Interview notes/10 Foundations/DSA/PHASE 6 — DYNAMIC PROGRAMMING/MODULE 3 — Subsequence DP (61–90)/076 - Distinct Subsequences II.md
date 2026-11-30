---
notion_page_id: 3f5db6aa-17a8-81a0-a208-c8dd1067a0ae
---
# 076 - Distinct Subsequences II

## Summary
Count the number of distinct non-empty subsequences in a string.

## Key Idea
Let `dp[i]` = number of distinct subsequences considering first `i` chars (including empty).
When adding char `c`:
`dp[i] = 2 * dp[i-1] - dp[lastIndex[c] - 1]` (to remove duplicates).

## Steps
1. Track last position of each char.
2. Use modulo if required by problem.

## Java Skeleton
```java
int distinctSubseqII(String s) {
    int MOD = 1_000_000_007;
    int n = s.length();
    long[] dp = new long[n+1];
    dp[0] = 1; // empty
    int[] last = new int[26];
    java.util.Arrays.fill(last, -1);

    for (int i = 1; i <= n; i++) {
        int ch = s.charAt(i-1) - 'a';
        dp[i] = (2 * dp[i-1]) % MOD;
        if (last[ch] != -1) {
            dp[i] = (dp[i] - dp[last[ch]] + MOD) % MOD;
        }
        last[ch] = i-1;
    }
    return (int)((dp[n] - 1 + MOD) % MOD); // exclude empty
}
```

## Complexity
Time: `O(n)`
Space: `O(n)`

## Diagram
```mermaid
flowchart TD
  A[dp[i-1]] --> B[2*dp[i-1]]
  C[remove duplicates] --> B
```
