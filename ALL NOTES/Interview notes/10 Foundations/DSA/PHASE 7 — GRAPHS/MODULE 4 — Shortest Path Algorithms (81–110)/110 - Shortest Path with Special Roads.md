---
notion_page_id: 3f5db6aa-17a8-81fa-83e9-c330e049b3ac
---
# 110 - Shortest Path with Special Roads

## Summary
You can use special roads with given costs. Find minimum cost from start to target.

## Core Idea
Graph nodes = start, target, endpoints of special roads. Run Dijkstra.

## Java Skeleton (conceptual)
```java
// Build graph of important points, add edges with Manhattan cost, plus special roads.
```

## Complexity
Time: `O(P^2 log P)`
Space: `O(P^2)`

## Diagram
```mermaid
flowchart TD
  A[special endpoints] --> B[Dijkstra]
```
