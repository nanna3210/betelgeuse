---
notion_page_id: 3f5db6aa-17a8-814e-889d-ee19aafd52ec
---
# 046 - Shortest Path to Exit in Maze

## Summary
Given maze with entrance, find shortest path to any exit (boundary cell).

## Core Idea
BFS from entrance; first time reaching boundary is answer.

## Java Skeleton
```java
int nearestExit(char[][] maze, int[] ent) {
    int m = maze.length, n = maze[0].length;
    int[][] dirs = {{1,0},{-1,0},{0,1},{0,-1}};
    Deque<int[]> q = new ArrayDeque<>();
    q.add(ent);
    boolean[][] vis = new boolean[m][n];
    vis[ent[0]][ent[1]] = true;
    int steps = 0;
    while (!q.isEmpty()) {
        int size = q.size();
        for (int i = 0; i < size; i++) {
            int[] cur = q.poll();
            int r = cur[0], c = cur[1];
            if ((r==0||c==0||r==m-1||c==n-1) && (r!=ent[0]||c!=ent[1])) return steps;
            for (int[] d : dirs) {
                int nr=r+d[0], nc=c+d[1];
                if (nr>=0&&nr<m&&nc>=0&&nc<n && maze[nr][nc]=='.' && !vis[nr][nc]) {
                    vis[nr][nc]=true; q.add(new int[]{nr,nc});
                }
            }
        }
        steps++;
    }
    return -1;
}
```

## Complexity
Time: `O(m*n)`
Space: `O(m*n)`

## Diagram
```mermaid
flowchart TD
  A[BFS] --> B[first boundary]
```
