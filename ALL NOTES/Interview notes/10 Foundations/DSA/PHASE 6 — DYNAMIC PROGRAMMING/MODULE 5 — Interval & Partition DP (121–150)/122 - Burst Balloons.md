---
notion_page_id: 3f5db6aa-17a8-8118-b855-dbfb97c8a87c
---
# 122 - Burst Balloons

## Summary
Given balloons with values, bursting a balloon gives coins equal to product of adjacent remaining balloons. Maximize coins.

## Key Idea
Add 1 at both ends. Use interval DP by choosing which balloon to burst last in a range.

## DP State
`dp[l][r]` = max coins from bursting balloons between `l` and `r` (exclusive).

## Transition
For each `k` in `(l, r)`:
`dp[l][r] = max(dp[l][r], dp[l][k] + dp[k][r] + val[l]*val[k]*val[r])`

## Java Skeleton
```java
int maxCoins(int[] nums) {
    int n = nums.length;
    int[] a = new int[n+2];
    a[0] = a[n+1] = 1;
    for (int i = 0; i < n; i++) a[i+1] = nums[i];
    int[][] dp = new int[n+2][n+2];
    for (int len = 2; len <= n+1; len++) {
        for (int l = 0; l + len <= n+1; l++) {
            int r = l + len;
            for (int k = l+1; k < r; k++) {
                dp[l][r] = Math.max(dp[l][r], dp[l][k] + dp[k][r] + a[l]*a[k]*a[r]);
            }
        }
    }
    return dp[0][n+1];
}
```

## Complexity
Time: `O(n^3)`
Space: `O(n^2)`

## Diagram
```mermaid
flowchart TD
  A[l..r] --> B[choose last k]
  B --> C[max coins]
```
