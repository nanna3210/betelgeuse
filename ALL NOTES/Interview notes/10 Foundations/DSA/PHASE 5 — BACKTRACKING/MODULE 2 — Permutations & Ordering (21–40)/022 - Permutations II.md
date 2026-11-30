---
notion_page_id: 3f5db6aa-17a8-8170-8cea-e54eb4b3c86a
---
# 022 - Permutations II

## Summary
Generate all unique permutations when duplicates exist.

## Pattern
Backtracking + skip duplicates.

## Approach
Sort numbers and skip same number at same recursion level.

## Step-by-Step
1. Sort nums.
2. If used[i] continue.
3. If i>0 and nums[i]==nums[i-1] and not used[i-1], skip.

## Example
Input: [1,1,2]
Output: [[1,1,2],[1,2,1],[2,1,1]]

## Code Skeleton (Java)
```java
List<List<Integer>> permuteUnique(int[] nums) {
    Arrays.sort(nums);
    List<List<Integer>> res = new ArrayList<>();
    boolean[] used = new boolean[nums.length];
    backtrack(nums, used, new ArrayList<>(), res);
    return res;
}

void backtrack(int[] nums, boolean[] used, List<Integer> path, List<List<Integer>> res) {
    if (path.size() == nums.length) { res.add(new ArrayList<>(path)); return; }
    for (int i = 0; i < nums.length; i++) {
        if (used[i]) continue;
        if (i > 0 && nums[i] == nums[i-1] && !used[i-1]) continue;
        used[i] = true;
        path.add(nums[i]);
        backtrack(nums, used, path, res);
        path.remove(path.size() - 1);
        used[i] = false;
    }
}
```

## Complexity
- Time: O(n!)
- Space: O(n)

## Diagram
```mermaid
flowchart TD
  A[Choose] --> B[Skip dup]
  B --> C[Recurse]
```
