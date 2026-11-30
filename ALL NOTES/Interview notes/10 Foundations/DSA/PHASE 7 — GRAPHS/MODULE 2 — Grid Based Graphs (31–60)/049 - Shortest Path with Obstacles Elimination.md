---
notion_page_id: 3f5db6aa-17a8-8166-8ce9-e5a3134bf3a9
---
# 049 - Shortest Path with Obstacles Elimination

## Summary
Grid with obstacles. You can eliminate up to K obstacles. Find shortest path.

## Core Idea
BFS with state (r, c, remainingK).

## Java Skeleton
```java
int shortestPath(int[][] grid, int k) {
    int m = grid.length, n = grid[0].length;
    boolean[][][] vis = new boolean[m][n][k+1];
    Deque<int[]> q = new ArrayDeque<>();
    q.add(new int[]{0,0,k});
    vis[0][0][k] = true;
    int steps = 0;
    int[][] dirs = {{1,0},{-1,0},{0,1},{0,-1}};
    while (!q.isEmpty()) {
        int size = q.size();
        for (int i = 0; i < size; i++) {
            int[] cur = q.poll();
            int r=cur[0], c=cur[1], rem=cur[2];
            if (r==m-1 && c==n-1) return steps;
            for (int[] d : dirs) {
                int nr=r+d[0], nc=c+d[1];
                if (nr<0||nr>=m||nc<0||nc>=n) continue;
                int nrem = rem - grid[nr][nc];
                if (nrem >= 0 && !vis[nr][nc][nrem]) {
                    vis[nr][nc][nrem] = true;
                    q.add(new int[]{nr,nc,nrem});
                }
            }
        }
        steps++;
    }
    return -1;
}
```

## Complexity
Time: `O(m*n*K)`
Space: `O(m*n*K)`

## Diagram
```mermaid
flowchart TD
  A[state r,c,k] --> B[BFS]
```
