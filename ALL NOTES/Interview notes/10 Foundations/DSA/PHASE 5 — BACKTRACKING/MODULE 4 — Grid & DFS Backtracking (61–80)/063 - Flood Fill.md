---
notion_page_id: 3f5db6aa-17a8-81d5-80ed-fe322806a465
---
# 063 - Flood Fill

## Summary
Recolor a region connected to a starting cell.

## Pattern
DFS/BFS flood fill.

## Approach
DFS from start cell and recolor all matching cells.

## Step-by-Step
1. If start color is same as new, return.
2. DFS neighbors with same color.
3. Recolor.

## Example
Input: image, sr, sc, newColor
Output: recolored image

## Code Skeleton (Java)
```java
int[][] floodFill(int[][] image, int sr, int sc, int newColor) {
    int old = image[sr][sc];
    if (old == newColor) return image;
    dfs(image, sr, sc, old, newColor);
    return image;
}
```

## Complexity
- Time: O(m*n)
- Space: O(m*n)

## Diagram
```mermaid
flowchart TD
  A[start] --> B[DFS recolor]
```
