---
notion_page_id: 3f5db6aa-17a8-814e-8b71-f116d6f959e2
---
# 021 - Permutations

## Summary
Generate all permutations of distinct numbers.

## Pattern
Backtracking with used[] array.

## Approach
Pick each unused number, add to path, recurse until length n.

## Step-by-Step
1. If path size == n, record.
2. For each number not used:
3. Mark used, add to path, recurse.
4. Backtrack.

## Example
Input: [1,2,3]
Output: 6 permutations

## Code Skeleton (Java)
```java
List<List<Integer>> permute(int[] nums) {
    List<List<Integer>> res = new ArrayList<>();
    boolean[] used = new boolean[nums.length];
    backtrack(nums, used, new ArrayList<>(), res);
    return res;
}

void backtrack(int[] nums, boolean[] used, List<Integer> path, List<List<Integer>> res) {
    if (path.size() == nums.length) { res.add(new ArrayList<>(path)); return; }
    for (int i = 0; i < nums.length; i++) {
        if (used[i]) continue;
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
  A[Pick next] --> B[Recurse]
  B --> C[Backtrack]
```
