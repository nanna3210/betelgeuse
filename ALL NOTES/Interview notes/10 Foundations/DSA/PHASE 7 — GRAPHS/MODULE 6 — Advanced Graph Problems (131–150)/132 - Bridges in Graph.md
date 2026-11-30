---
notion_page_id: 3f5db6aa-17a8-8161-aa3b-f5fe993c09fb
---
# 132 - Bridges in Graph

## Summary
Find all bridges (edges whose removal increases components).

## Core Idea
Tarjan DFS with discovery/low times.

## Java Skeleton
```java
// Use disc/low. Edge (u,v) is bridge if low[v] > disc[u].
```

## Complexity
Time: `O(V + E)`
Space: `O(V + E)`

## Diagram
```mermaid
flowchart TD
  A[DFS] --> B[low > disc]
```
