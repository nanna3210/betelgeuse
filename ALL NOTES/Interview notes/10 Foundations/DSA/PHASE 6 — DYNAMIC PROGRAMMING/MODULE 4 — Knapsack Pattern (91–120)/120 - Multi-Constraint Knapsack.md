---
notion_page_id: 3f5db6aa-17a8-813d-830e-f01e1a2b524a
---
# 120 - Multi-Constraint Knapsack (2 Constraints)

## Summary
Each item has weight and volume. Pick subset within both limits to maximize value.

## DP State
`dp[w][v]` = max value with weight `w` and volume `v`.

## Transition
`dp[w][v] = max(dp[w][v], val + dp[w-wt][v-vol])` (0/1, backward).

## Java Skeleton
```java
int knapsack2D(int[] wt, int[] vol, int[] val, int W, int V) {
    int[][] dp = new int[W+1][V+1];
    for (int i = 0; i < wt.length; i++) {
        for (int w = W; w >= wt[i]; w--) {
            for (int v = V; v >= vol[i]; v--) {
                dp[w][v] = Math.max(dp[w][v], val[i] + dp[w-wt[i]][v-vol[i]]);
            }
        }
    }
    int best = 0;
    for (int w = 0; w <= W; w++) for (int v = 0; v <= V; v++) best = Math.max(best, dp[w][v]);
    return best;
}
```

## Complexity
Time: `O(n*W*V)`
Space: `O(W*V)`

## Diagram
```mermaid
flowchart TD
  A[weight+volume] --> B[2D dp update]
```
