---
notion_page_id: 3f5db6aa-17a8-810f-997b-ed6ca66b28df
---
# 148 - Partition Array into Minimum Segments (Max Cost)

## Summary
Partition array into segments. Cost of a segment = maximum value. Minimize total cost.

## DP State
`dp[i]` = min total cost for prefix `i`.

## Transition
`dp[i] = min(dp[i], dp[j] + max(arr[j..i-1]))`

## Java Skeleton
```java
int minMaxSegmentCost(int[] arr) {
    int n = arr.length;
    int[] dp = new int[n+1];
    java.util.Arrays.fill(dp, 1_000_000_000);
    dp[0] = 0;
    for (int i = 1; i <= n; i++) {
        int max = 0;
        for (int j = i-1; j >= 0; j--) {
            max = Math.max(max, arr[j]);
            dp[i] = Math.min(dp[i], dp[j] + max);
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
  A[i] --> B[try all j]
  B --> C[min cost]
```
