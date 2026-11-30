---
notion_page_id: 3f5db6aa-17a8-81b7-9aff-f54c7d2e836b
---
# 040 - Count Permutations with Constraint

## Summary
Count permutations that satisfy a given constraint (generic template).

## Pattern
Backtracking with constraint check.

## Approach
Try all choices, increment count when full permutation satisfies condition.

## Step-by-Step
1. If path length == n, validate and count.
2. For each unused element, choose and recurse.
3. Prune if constraint fails early.

## Example
Input: nums=[1,2,3], constraint: sum of prefix <= 4
Output: count

## Code Skeleton (Java)
```java
int countPerm(int[] nums, boolean[] used, List<Integer> path) {
    if (path.size() == nums.length) return 1; // or validate
    int count = 0;
    for (int i = 0; i < nums.length; i++) {
        if (used[i]) continue;
        if (!constraintOk(path, nums[i])) continue;
        used[i] = true;
        path.add(nums[i]);
        count += countPerm(nums, used, path);
        path.remove(path.size()-1);
        used[i] = false;
    }
    return count;
}
```

## Complexity
- Time: O(n!)
- Space: O(n)

## Diagram
```mermaid
flowchart TD
  A[try choice] --> B[check constraint]
  B --> C[recurse]
```
