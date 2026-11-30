---
notion_page_id: 3f5db6aa-17a8-81b5-a9cc-de7dba55a8f2
---
# 143 - Minimum Cost to Partition String

## Summary
Partition a string into substrings, each cost equals length * max char value. Minimize total cost.

## DP State
`dp[i]` = min cost to partition prefix `s[0..i)`.

## Transition
`dp[i] = min(dp[j] + cost(j..i-1))`

## Java Skeleton
```java
int minCostPartitionString(String s) {
    int n = s.length();
    int[] dp = new int[n+1];
    java.util.Arrays.fill(dp, 1_000_000_000);
    dp[0] = 0;
    for (int i = 1; i <= n; i++) {
        int max = 0;
        for (int j = i-1; j >= 0; j--) {
            max = Math.max(max, s.charAt(j) - 'a' + 1);
            int cost = (i - j) * max;
            dp[i] = Math.min(dp[i], dp[j] + cost);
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
  B --> C[min cost]
```
