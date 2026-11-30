---
notion_page_id: 3f5db6aa-17a8-8137-8834-d0e2d9d968e6
---
# 005 - Combination Sum

## Summary
Find all combinations that sum to target; numbers can be reused.

## Pattern
Backtracking with reuse.

## Approach
Sort candidates, pick current index multiple times by not advancing index after choosing.

## Step-by-Step
1. If target == 0, record path.
2. For i from idx to end:
3. If candidate > target, break.
4. Choose candidate, recurse with same i (reuse).

## Example
Input: candidates=[2,3,6,7], target=7
Output: [[2,2,3],[7]]

## Code Skeleton (Java)
```java
List<List<Integer>> combinationSum(int[] cand, int target) {
    Arrays.sort(cand);
    List<List<Integer>> res = new ArrayList<>();
    backtrack(0, cand, target, new ArrayList<>(), res);
    return res;
}

void backtrack(int idx, int[] cand, int target, List<Integer> path, List<List<Integer>> res) {
    if (target == 0) { res.add(new ArrayList<>(path)); return; }
    for (int i = idx; i < cand.length; i++) {
        if (cand[i] > target) break;
        path.add(cand[i]);
        backtrack(i, cand, target - cand[i], path, res);
        path.remove(path.size() - 1);
    }
}
```

## Complexity
- Time: O(search space)
- Space: O(target)

## Diagram
```mermaid
flowchart TD
  A[target] --> B[Choose 2]
  B --> C[target-2]
  C --> D[Choose 2 or 3]
```
