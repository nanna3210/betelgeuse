---
notion_page_id: 3f5db6aa-17a8-8197-b148-eb9b3a6a8092
---
# 097 - Minimum Subset Difference

## Summary
Partition array into two subsets to minimize absolute difference of sums.

## Key Idea
Find subset sum `s` closest to `total/2`. Answer = `total - 2*s`.

## DP State
`dp[w]` = true if subset sum `w` possible.

## Java Skeleton
```java
int minSubsetDiff(int[] nums) {
    int sum = 0; for (int x : nums) sum += x;
    int target = sum / 2;
    boolean[] dp = new boolean[target+1];
    dp[0] = true;
    for (int num : nums) {
        for (int w = target; w >= num; w--) {
            dp[w] = dp[w] || dp[w - num];
        }
    }
    for (int w = target; w >= 0; w--) if (dp[w]) return sum - 2*w;
    return sum;
}
```

## Complexity
Time: `O(n*sum)`
Space: `O(sum)`

## Diagram
```mermaid
flowchart TD
  A[subset sum near half] --> B[min diff]
```
