---
notion_page_id: 3f5db6aa-17a8-815f-89f6-c75dbf3ad25d
---
# 111 - Number of Provinces

## Summary
Count connected components in an adjacency matrix using Union-Find.

## Core Idea
Union i and j if connected. Count distinct parents.

## Java Skeleton
```java
int findCircleNum(int[][] isConnected) {
    int n = isConnected.length;
    DSU dsu = new DSU(n);
    for (int i = 0; i < n; i++) {
        for (int j = i+1; j < n; j++) {
            if (isConnected[i][j] == 1) dsu.union(i, j);
        }
    }
    return dsu.count;
}
```

## Complexity
Time: `O(n^2 α(n))`
Space: `O(n)`

## Diagram
```mermaid
flowchart TD
  A[union connected] --> B[count parents]
```
