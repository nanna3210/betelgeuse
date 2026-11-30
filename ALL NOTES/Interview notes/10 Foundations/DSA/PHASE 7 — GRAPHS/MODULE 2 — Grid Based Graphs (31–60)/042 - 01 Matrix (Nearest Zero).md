---
notion_page_id: 3f5db6aa-17a8-81bd-854b-fb3592aa19a8
---
# 042 - 01 Matrix (Nearest Zero)

## Summary
For each cell, find distance to nearest 0.

## Core Idea
Multi-source BFS from all 0s.

## Java Skeleton
```java
int[][] updateMatrix(int[][] mat) {
    int m = mat.length, n = mat[0].length;
    int[][] dist = new int[m][n];
    for (int[] row : dist) Arrays.fill(row, -1);
    Deque<int[]> q = new ArrayDeque<>();
    for (int r = 0; r < m; r++) for (int c = 0; c < n; c++) {
        if (mat[r][c] == 0) { dist[r][c] = 0; q.add(new int[]{r,c}); }
    }
    int[][] dirs = {{1,0},{-1,0},{0,1},{0,-1}};
    while (!q.isEmpty()) {
        int[] cur = q.poll();
        for (int[] d : dirs) {
            int nr = cur[0]+d[0], nc = cur[1]+d[1];
            if (nr>=0 && nr<m && nc>=0 && nc<n && dist[nr][nc] == -1) {
                dist[nr][nc] = dist[cur[0]][cur[1]] + 1;
                q.add(new int[]{nr,nc});
            }
        }
    }
    return dist;
}
```

## Complexity
Time: `O(m*n)`
Space: `O(m*n)`

## Diagram
```mermaid
flowchart TD
  A[all zeros] --> B[BFS levels]
```
