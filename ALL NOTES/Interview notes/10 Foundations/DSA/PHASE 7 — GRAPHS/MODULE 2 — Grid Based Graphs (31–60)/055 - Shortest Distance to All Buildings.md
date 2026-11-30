---
notion_page_id: 3f5db6aa-17a8-8150-aecc-db5a9643f998
---
# 055 - Shortest Distance to All Buildings

## Summary
Given grid with buildings (1) and obstacles (2), find empty land with shortest total distance to all buildings.

## Core Idea
Run BFS from each building and accumulate distances. Track reachable counts.

## Java Skeleton
```java
int shortestDistance(int[][] grid) {
    int m = grid.length, n = grid[0].length;
    int[][] dist = new int[m][n];
    int[][] reach = new int[m][n];
    int buildings = 0;
    int[][] dirs = {{1,0},{-1,0},{0,1},{0,-1}};
    for (int r = 0; r < m; r++) for (int c = 0; c < n; c++) {
        if (grid[r][c] == 1) {
            buildings++;
            Deque<int[]> q = new ArrayDeque<>();
            boolean[][] vis = new boolean[m][n];
            q.add(new int[]{r,c});
            int d = 0;
            while (!q.isEmpty()) {
                int size = q.size();
                for (int i = 0; i < size; i++) {
                    int[] cur = q.poll();
                    int x=cur[0], y=cur[1];
                    if (grid[x][y] == 0) { dist[x][y] += d; reach[x][y]++; }
                    for (int[] dir : dirs) {
                        int nx=x+dir[0], ny=y+dir[1];
                        if (nx>=0&&nx<m&&ny>=0&&ny<n && !vis[nx][ny] && grid[nx][ny]!=2) {
                            vis[nx][ny]=true; q.add(new int[]{nx,ny});
                        }
                    }
                }
                d++;
            }
        }
    }
    int ans = Integer.MAX_VALUE;
    for (int r = 0; r < m; r++) for (int c = 0; c < n; c++) {
        if (grid[r][c] == 0 && reach[r][c] == buildings) ans = Math.min(ans, dist[r][c]);
    }
    return ans == Integer.MAX_VALUE ? -1 : ans;
}
```

## Complexity
Time: `O(B * m * n)`
Space: `O(m*n)`

## Diagram
```mermaid
flowchart TD
  A[BFS each building] --> B[sum distances]
```
