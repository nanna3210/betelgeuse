---
notion_page_id: 3f5db6aa-17a8-8120-a4fb-d578d51e0d1b
---
# 022 - Count Ways to Reach End (1D)

## Summary
Count number of ways to reach end with step options.

## Pattern
1D DP counting.

## Approach
dp[i] = dp[i-1] + dp[i-2].

## Step-by-Step
1. dp[0]=1, dp[1]=1.
2. Fill dp forward.
3. Return dp[n].

## Example
Input: n=4
Output: 5

## Code Skeleton (Java)
```java
int countWays(int n) {
    int a = 1, b = 1;
    for (int i = 2; i <= n; i++) {
        int c = a + b;
        a = b; b = c;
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
  A[dp[i]=dp[i-1]+dp[i-2]] --> B[answer]
```
