---
notion_page_id: 3f5db6aa-17a8-816d-ab0f-f8258de3f35e
---
# 013 - Combination Length K

## Summary
Generate all combinations of length k from 1..n.

## Pattern
Backtracking (choose next index).

## Approach
Use a loop from current start to n, add candidate, recurse.

## Step-by-Step
1. If path size == k, record.
2. For i from start..n: add i, recurse with i+1.

## Example
Input: n=4, k=2
Output: [[1,2],[1,3],[1,4],[2,3],[2,4],[3,4]]

## Code Skeleton (Java)
```java
List<List<Integer>> combine(int n, int k) {
    List<List<Integer>> res = new ArrayList<>();
    backtrack(1, n, k, new ArrayList<>(), res);
    return res;
}

void backtrack(int start, int n, int k, List<Integer> path, List<List<Integer>> res) {
    if (path.size() == k) { res.add(new ArrayList<>(path)); return; }
    for (int i = start; i <= n; i++) {
        path.add(i);
        backtrack(i + 1, n, k, path, res);
        path.remove(path.size() - 1);
    }
}
```

## Complexity
- Time: O(C(n,k))
- Space: O(k)

## Diagram
```mermaid
flowchart TD
  A[start] --> B[Pick i]
  B --> C[Recurse]
```
