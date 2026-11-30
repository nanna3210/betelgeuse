---
notion_page_id: 3f5db6aa-17a8-8173-aad2-f34489939c8c
---
# 119 - Friend Circles

## Summary
Given adjacency matrix, count friend circles.

## Core Idea
Union-Find on connected pairs.

## Java Skeleton
```java
int findCircleNum(int[][] M) {
    int n = M.length;
    DSU dsu = new DSU(n);
    for (int i = 0; i < n; i++)
        for (int j = i+1; j < n; j++)
            if (M[i][j] == 1) dsu.union(i, j);
    return dsu.count;
}
```

## Complexity
Time: `O(n^2 α(n))`
Space: `O(n)`

## Diagram
```mermaid
flowchart TD
  A[union friends] --> B[count]
```
