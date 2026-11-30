---
notion_page_id: 3f5db6aa-17a8-81f6-ab73-e95dbca0085a
---
# 014 - Combinations (n choose k)

## Summary
Generate all k-combinations from n numbers.

## Pattern
Backtracking.

## Approach
Same as combination length k; prune if remaining < needed.

## Step-by-Step
1. If path size == k, record.
2. Loop i from start..n, choose i, recurse.

## Example
Input: n=3, k=2
Output: [[1,2],[1,3],[2,3]]

## Code Skeleton (Java)
```java
void combine(int start, int n, int k, List<Integer> path, List<List<Integer>> res) {
    if (path.size() == k) { res.add(new ArrayList<>(path)); return; }
    for (int i = start; i <= n; i++) {
        path.add(i);
        combine(i + 1, n, k, path, res);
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
  A[start] --> B[Pick]
  B --> C[Next]
```
