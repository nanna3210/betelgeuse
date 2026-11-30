---
notion_page_id: 3f5db6aa-17a8-8132-9cb5-ec6e565b192d
---
# 045 - Minimum Steps to Reach Target (Knight)

## Summary
Given a chessboard, find minimum knight moves from source to target.

## Core Idea
BFS on grid using knight moves.

## Java Skeleton
```java
int minKnightMoves(int n, int[] start, int[] target) {
    int[][] dirs = {{2,1},{1,2},{-1,2},{-2,1},{-2,-1},{-1,-2},{1,-2},{2,-1}};
    boolean[][] vis = new boolean[n][n];
    Deque<int[]> q = new ArrayDeque<>();
    q.add(new int[]{start[0], start[1]});
    vis[start[0]][start[1]] = true;
    int steps = 0;
    while (!q.isEmpty()) {
        int size = q.size();
        for (int i = 0; i < size; i++) {
            int[] cur = q.poll();
            if (cur[0] == target[0] && cur[1] == target[1]) return steps;
            for (int[] d : dirs) {
                int nr = cur[0]+d[0], nc = cur[1]+d[1];
                if (nr>=0 && nr<n && nc>=0 && nc<n && !vis[nr][nc]) {
                    vis[nr][nc] = true;
                    q.add(new int[]{nr,nc});
                }
            }
        }
        steps++;
    }
    return -1;
}
```

## Complexity
Time: `O(n^2)`
Space: `O(n^2)`

## Diagram
```mermaid
flowchart TD
  A[start] --> B[BFS knight moves]
```
