---
notion_page_id: 3f5db6aa-17a8-819a-ab55-d4a50b3049d8
---
# 001 - Subsets

## Summary
Generate all subsets (the power set) of a list of distinct numbers.

## Pattern
Backtracking (choose / skip).

## Approach
Build a path list; at each index, either include the element or move on. Record path at each step.

## Step-by-Step
1. Start with an empty path.
2. At index i, add current element and recurse.
3. Backtrack (remove it) and recurse without it.
4. Collect all paths.

## Example
Input: [1,2]
Output: [[], [1], [2], [1,2]]

## Code Skeleton (Java)
```java
List<List<Integer>> subsets(int[] nums) {
    List<List<Integer>> res = new ArrayList<>();
    backtrack(0, nums, new ArrayList<>(), res);
    return res;
}

void backtrack(int idx, int[] nums, List<Integer> path, List<List<Integer>> res) {
    res.add(new ArrayList<>(path));
    for (int i = idx; i < nums.length; i++) {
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
  A[Start] --> B[Choose 1]
  A --> C[Skip 1]
  B --> D[Choose 2]
  B --> E[Skip 2]
  C --> F[Choose 2]
  C --> G[Skip 2]
```
