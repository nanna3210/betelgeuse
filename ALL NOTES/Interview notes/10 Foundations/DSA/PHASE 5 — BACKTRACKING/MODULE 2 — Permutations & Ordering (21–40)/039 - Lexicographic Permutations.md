---
notion_page_id: 3f5db6aa-17a8-8100-836c-d2c27a27722b
---
# 039 - Lexicographic Permutations

## Summary
Generate permutations in lexicographic order.

## Pattern
Backtracking with sorted input.

## Approach
Sort input, then backtrack choosing unused characters in order.

## Step-by-Step
1. Sort array.
2. Choose next smallest unused element.
3. Recurse until length n.

## Example
Input: [1,2,3]
Output: permutations in order

## Code Skeleton (Java)
```java
void permuteLex(int[] nums, boolean[] used, List<Integer> path, List<List<Integer>> res) {
    if (path.size() == nums.length) { res.add(new ArrayList<>(path)); return; }
    for (int i = 0; i < nums.length; i++) {
        if (used[i]) continue;
        used[i] = true;
        path.add(nums[i]);
        permuteLex(nums, used, path, res);
        path.remove(path.size()-1);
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
  A[sorted] --> B[choose in order]
```
