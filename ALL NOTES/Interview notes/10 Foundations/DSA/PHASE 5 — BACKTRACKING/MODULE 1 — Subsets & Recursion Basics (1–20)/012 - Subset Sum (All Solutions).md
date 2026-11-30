---
notion_page_id: 3f5db6aa-17a8-8151-97b5-fb2bb22327fe
---
# 012 - Subset Sum (All Solutions)

## Summary
List all subsets whose sum equals target.

## Pattern
Backtracking with pruning.

## Approach
Build path, track running sum, and collect valid paths.

## Step-by-Step
1. If sum == target, record path.
2. If sum > target or idx == n, stop.
3. Choose nums[idx], recurse; skip nums[idx], recurse.

## Example
Input: nums=[2,3,6,7], target=7
Output: [[7 Example Query]]

## Code Skeleton (Java)
```java
void subsetSumAll(int[] nums, int idx, int sum, int target, List<Integer> path, List<List<Integer>> res) {
    if (sum == target) { res.add(new ArrayList<>(path)); return; }
    if (idx == nums.length || sum > target) return;
    path.add(nums[idx]);
    subsetSumAll(nums, idx + 1, sum + nums[idx], target, path, res);
    path.remove(path.size() - 1);
    subsetSumAll(nums, idx + 1, sum, target, path, res);
}
```

## Complexity
- Time: O(2^n)
- Space: O(n)

## Diagram
```mermaid
flowchart TD
  A[Sum] --> B[Take]
  A --> C[Skip]
```
