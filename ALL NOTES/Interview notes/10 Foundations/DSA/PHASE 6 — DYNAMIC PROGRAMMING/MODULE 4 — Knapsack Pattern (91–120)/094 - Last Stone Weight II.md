---
notion_page_id: 3f5db6aa-17a8-810c-89b1-f0e1531791c6
---
# 094 - Last Stone Weight II

## Summary
Smash stones; minimize final weight. Equivalent to partition into two subsets minimizing difference.

## Key Idea
Let total sum be `S`. Find subset sum `s` closest to `S/2`. Answer = `S - 2*s`.

## DP State
`dp[w]` = true if subset sum `w` is possible.

## Java Skeleton
```java
int lastStoneWeightII(int[] stones) {
    int sum = 0; for (int x : stones) sum += x;
    int target = sum / 2;
    boolean[] dp = new boolean[target+1];
    dp[0] = true;
    for (int s : stones) {
        for (int w = target; w >= s; w--) {
            dp[w] = dp[w] || dp[w - s];
        }
    }
    for (int w = target; w >= 0; w--) {
        if (dp[w]) return sum - 2*w;
    }
    return sum;
}
```

## Complexity
Time: `O(n*sum)`
Space: `O(sum)`

## Diagram
```mermaid
flowchart TD
  A[subset sum closest to S/2] --> B[S - 2*s]
```
