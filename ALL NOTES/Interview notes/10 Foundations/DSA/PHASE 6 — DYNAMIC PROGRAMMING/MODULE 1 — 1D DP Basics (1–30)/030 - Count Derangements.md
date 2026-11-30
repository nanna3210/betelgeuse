---
notion_page_id: 3f5db6aa-17a8-817b-9edc-cb98ad675de4
---
# 030 - Count Derangements

## Summary
Count permutations where no element is in its original position.

## Pattern
1D DP.

## Approach
dp[n] = (n-1) * (dp[n-1] + dp[n-2]).

## Step-by-Step
1. dp[1]=0, dp[2]=1.
2. Fill up to n.

## Example
Input: n=3
Output: 2

## Code Skeleton (Java)
```java
int derangement(int n) {
    if (n == 1) return 0;
    if (n == 2) return 1;
    long a = 0, b = 1;
    for (int i = 3; i <= n; i++) {
        long c = (i - 1) * (a + b);
        a = b; b = c;
    }
    return (int) b;
}
```

## Complexity
- Time: O(n)
- Space: O(1)

## Diagram
```mermaid
flowchart LR
  A[dp[n]=(n-1)(dp[n-1]+dp[n-2])] --> B[answer]
```
