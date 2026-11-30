---
notion_page_id: 3f5db6aa-17a8-81df-903a-cdeb86b87577
---
# 140 - Minimum Cost to Partition Array

## Summary
Partition array into groups; cost of a group is max value inside. Minimize total cost with partition size constraints.

## DP State
`dp[i]` = min cost to partition first `i` elements.

## Transition
For each group length `len`:
`dp[i] = min(dp[i], dp[i-len] + max(arr[i-len..i-1]))`

## Java Skeleton
```java
int minCostPartition(int[] arr, int K) {
    int n = arr.length;
    int[] dp = new int[n+1];
    java.util.Arrays.fill(dp, 1_000_000_000);
    dp[0] = 0;
    for (int i = 1; i <= n; i++) {
        int max = 0;
        for (int len = 1; len <= K && i-len >= 0; len++) {
            max = Math.max(max, arr[i-len]);
            dp[i] = Math.min(dp[i], dp[i-len] + max);
        }
    }
    return dp[n];
}
```

## Complexity
Time: `O(n*K)`
Space: `O(n)`

## Diagram
```mermaid
flowchart TD
  A[i] --> B[try group length]
  B --> C[min cost]
```
