---
notion_page_id: 3f5db6aa-17a8-818a-93ac-c2e23ac4eb8d
---
# 006 - Combination Sum II

## Summary
Find combinations that sum to target; each number can be used once and input may have duplicates.

## Pattern
Backtracking with duplicate-skip.

## Approach
Sort candidates. Move index forward after choosing; skip duplicates on same level.

## Step-by-Step
1. If target == 0, record path.
2. For i from idx to end:
3. Skip duplicates (i>idx && cand[i]==cand[i-1]).
4. Choose cand[i], recurse with i+1.

## Example
Input: [10,1,2,7,6,1,5], target=8
Output: [[1,1,6],[1,2,5],[1,7],[2,6]]

## Code Skeleton (Java)
```java
List<List<Integer>> combinationSum2(int[] cand, int target) {
    Arrays.sort(cand);
    List<List<Integer>> res = new ArrayList<>();
    backtrack(0, cand, target, new ArrayList<>(), res);
    return res;
}

void backtrack(int idx, int[] cand, int target, List<Integer> path, List<List<Integer>> res) {
    if (target == 0) { res.add(new ArrayList<>(path)); return; }
    for (int i = idx; i < cand.length; i++) {
        if (i > idx && cand[i] == cand[i - 1]) continue;
        if (cand[i] > target) break;
        path.add(cand[i]);
        backtrack(i + 1, cand, target - cand[i], path, res);
        path.remove(path.size() - 1);
    }
}
```

## Complexity
- Time: O(search space)
- Space: O(n)

## Diagram
```mermaid
flowchart TD
  A[target] --> B[Pick 1]
  A --> C[Pick 2]
  B --> D[Skip duplicate 1]
```
