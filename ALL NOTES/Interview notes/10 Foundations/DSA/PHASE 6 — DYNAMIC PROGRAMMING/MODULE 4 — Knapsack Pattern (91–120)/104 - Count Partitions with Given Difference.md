---
notion_page_id: 3f5db6aa-17a8-81ec-87f8-edefd8758076
---
# 104 - Count Partitions with Given Difference

## Summary
Count ways to partition array into two subsets such that difference of sums is `D`.

## Key Idea
Let total sum be `S`. We need `S1 - S2 = D` and `S1 + S2 = S`.
So `S1 = (S + D)/2`. Count subsets with sum `S1`.

## Java Skeleton
```java
int countPartitionsDiff(int[] nums, int D) {
    int S = 0; for (int x : nums) S += x;
    if ((S + D) % 2 != 0 || S < D) return 0;
    int target = (S + D) / 2;
    int[] dp = new int[target+1];
    dp[0] = 1;
    for (int num : nums) {
        for (int w = target; w >= num; w--) {
            dp[w] += dp[w - num];
        }
    }
    return dp[target];
}
```

## Complexity
Time: `O(n*target)`
Space: `O(target)`

## Diagram
```mermaid
flowchart TD
  A[transform to subset sum] --> B[count subsets]
```
