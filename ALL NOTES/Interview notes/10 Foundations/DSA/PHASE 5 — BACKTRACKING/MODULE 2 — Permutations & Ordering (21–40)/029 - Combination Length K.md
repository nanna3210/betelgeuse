---
notion_page_id: 3f5db6aa-17a8-81fd-9edc-ebc326e07fc4
---
# 029 - Combination Length K

## Summary
Generate all combinations of length k from a set.

## Pattern
Backtracking.

## Approach
Pick elements in increasing order, recurse with next start.

## Step-by-Step
1. If path size == k, record.
2. Loop i from start..n: pick i and recurse.

## Example
Input: n=4, k=3
Output: [[1,2,3],[1,2,4],[1,3,4],[2,3,4]]

## Code Skeleton (Java)
```java
void combineK(int start, int n, int k, List<Integer> path, List<List<Integer>> res) {
    if (path.size() == k) { res.add(new ArrayList<>(path)); return; }
    for (int i = start; i <= n; i++) {
        path.add(i);
        combineK(i + 1, n, k, path, res);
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
  A[start] --> B[pick i]
```
