---
notion_page_id: 3f5db6aa-17a8-8159-a6fd-de0002b47fab
---
# 090 - Partition Equal Subset (Backtracking Version)

## Summary
Check if array can be partitioned into two equal subsets (backtracking).

## Pattern
Subset sum backtracking.

## Approach
Target = total/2, try include/exclude.

## Step-by-Step
1. Compute target sum.
2. DFS include/exclude.
3. Return true if target reaches 0.

## Example
Input: [1,5,11,5]
Output: true

## Code Skeleton (Java)
```java
boolean canPartition(int[] nums) {
    int sum = 0; for (int x : nums) sum += x;
    if (sum % 2 != 0) return false;
    return subset(nums, 0, sum / 2);
}
```

## Complexity
- Time: O(2^n)
- Space: O(n)

## Diagram
```mermaid
flowchart TD
  A[target] --> B[choose]
```
