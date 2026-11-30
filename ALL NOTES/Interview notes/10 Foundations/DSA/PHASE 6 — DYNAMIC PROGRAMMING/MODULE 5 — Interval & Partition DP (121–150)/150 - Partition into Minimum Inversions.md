---
notion_page_id: 3f5db6aa-17a8-8120-83d3-d14c7ee7b02c
---
# 150 - Partition into Minimum Inversions (Cost DP)

## Summary
Partition array into segments to minimize total inversions inside segments (interval DP, advanced).

## DP State
`dp[i]` = min inversion cost for prefix `i`.

## Transition
`dp[i] = min(dp[j] + invCost(j..i-1))`.

## Java Skeleton (conceptual)
```java
int minInversionCost(int[] arr) {
    int n = arr.length;
    int[] dp = new int[n+1];
    java.util.Arrays.fill(dp, 1_000_000_000);
    dp[0] = 0;
    for (int i = 1; i <= n; i++) {
        for (int j = 0; j < i; j++) {
            int cost = inversionCost(arr, j, i-1); // precompute for speed
            dp[i] = Math.min(dp[i], dp[j] + cost);
        }
    }
    return dp[n];
}
```

## Complexity
Time: `O(n^2)` with precomputed costs, otherwise worse.
Space: `O(n^2)` if storing costs.

## Diagram
```mermaid
flowchart TD
  A[prefix i] --> B[try split j]
  B --> C[add inversion cost]
```
