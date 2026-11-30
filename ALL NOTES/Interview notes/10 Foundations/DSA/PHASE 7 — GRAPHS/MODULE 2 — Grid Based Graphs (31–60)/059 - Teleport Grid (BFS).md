---
notion_page_id: 3f5db6aa-17a8-8121-9f8a-e2ac76a463b4
---
# 059 - Minimum Steps to Reach End (Teleport Grid)

## Summary
Grid with teleport groups. Moving to any cell in the same group costs 1 step.

## Core Idea
BFS with teleport adjacency (compress groups to avoid O(n^2)).

## Java Skeleton (conceptual)
```java
// Pre-map group -> list of cells. On first visit, enqueue all cells in same group.
```

## Complexity
Time: `O(m*n)`
Space: `O(m*n)`

## Diagram
```mermaid
flowchart TD
  A[cell] --> B[teleport group]
```
