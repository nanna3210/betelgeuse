---
notion_page_id: 3f5db6aa-17a8-81f0-a5b5-c5b13c132b15
---
# 041 - Shortest Path in a Maze (Rolling Ball)

## Summary
Given a maze with walls, a ball rolls in a direction until it hits a wall. Find the shortest distance to destination.

## Core Idea
Dijkstra because edge weights vary by rolling distance.

## Java Skeleton
```java
int shortestDistance(int[][] maze, int[] start, int[] dest) {
    int m = maze.length, n = maze[0].length;
    int[][] dist = new int[m][n];
    for (int[] row : dist) Arrays.fill(row, Integer.MAX_VALUE);
    dist[start[0]][start[1]] = 0;
    PriorityQueue<int[]> pq = new PriorityQueue<>(Comparator.comparingInt(a -> a[0]));
    pq.add(new int[]{0, start[0], start[1]});
    int[][] dirs = {{1,0},{-1,0},{0,1},{0,-1}};
    while (!pq.isEmpty()) {
        int[] cur = pq.poll();
        int d = cur[0], r = cur[1], c = cur[2];
        if (d != dist[r][c]) continue;
        for (int[] dir : dirs) {
            int nr = r, nc = c, steps = 0;
            while (nr+dir[0] >= 0 && nr+dir[0] < m && nc+dir[1] >= 0 && nc+dir[1] < n && maze[nr+dir[0]][nc+dir[1]] == 0) {
                nr += dir[0]; nc += dir[1]; steps++;
            }
            if (dist[nr][nc] > d + steps) {
                dist[nr][nc] = d + steps;
                pq.add(new int[]{dist[nr][nc], nr, nc});
            }
        }
    }
    int res = dist[dest[0]][dest[1]];
    return res == Integer.MAX_VALUE ? -1 : res;
}
```

## Complexity
Time: `O(m*n log(m*n))`
Space: `O(m*n)`

## Diagram
```mermaid
flowchart TD
  A[roll until wall] --> B[Dijkstra relax]
```
