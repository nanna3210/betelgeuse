---
notion_page_id: 3f5db6aa-17a8-817b-a503-d495a1b943c2
---
# 010 - Perfect Squares

## Summary
Find the least number of perfect square numbers that sum to n.

## Pattern
1D DP (minimization).

## Approach
dp[i] = min(dp[i - sq] + 1) for all squares <= i.

## Step-by-Step
1. dp[0]=0, dp[i]=inf.
2. For i from 1..n:
3. For each square s<=i: dp[i]=min(dp[i], dp[i-s]+1).
4. Return dp[n].

## Example
Input: n=12
Output: 3 (4+4+4)

## Code Skeleton (Java)
```java
int numSquares(int n) {
    int[] dp = new int[n + 1];
    Arrays.fill(dp, n + 1);
    dp[0] = 0;
    for (int i = 1; i <= n; i++) {
        for (int s = 1; s * s <= i; s++) {
            dp[i] = Math.min(dp[i], dp[i - s * s] + 1);
        }
    }
    return dp[n];
}
```

## Complexity
- Time: O(n * sqrt(n))
- Space: O(n)

## Diagram
```mermaid
flowchart LR
  A[dp[i]] --> B[min over squares]
  B --> C[dp[n]]
```
