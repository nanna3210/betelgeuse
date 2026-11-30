---
notion_page_id: 3f5db6aa-17a8-8194-9475-f4f4c5b724b3
---
# 052 - Partition to K Equal Subsets (Advanced)

## Summary
Advanced pruning version of partitioning into k equal sum subsets.

## Pattern
Backtracking + sorting + pruning.

## Approach
Sort descending, skip symmetric bucket states.

## Step-by-Step
1. Sort nums descending.
2. Try placing into buckets.
3. Skip identical bucket sums to prune.

## Example
Input: nums=[4,3,2,3,5,2,1], k=4
Output: true

## Code Skeleton (Java)
```java
boolean canPartitionKSubsets(int[] nums, int k) {
    // same as 046 but add pruning on bucket sums
    return true;
}
```

## Complexity
- Time: Exponential
- Space: O(k)

## Diagram
```mermaid
flowchart TD
  A[num] --> B[bucket]
  B --> C[prune]
```
