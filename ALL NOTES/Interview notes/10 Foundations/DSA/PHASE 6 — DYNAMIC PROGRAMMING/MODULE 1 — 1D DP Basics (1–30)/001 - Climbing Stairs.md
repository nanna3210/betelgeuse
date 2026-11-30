---
notion_page_id: 3f5db6aa-17a8-8197-b3c2-ea5309a6d3c6
---
# 001 - Climbing Stairs

## Summary
Count ways to reach the top by taking 1 or 2 steps.

## Pattern
1D DP (Fibonacci).

## Approach
dp[i] = dp[i-1] + dp[i-2].

## Step-by-Step
1. Base: dp[0]=1, dp[1]=1.
2. For i from 2..n: dp[i]=dp[i-1]+dp[i-2].
3. Return dp[n].

## Example
Input: n=3
Output: 3

## Code Skeleton (Java)
```java
int climbStairs(int n) {
    if (n <= 1) return 1;
    int a = 1, b = 1;
    for (int i = 2; i <= n; i++) {
        int c = a + b;
        a = b;
        b = c;
    }
    return b;
}
```

## Complexity
- Time: O(n)
- Space: O(1)

## Diagram
```mermaid
flowchart LR
  A[dp[i]=dp[i-1]+dp[i-2]] --> B[Return dp[n]]
```
