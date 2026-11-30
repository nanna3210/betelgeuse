---
notion_page_id: 3f5db6aa-17a8-8127-923d-d4b9677fd87a
---
# 032 - Walls and Gates

## Summary
Fill each empty room with distance to nearest gate (0). Walls are -1.

## Core Idea
Multi-source BFS from all gates.

## Java Skeleton
```java
void wallsAndGates(int[][] rooms) {
    int m = rooms.length, n = rooms[0].length;
    Deque<int[]> q = new ArrayDeque<>();
    for (int r = 0; r < m; r++) for (int c = 0; c < n; c++) {
        if (rooms[r][c] == 0) q.add(new int[]{r,c});
    }
    int[][] dirs = {{1,0},{-1,0},{0,1},{0,-1}};
    while (!q.isEmpty()) {
        int[] cur = q.poll();
        for (int[] d : dirs) {
            int nr = cur[0]+d[0], nc = cur[1]+d[1];
            if (nr>=0 && nr<m && nc>=0 && nc<n && rooms[nr][nc] == Integer.MAX_VALUE) {
                rooms[nr][nc] = rooms[cur[0]][cur[1]] + 1;
                q.add(new int[]{nr,nc});
            }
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
  A[gates] --> B[BFS distances]
```
