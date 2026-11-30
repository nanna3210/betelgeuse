---
notion_page_id: 3f5db6aa-17a8-815d-b7dd-e179d28eba67
---
# 004 - Power Set

## Summary
Generate the power set of a list (all subsets).

## Pattern
Backtracking / bitmasking.

## Approach
Same as subsets: record path and explore adding next elements.

## Step-by-Step
1. Start with empty path.
2. For each index, choose to include it, recurse.
3. Backtrack and continue.

## Example
Input: [1,2,3]
Output: 8 subsets

## Code Skeleton (Java)
```java
List<List<Integer>> powerSet(int[] nums) {
    List<List<Integer>> res = new ArrayList<>();
    backtrack(0, nums, new ArrayList<>(), res);
    return res;
}
```

## Complexity
- Time: O(2^n)
- Space: O(n)

## Diagram
```mermaid
flowchart TD
  A[Start] --> B[Choose/Skip each]
  B --> C[All subsets]
```
