---
notion_page_id: 3f5db6aa-17a8-817f-abed-d50ca51ba645
---
# 142 - Optimal Game Strategy (Pick Ends)

## Summary
Two players pick ends of array optimally. Find maximum value first player can obtain.

## DP State
`dp[i][j]` = max value current player can gain from subarray `i..j`.

## Transition
`dp[i][j] = max(
  nums[i] + min(dp[i+2][j], dp[i+1][j-1]),
  nums[j] + min(dp[i+1][j-1], dp[i][j-2])
)`

## Java Skeleton
```java
int optimalGame(int[] nums) {
    int n = nums.length;
    int[][] dp = new int[n][n];
    for (int i = 0; i < n; i++) dp[i][i] = nums[i];
    for (int len = 2; len <= n; len++) {
        for (int i = 0; i + len - 1 < n; i++) {
            int j = i + len - 1;
            int x = (i+2 <= j) ? dp[i+2][j] : 0;
            int y = (i+1 <= j-1) ? dp[i+1][j-1] : 0;
            int z = (i <= j-2) ? dp[i][j-2] : 0;
            dp[i][j] = Math.max(nums[i] + Math.min(x, y), nums[j] + Math.min(y, z));
        }
    }
    return dp[0][n-1];
}
```

## Complexity
Time: `O(n^2)`
Space: `O(n^2)`

## Diagram
```mermaid
flowchart TD
  A[pick left] --> C[max]
  B[pick right] --> C
```
