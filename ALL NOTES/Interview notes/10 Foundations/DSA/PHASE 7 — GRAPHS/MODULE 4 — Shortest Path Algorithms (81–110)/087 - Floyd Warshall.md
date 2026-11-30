---
notion_page_id: 3f5db6aa-17a8-812e-9440-f7807bffd9cf
---
# 087 - Floyd Warshall

## Summary
All-pairs shortest paths.

## Core Idea
DP over intermediate nodes: `dist[i][j] = min(dist[i][j], dist[i][k]+dist[k][j])`.

## Java Skeleton
```java
void floydWarshall(int[][] dist) {
    int n = dist.length;
    for (int k = 0; k < n; k++)
        for (int i = 0; i < n; i++)
            for (int j = 0; j < n; j++)
                if (dist[i][k] + dist[k][j] < dist[i][j])
                    dist[i][j] = dist[i][k] + dist[k][j];
}
```

## Complexity
Time: `O(n^3)`
Space: `O(n^2)`

## Diagram
```mermaid
flowchart TD
  A[intermediate k] --> B[update dist]
```
