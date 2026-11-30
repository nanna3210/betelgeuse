# 034 - Triangle

## Summary
Given a triangle of numbers, find the minimum path sum from top to bottom. Each step can go to adjacent numbers in the next row.

## DP State
`dp[r][c]` = minimum sum to reach row `r`, index `c`.

## Transition
`dp[r][c] = triangle[r][c] + min(dp[r-1][c-1], dp[r-1][c])`

## Base
`dp[0][0] = triangle[0][0]`.

## Bottom-Up (Space Optimized)
Work from bottom row up using a 1D array.

## Steps
1. Copy last row into `dp`.
2. For each row from bottom-1 to top:
   - `dp[c] = triangle[r][c] + min(dp[c], dp[c+1])`
3. Answer is `dp[0]`.

## Example
Triangle:
```
2
3 4
6 5 7
4 1 8 3
```
Answer = 11 (2+3+5+1).

## Java Skeleton
```java
int minimumTotal(List<List<Integer>> tri) {
    int n = tri.size();
    int[] dp = new int[n];
    for (int i = 0; i < n; i++) dp[i] = tri.get(n-1).get(i);
    for (int r = n-2; r >= 0; r--) {
        for (int c = 0; c <= r; c++) {
            dp[c] = tri.get(r).get(c) + Math.min(dp[c], dp[c+1]);
        }
    }
    return dp[0];
}
```

## Complexity
Time: `O(n^2)`
Space: `O(n)`

## Diagram
```mermaid
flowchart TD
  A[Row r+1, c] --> B[Row r, c]
  C[Row r+1, c+1] --> B
```
