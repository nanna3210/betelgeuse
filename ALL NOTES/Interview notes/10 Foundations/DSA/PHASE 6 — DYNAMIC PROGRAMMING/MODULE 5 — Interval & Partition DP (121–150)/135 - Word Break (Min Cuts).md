---
notion_page_id: 3f5db6aa-17a8-8193-96a3-e80e0a7706a9
---
# 135 - Word Break (Min Cuts)

## Summary
Split string into dictionary words with minimum number of cuts.

## DP State
`dp[i]` = min cuts to split prefix `s[0..i)` into words.

## Transition
For each `j < i`, if `s[j..i)` in dict:
`dp[i] = min(dp[i], dp[j] + 1)`.

## Java Skeleton
```java
int minWordBreak(String s, java.util.Set<String> dict) {
    int n = s.length();
    int[] dp = new int[n+1];
    java.util.Arrays.fill(dp, 1_000_000);
    dp[0] = 0;
    for (int i = 1; i <= n; i++) {
        for (int j = 0; j < i; j++) {
            if (dict.contains(s.substring(j, i))) {
                dp[i] = Math.min(dp[i], dp[j] + 1);
            }
        }
    }
    return dp[n];
}
```

## Complexity
Time: `O(n^2)`
Space: `O(n)`

## Diagram
```mermaid
flowchart TD
  A[prefix i] --> B[try split j]
  B --> C[min cuts]
```
