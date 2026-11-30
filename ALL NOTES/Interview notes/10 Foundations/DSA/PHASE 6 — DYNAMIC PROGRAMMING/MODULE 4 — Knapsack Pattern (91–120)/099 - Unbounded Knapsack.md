---
notion_page_id: 3f5db6aa-17a8-81dd-931b-d55386009959
---
# 099 - Unbounded Knapsack

## Summary
Each item can be chosen unlimited times to maximize value with capacity `W`.

## DP State
`dp[w]` = max value for capacity `w`.

## Transition
For each item:
`dp[w] = max(dp[w], val[i] + dp[w - wt[i]])` (iterate forward).

## Java Skeleton
```java
int unboundedKnapsack(int[] wt, int[] val, int W) {
    int[] dp = new int[W+1];
    for (int i = 0; i < wt.length; i++) {
        for (int w = wt[i]; w <= W; w++) {
            dp[w] = Math.max(dp[w], val[i] + dp[w - wt[i]]);
        }
    }
    return dp[W];
}
```

## Complexity
Time: `O(n*W)`
Space: `O(W)`

## Diagram
```mermaid
flowchart TD
  A[item can repeat] --> B[forward dp update]
```
