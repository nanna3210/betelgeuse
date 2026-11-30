---
notion_page_id: 3f5db6aa-17a8-8171-98af-f7cab7cfc294
---
# 123 - Regions Cut By Slashes

## Summary
Grid of '/', '\\' divides squares into regions. Count regions.

## Core Idea
Expand each cell into 3x3, then count islands with BFS/DSU.

## Java Skeleton
```java
int regionsBySlashes(String[] grid) {
    int n = grid.length;
    int N = n*3;
    int[][] mat = new int[N][N];
    for (int r=0;r<n;r++) {
        for (int c=0;c<n;c++) {
            char ch = grid[r].charAt(c);
            if (ch == '/') {
                mat[r*3][c*3+2] = 1;
                mat[r*3+1][c*3+1] = 1;
                mat[r*3+2][c*3] = 1;
            } else if (ch == '\\') {
                mat[r*3][c*3] = 1;
                mat[r*3+1][c*3+1] = 1;
                mat[r*3+2][c*3+2] = 1;
            }
        }
    }
    int count = 0;
    for (int r=0;r<N;r++) for (int c=0;c<N;c++) {
        if (mat[r][c] == 0) { count++; dfs(mat, r, c); }
    }
    return count;
}
```

## Complexity
Time: `O(n^2)`
Space: `O(n^2)`

## Diagram
```mermaid
flowchart TD
  A[expand 3x3] --> B[count regions]
```
