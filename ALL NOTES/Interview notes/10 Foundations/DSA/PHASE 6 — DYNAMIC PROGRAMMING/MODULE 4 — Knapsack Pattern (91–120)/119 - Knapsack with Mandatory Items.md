---
notion_page_id: 3f5db6aa-17a8-81ea-8e58-f2635f53d911
---
# 119 - Maximum Profit with Weight Limit and Mandatory Items

## Summary
Maximize value with capacity `W`, but some items are mandatory. If mandatory items exceed capacity, return -1.

## Steps
1. Add all mandatory items weight/value.
2. Reduce capacity and run 0/1 knapsack on optional items.
3. Answer = mandatory value + best optional value.

## Java Skeleton
```java
int maxProfitWithMandatory(int[] wt, int[] val, boolean[] mandatory, int W) {
    int baseW = 0, baseV = 0;
    java.util.List<Integer> ow = new java.util.ArrayList<>();
    java.util.List<Integer> ov = new java.util.ArrayList<>();
    for (int i = 0; i < wt.length; i++) {
        if (mandatory[i]) { baseW += wt[i]; baseV += val[i]; }
        else { ow.add(wt[i]); ov.add(val[i]); }
    }
    if (baseW > W) return -1;
    int cap = W - baseW;
    int[] dp = new int[cap+1];
    for (int i = 0; i < ow.size(); i++) {
        int w = ow.get(i), v = ov.get(i);
        for (int c = cap; c >= w; c--) dp[c] = Math.max(dp[c], v + dp[c - w]);
    }
    int best = 0; for (int c = 0; c <= cap; c++) best = Math.max(best, dp[c]);
    return baseV + best;
}
```

## Complexity
Time: `O(n*W)`
Space: `O(W)`

## Diagram
```mermaid
flowchart TD
  A[mandatory items] --> B[reduce capacity]
  B --> C[0/1 knapsack optional]
```
