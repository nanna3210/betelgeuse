---
notion_page_id: 3f5db6aa-17a8-8111-b6af-c089a52abc38
---
# 056 - Restore Array (Backtracking)

## Summary
Restore a permutation from given constraints (generic backtracking).

## Pattern
Backtracking with constraints.

## Approach
Try placing numbers that satisfy constraints, recurse.

## Step-by-Step
1. If placed all, record.
2. Try candidates that satisfy rule.
3. Place, recurse, backtrack.

## Example
Input: constraints
Output: valid array

## Code Skeleton (Java)
```java
void restore(int idx, int n, boolean[] used, List<Integer> path, List<List<Integer>> res) {
    if (idx == n) { res.add(new ArrayList<>(path)); return; }
    for (int x = 1; x <= n; x++) {
        if (!used[x] && valid(path, x)) {
            used[x] = true;
            path.add(x);
            restore(idx + 1, n, used, path, res);
            path.remove(path.size()-1);
            used[x] = false;
        }
    }
}
```

## Complexity
- Time: Exponential
- Space: O(n)

## Diagram
```mermaid
flowchart TD
  A[try candidate] --> B[validate]
```
