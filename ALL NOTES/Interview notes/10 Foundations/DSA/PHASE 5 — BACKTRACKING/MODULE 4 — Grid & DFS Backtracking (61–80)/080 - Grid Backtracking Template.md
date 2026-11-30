---
notion_page_id: 3f5db6aa-17a8-81e0-b351-feb563c2cb9a
---
# 080 - Grid Backtracking Template

## Summary
Reusable template for grid backtracking problems.

## Pattern
DFS with visited and backtrack.

## Approach
Check bounds, mark visited, recurse, unmark.

## Step-by-Step
1. Validate cell.
2. Mark visited.
3. Recurse neighbors.
4. Unmark visited.

## Example
Input: grid
Output: depends

## Code Skeleton (Java)
```java
void dfs(int r, int c) {
    if (!valid(r,c) || visited[r][c]) return;
    visited[r][c] = true;
    // do work
    for (int[] d : dirs) dfs(r+d[0], c+d[1]);
    visited[r][c] = false;
}
```

## Complexity
- Time: O(m*n)
- Space: O(m*n)

## Diagram
```mermaid
flowchart TD
  A[valid?] --> B[visit]
  B --> C[recurse]
```
