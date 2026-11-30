---
notion_page_id: 3f5db6aa-17a8-8179-8695-f0c8bc2d5f60
---
# 048 - Shortest Path to Collect All Keys

## Summary
Grid with keys and locks. Find shortest steps to collect all keys.

## Core Idea
BFS with state (r, c, keysMask).

## Java Skeleton
```java
int shortestPathAllKeys(String[] grid) {
    int m = grid.length, n = grid[0].length();
    int keys = 0, sr=0, sc=0;
    for (int r = 0; r < m; r++) for (int c = 0; c < n; c++) {
        char ch = grid[r].charAt(c);
        if (ch == '@') { sr=r; sc=c; }
        if (ch >= 'a' && ch <= 'f') keys = Math.max(keys, ch - 'a' + 1);
    }
    int allMask = (1<<keys) - 1;
    boolean[][][] vis = new boolean[m][n][1<<keys];
    Deque<int[]> q = new ArrayDeque<>();
    q.add(new int[]{sr, sc, 0});
    vis[sr][sc][0] = true;
    int steps = 0;
    int[][] dirs = {{1,0},{-1,0},{0,1},{0,-1}};
    while (!q.isEmpty()) {
        int size = q.size();
        for (int i = 0; i < size; i++) {
            int[] cur = q.poll();
            int r=cur[0], c=cur[1], mask=cur[2];
            if (mask == allMask) return steps;
            for (int[] d : dirs) {
                int nr=r+d[0], nc=c+d[1];
                if (nr<0||nr>=m||nc<0||nc>=n) continue;
                char ch = grid[nr].charAt(nc);
                if (ch == '#') continue;
                int nmask = mask;
                if (ch >= 'a' && ch <= 'f') nmask |= 1<<(ch-'a');
                if (ch >= 'A' && ch <= 'F' && ((mask>>(ch-'A'))&1)==0) continue;
                if (!vis[nr][nc][nmask]) {
                    vis[nr][nc][nmask] = true;
                    q.add(new int[]{nr,nc,nmask});
                }
            }
        }
        steps++;
    }
    return -1;
}
```

## Complexity
Time: `O(m*n*2^k)`
Space: `O(m*n*2^k)`

## Diagram
```mermaid
flowchart TD
  A[state r,c,mask] --> B[BFS]
```
