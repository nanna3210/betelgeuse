---
notion_page_id: 3f5db6aa-17a8-816a-9814-f6c5602fa60a
---
# 128 - Number of Operations to Make Network Connected

## Summary
Given edges, find minimum operations to connect all nodes.

## Core Idea
If edges < n-1, impossible. Otherwise components-1.

## Java Skeleton
```java
int makeConnected(int n, int[][] connections) {
    if (connections.length < n-1) return -1;
    DSU dsu = new DSU(n);
    for (int[] e : connections) dsu.union(e[0], e[1]);
    return dsu.count - 1;
}
```

## Complexity
Time: `O(n α(n))`
Space: `O(n)`

## Diagram
```mermaid
flowchart TD
  A[edges >= n-1] --> B[components-1]
```
