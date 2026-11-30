---
notion_page_id: 3f5db6aa-17a8-8158-9290-d3e1451e9d87
---
# 128 - Remove Boxes

## Summary
Given boxes with colors, remove consecutive boxes to maximize points: removing `k` boxes gives `k^2` points.

## DP State
`dp[l][r][k]` = max points from boxes `l..r` with `k` boxes of same color as `boxes[l]` attached to its left.

## Transition
1. Remove `boxes[l]` with its `k` same-color group:
`dp[l][r][k] = (k+1)^2 + dp[l+1][r][0]`
2. Try to merge `boxes[l]` with later same-color boxes `m`:
`dp[l][r][k] = max(dp[l][r][k], dp[l+1][m-1][0] + dp[m][r][k+1])`

## Java Skeleton (memoized)
```java
int removeBoxes(int[] boxes) {
    int n = boxes.length;
    int[][][] memo = new int[n][n][n];
    return dfs(boxes, 0, n-1, 0, memo);
}

int dfs(int[] b, int l, int r, int k, int[][][] memo) {
    if (l > r) return 0;
    if (memo[l][r][k] != 0) return memo[l][r][k];

    int res = (k+1)*(k+1) + dfs(b, l+1, r, 0, memo);
    for (int m = l+1; m <= r; m++) {
        if (b[m] == b[l]) {
            res = Math.max(res, dfs(b, l+1, m-1, 0, memo) + dfs(b, m, r, k+1, memo));
        }
    }
    return memo[l][r][k] = res;
}
```

## Complexity
Time: `O(n^4)`
Space: `O(n^3)`

## Diagram
```mermaid
flowchart TD
  A[l,r,k] --> B[remove now]
  A --> C[merge with later same color]
```
