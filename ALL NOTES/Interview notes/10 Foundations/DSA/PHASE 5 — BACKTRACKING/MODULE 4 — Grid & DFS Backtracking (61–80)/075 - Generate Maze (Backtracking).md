---
notion_page_id: 3f5db6aa-17a8-81b5-87ef-c9b219539d1e
---
# 075 - Generate Maze (Backtracking)

## Summary
Generate a maze using DFS backtracking.

## Pattern
Recursive backtracking on grid.

## Approach
Carve passages by visiting neighbors randomly.

## Step-by-Step
1. Start at a cell.
2. Randomly choose unvisited neighbor.
3. Carve passage and recurse.

## Example
Input: grid size
Output: maze grid

## Code Skeleton (Java)
```java
void generateMaze(int r, int c, boolean[][] visited) {
    visited[r][c] = true;
    // shuffle directions and recurse
}
```

## Complexity
- Time: O(m*n)
- Space: O(m*n)

## Diagram
```mermaid
flowchart TD
  A[cell] --> B[choose neighbor]
```
