---
notion_page_id: 3f5db6aa-17a8-81b2-97c8-e6c04c542576
---
# 091 - A* Search (Grid Shortest Path)

## Summary
Find shortest path in a grid using A* (Dijkstra + heuristic).

## Core Idea
Priority by `g + h`, where `g` is cost so far and `h` is heuristic (Manhattan).

## Java Skeleton (conceptual)
```java
// Use priority queue with key = g + h.
```

## Complexity
Time: `O(m*n log(m*n))`
Space: `O(m*n)`

## Diagram
```mermaid
flowchart TD
  A[node] --> B[g + h priority]
```
