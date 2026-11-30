---
notion_page_id: 3f5db6aa-17a8-81cc-a03f-d645f1c774d6
---
# 112 - Coin Change (Exact Number of Coins)

## Summary
Count ways to make `amount` using exactly `K` coins (unbounded).

## DP State
`dp[k][x]` = number of ways to make sum `x` using exactly `k` coins.

## Transition
`dp[k][x] += dp[k-1][x - coin]`.

## Java Skeleton
```java
int countWaysExactK(int amount, int K, int[] coins) {
    int[][] dp = new int[K+1][amount+1];
    dp[0][0] = 1;
    for (int k = 1; k <= K; k++) {
        for (int x = 1; x <= amount; x++) {
            for (int c : coins) {
                if (x >= c) dp[k][x] += dp[k-1][x - c];
            }
        }
    }
    return dp[K][amount];
}
```

## Complexity
Time: `O(K * amount * n)`
Space: `O(K * amount)`

## Diagram
```mermaid
flowchart TD
  A[k-1, x-coin] --> B[k, x]
```
