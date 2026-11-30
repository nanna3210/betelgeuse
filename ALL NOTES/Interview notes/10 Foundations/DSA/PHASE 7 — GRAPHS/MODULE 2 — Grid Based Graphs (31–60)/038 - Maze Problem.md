---
notion_page_id: 3f5db6aa-17a8-8195-8f1c-fe49ff6ca68c
---
# 038 - Maze Problem (Shortest Path)

## Summary
Find shortest path in a maze where you can roll until hitting a wall.

## Core Idea
Use Dijkstra (weighted by distance rolled). For unweighted, BFS works.

## Java Skeleton (conceptual)
```java
// Use Dijkstra with priority queue.
```

## Complexity
Time: `O(m*n log(m*n))`
Space: `O(m*n)`

## Diagram
```mermaid
flowchart TD
  A[cell] --> B[roll to wall]
```
