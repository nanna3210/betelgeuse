---
notion_page_id: 3f5db6aa-17a8-814d-bfd5-e3185d4160aa
---
# 109 - Bounded Knapsack

## Summary
Each item has a limited quantity. Maximize value under capacity.

## Key Idea
Convert each item with count `k` into sums of powers of two (binary splitting), then run 0/1 knapsack.

## Steps
1. For each item with count `k`, split into items with counts 1,2,4,...
2. Run 0/1 knapsack on expanded list.

## Java Skeleton
```java
int boundedKnapsack(int[] wt, int[] val, int[] cnt, int W) {
    java.util.List<Integer> nwt = new java.util.ArrayList<>();
    java.util.List<Integer> nval = new java.util.ArrayList<>();
    for (int i = 0; i < wt.length; i++) {
        int k = cnt[i];
        int p = 1;
        while (k > 0) {
            int take = Math.min(p, k);
            nwt.add(wt[i] * take);
            nval.add(val[i] * take);
            k -= take;
            p <<= 1;
        }
    }
    int[] dp = new int[W+1];
    for (int i = 0; i < nwt.size(); i++) {
        int w = nwt.get(i), v = nval.get(i);
        for (int cap = W; cap >= w; cap--) {
            dp[cap] = Math.max(dp[cap], v + dp[cap - w]);
        }
    }
    return dp[W];
}
```

## Complexity
Time: `O(W * sum(log cnt))`
Space: `O(W)`

## Diagram
```mermaid
flowchart TD
  A[split counts] --> B[0/1 knapsack]
```
