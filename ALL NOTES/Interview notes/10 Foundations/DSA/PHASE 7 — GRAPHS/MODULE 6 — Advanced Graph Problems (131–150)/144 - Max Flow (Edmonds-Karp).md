---
notion_page_id: 3f5db6aa-17a8-81aa-9131-f83820e9cd3d
---
# 144 - Max Flow (Edmonds-Karp)

## Summary
Compute max flow in a directed graph.

## Core Idea
BFS for augmenting paths.

## Java Skeleton
```java
// Use BFS on residual graph, augment flow.
```

## Complexity
Time: `O(V * E^2)`
Space: `O(V+E)`

## Diagram
```mermaid
flowchart TD
  A[residual graph] --> B[augment]
```
