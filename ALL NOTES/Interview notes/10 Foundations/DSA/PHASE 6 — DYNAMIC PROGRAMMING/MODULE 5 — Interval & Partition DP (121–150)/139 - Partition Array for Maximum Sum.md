---
notion_page_id: 3f5db6aa-17a8-81ca-99d7-e1d1aa28c00b
---
# 139 - Partition Array for Maximum Sum

## Summary
Partition array into subarrays of length at most K. Maximize sum of (max in subarray * subarray length).

## DP State
`dp[i]` = max sum for prefix of length `i`.

## Transition
For each `len` from 1..K:
`dp[i] = max(dp[i], dp[i-len] + max(arr[i-len..i-1]) * len)`.

## Java Skeleton
```java
int maxSumAfterPartitioning(int[] arr, int K) {
    int n = arr.length;
    int[] dp = new int[n+1];
    for (int i = 1; i <= n; i++) {
        int max = 0;
        for (int len = 1; len <= K && i-len >= 0; len++) {
            max = Math.max(max, arr[i-len]);
            dp[i] = Math.max(dp[i], dp[i-len] + max * len);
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
  A[i] --> B[try partition lengths]
  B --> C[max]
```
