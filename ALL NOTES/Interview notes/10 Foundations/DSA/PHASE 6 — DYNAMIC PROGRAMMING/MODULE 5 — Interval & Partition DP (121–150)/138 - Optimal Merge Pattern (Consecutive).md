---
notion_page_id: 3f5db6aa-17a8-8198-b76e-f4dca9d85078
---
# 138 - Optimal Merge Pattern

## Summary
Given file sizes, merge two at a time with cost = sum. Find minimum total cost (like Huffman merge).

## Note
Optimal solution uses min-heap (greedy), but DP can solve interval variant for consecutive merges.

## DP State (consecutive constraint)
`dp[i][j]` = min cost to merge consecutive files i..j.

## Transition
`dp[i][j] = min(dp[i][k] + dp[k+1][j] + sum(i..j))`

## Java Skeleton
```java
int optimalMergeConsecutive(int[] files) {
    int n = files.length;
    int[] pre = new int[n+1];
    for (int i = 0; i < n; i++) pre[i+1] = pre[i] + files[i];
    int[][] dp = new int[n][n];
    for (int len = 2; len <= n; len++) {
        for (int i = 0; i + len - 1 < n; i++) {
            int j = i + len - 1;
            dp[i][j] = Integer.MAX_VALUE;
            for (int k = i; k < j; k++) {
                dp[i][j] = Math.min(dp[i][j], dp[i][k] + dp[k+1][j] + (pre[j+1]-pre[i]));
            }
        }
    }
    return dp[0][n-1];
}
```

## Complexity
Time: `O(n^3)`
Space: `O(n^2)`

## Diagram
```mermaid
flowchart TD
  A[i..j] --> B[split k]
  B --> C[add sum]
```
