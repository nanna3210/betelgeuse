---
notion_page_id: 3f5db6aa-17a8-81db-9ee4-c501dae410ad
---
# 111 - Count Combinations (Unbounded, Order Matters)

## Summary
Count number of ways to make amount using coins where order matters (permutations).

## DP State
`dp[x]` = number of ways to form sum `x`.

## Transition
For each sum `x`, try all coins:
`dp[x] += dp[x - coin]`.

## Java Skeleton
```java
int countPermutations(int amount, int[] coins) {
    int[] dp = new int[amount+1];
    dp[0] = 1;
    for (int x = 1; x <= amount; x++) {
        for (int c : coins) {
            if (x >= c) dp[x] += dp[x - c];
        }
    }
    return dp[amount];
}
```

## Complexity
Time: `O(amount * n)`
Space: `O(amount)`

## Diagram
```mermaid
flowchart TD
  A[sum x] --> B[try all coins]
  B --> C[dp[x] += dp[x-coin]]
```
