---
notion_page_id: 3f5db6aa-17a8-81e2-a0bc-ed42751550a2
---
# 096 - Rod Cutting

## Summary
Cut a rod of length `N` into pieces to maximize profit. Each length has a price.

## Key Idea
This is unbounded knapsack.

## DP State
`dp[i]` = max revenue for length `i`.

## Transition
`dp[i] = max(dp[i], price[len] + dp[i - len])` for all `len <= i`.

## Java Skeleton
```java
int cutRod(int[] price, int n) {
    int[] dp = new int[n+1];
    for (int i = 1; i <= n; i++) {
        for (int len = 1; len <= i; len++) {
            dp[i] = Math.max(dp[i], price[len-1] + dp[i-len]);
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
  A[length i] --> B[try all cuts]
  B --> C[max]
```
