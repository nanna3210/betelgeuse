---
notion_page_id: 3f5db6aa-17a8-8132-9955-f3f1e509d64a
---
# 019 - Combination Sum III

## Summary
Find combinations of k numbers (1–9) that sum to n.

## Pattern
Backtracking with constraints.

## Approach
Choose numbers from 1..9 without reuse, track count and sum.

## Step-by-Step
1. If k==0 and sum==target, record.
2. For i from start..9: choose i, recurse with k-1.

## Example
Input: k=3, n=7
Output: [[1,2,4]]

## Code Skeleton (Java)
```java
List<List<Integer>> combinationSum3(int k, int n) {
    List<List<Integer>> res = new ArrayList<>();
    backtrack(1, k, n, new ArrayList<>(), res);
    return res;
}

void backtrack(int start, int k, int target, List<Integer> path, List<List<Integer>> res) {
    if (k == 0 && target == 0) { res.add(new ArrayList<>(path)); return; }
    if (k == 0 || target < 0) return;
    for (int i = start; i <= 9; i++) {
        path.add(i);
        backtrack(i + 1, k - 1, target - i, path, res);
        path.remove(path.size() - 1);
    }
}
```

## Complexity
- Time: O(C(9,k))
- Space: O(k)

## Diagram
```mermaid
flowchart TD
  A[start] --> B[Pick i]
  B --> C[Recurse]
```
