---
notion_page_id: 3f5db6aa-17a8-8178-b223-dd0764594d08
---
# 002 - Subsets II

## Summary
Generate all unique subsets when the input may contain duplicates.

## Pattern
Backtracking with duplicate-skip.

## Approach
Sort the array. At each level, skip duplicates to avoid repeating subsets.

## Step-by-Step
1. Sort nums.
2. Record current path.
3. For i from idx to end: if i>idx and nums[i]==nums[i-1], skip.
4. Choose nums[i], recurse, then backtrack.

## Example
Input: [1,2,2]
Output: [[], [1], [2], [1,2], [2,2], [1,2,2]]

## Code Skeleton (Java)
```java
List<List<Integer>> subsetsWithDup(int[] nums) {
    Arrays.sort(nums);
    List<List<Integer>> res = new ArrayList<>();
    backtrack(0, nums, new ArrayList<>(), res);
    return res;
}

void backtrack(int idx, int[] nums, List<Integer> path, List<List<Integer>> res) {
    res.add(new ArrayList<>(path));
    for (int i = idx; i < nums.length; i++) {
        if (i > idx && nums[i] == nums[i - 1]) continue;
        path.add(nums[i]);
        backtrack(i + 1, nums, path, res);
        path.remove(path.size() - 1);
    }
}
```

## Complexity
- Time: O(2^n)
- Space: O(n)

## Diagram
```mermaid
flowchart TD
  A[Start] --> B[Pick 1]
  A --> C[Skip 1]
  B --> D[Pick 2a]
  B --> E[Skip 2a]
  E --> F[Skip 2b (duplicate)]
```
