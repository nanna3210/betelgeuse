---
notion_page_id: 3f5db6aa-17a8-81c1-bb3f-e8f118daf89c
---
# 130 - Predict the Winner

## Summary
Two players pick numbers from ends of array, optimal play. Determine if player 1 can win or tie.

## DP State
`dp[i][j]` = max score difference current player can achieve from subarray `i..j`.

## Transition
`dp[i][j] = max(nums[i] - dp[i+1][j], nums[j] - dp[i][j-1])`

## Base
`dp[i][i] = nums[i]`.

## Java Skeleton
```java
boolean predictTheWinner(int[] nums) {
    int n = nums.length;
    int[][] dp = new int[n][n];
    for (int i = 0; i < n; i++) dp[i][i] = nums[i];
    for (int len = 2; len <= n; len++) {
        for (int i = 0; i + len - 1 < n; i++) {
            int j = i + len - 1;
            dp[i][j] = Math.max(nums[i] - dp[i+1][j], nums[j] - dp[i][j-1]);
        }
    }
    return dp[0][n-1] >= 0;
}
```

## Complexity
Time: `O(n^2)`
Space: `O(n^2)`

## Diagram
```mermaid
flowchart TD
  A[choose left] --> C[max diff]
  B[choose right] --> C
```
