---
notion_page_id: 3f5db6aa-17a8-810e-9df8-c43fb999218c
---
# 074 - Fill Regions (Backtracking)

## Summary
Fill all connected regions starting from a cell.

## Pattern
DFS flood fill.

## Approach
DFS from start and recolor.

## Step-by-Step
1. If cell matches target, recolor.
2. DFS neighbors.

## Example
Input: grid
Output: filled region

## Code Skeleton (Java)
```java
void fill(int[][] grid, int r, int c, int target, int color) {
    if (!valid(r,c) || grid[r][c] != target) return;
    grid[r][c] = color;
    // dfs 4 dirs
}
```

## Complexity
- Time: O(m*n)
- Space: O(m*n)

## Diagram
```mermaid
flowchart TD
  A[start] --> B[fill]
```
