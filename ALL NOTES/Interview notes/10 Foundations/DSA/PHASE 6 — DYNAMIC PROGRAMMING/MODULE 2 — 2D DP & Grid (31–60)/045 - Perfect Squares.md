---
notion_page_id: 3f5db6aa-17a8-81f0-9bab-cb7135762296
---
# 045 - Perfect Squares

## Summary
Given `n`, find the minimum number of perfect squares that sum to `n`.

## DP State
`dp[i]` = minimum squares to sum to `i`.

## Transition
`dp[i] = 1 + min(dp[i - j*j])` for all `j*j <= i`.

## Base
`dp[0] = 0`.

## Steps
1. Initialize dp with large values.
2. For each `i` from 1..n, try all squares.
3. Answer is `dp[n]`.

## Example
n = 12 -> 4 + 4 + 4 => 3.

## Java Skeleton
```java
int numSquares(int n) {
    int[] dp = new int[n+1];
    java.util.Arrays.fill(dp, n + 1);
    dp[0] = 0;
    for (int i = 1; i <= n; i++) {
        for (int j = 1; j*j <= i; j++) {
            dp[i] = Math.min(dp[i], 1 + dp[i - j*j]);
        }
    }
    return dp[n];
}
```

## Complexity
Time: `O(n*sqrt(n))`
Space: `O(n)`

## Diagram
```mermaid
flowchart LR
  A[i] --> B[try all j*j]
  B --> C[min]
```
