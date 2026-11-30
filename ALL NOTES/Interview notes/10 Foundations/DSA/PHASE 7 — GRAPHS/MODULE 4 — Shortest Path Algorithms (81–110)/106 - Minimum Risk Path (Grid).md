---
notion_page_id: 3f5db6aa-17a8-814a-bc8a-c15dd5e2fd9e
---
# 106 - Minimum Risk Path (Grid)

## Summary
Find path minimizing total risk (grid weights).

## Core Idea
Dijkstra on grid.

## Java Skeleton
```java
// Same as Dijkstra grid, use weights as risk.
```

## Complexity
Time: `O(m*n log(m*n))`
Space: `O(m*n)`

## Diagram
```mermaid
flowchart TD
  A[grid weights] --> B[Dijkstra]
```
