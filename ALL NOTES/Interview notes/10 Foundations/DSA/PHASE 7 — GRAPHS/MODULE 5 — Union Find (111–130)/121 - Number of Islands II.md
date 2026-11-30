---
notion_page_id: 3f5db6aa-17a8-81f6-bbab-f8adcdddb82f
---
# 121 - Number of Islands II (Dynamic Connectivity)

## Summary
Given a sequence of land additions, return number of islands after each add.

## Core Idea
Union-Find on dynamic grid cells.

## Java Skeleton
```java
List<Integer> numIslands2(int m, int n, int[][] positions) {
    DSU dsu = new DSU(m*n);
    boolean[] land = new boolean[m*n];
    List<Integer> res = new ArrayList<>();
    int count = 0;
    int[][] dirs = {{1,0},{-1,0},{0,1},{0,-1}};
    for (int[] p : positions) {
        int r = p[0], c = p[1];
        int id = r*n + c;
        if (land[id]) { res.add(count); continue; }
        land[id] = true; count++;
        for (int[] d : dirs) {
            int nr=r+d[0], nc=c+d[1];
            if (nr>=0&&nr<m&&nc>=0&&nc<n && land[nr*n+nc]) {
                if (dsu.union(id, nr*n+nc)) count--;
            }
        }
        res.add(count);
    }
    return res;
}
```

## Complexity
Time: `O(k α(n))`
Space: `O(m*n)`

## Diagram
```mermaid
flowchart TD
  A[add land] --> B[union neighbors]
```
