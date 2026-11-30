---
notion_page_id: 3f5db6aa-17a8-8149-a217-e230b80c78e1
---
# 052 - Flood Fill with Multiple Colors

## Summary
Flood fill but only along cells whose colors are in a given set.

## Core Idea
BFS/DFS with allowed colors set.

## Java Skeleton
```java
void multiColorFill(int[][] grid, int sr, int sc, Set<Integer> allowed, int newColor) {
    int m = grid.length, n = grid[0].length;
    if (!allowed.contains(grid[sr][sc])) return;
    Deque<int[]> q = new ArrayDeque<>();
    q.add(new int[]{sr, sc});
    int[][] dirs = {{1,0},{-1,0},{0,1},{0,-1}};
    while (!q.isEmpty()) {
        int[] cur = q.poll();
        int r = cur[0], c = cur[1];
        if (!allowed.contains(grid[r][c]) || grid[r][c] == newColor) continue;
        grid[r][c] = newColor;
        for (int[] d : dirs) {
            int nr=r+d[0], nc=c+d[1];
            if (nr>=0&&nr<m&&nc>=0&&nc<n) q.add(new int[]{nr,nc});
        }
    }
}
```

## Complexity
Time: `O(m*n)`
Space: `O(m*n)`

## Diagram
```mermaid
flowchart TD
  A[allowed colors] --> B[flood]
```
