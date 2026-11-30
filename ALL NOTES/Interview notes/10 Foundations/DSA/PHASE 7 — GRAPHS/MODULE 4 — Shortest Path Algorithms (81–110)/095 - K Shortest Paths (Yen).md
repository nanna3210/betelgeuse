---
notion_page_id: 3f5db6aa-17a8-811b-9dce-fd543b7df257
---
# 095 - K Shortest Paths (Yen's Algorithm)

## Summary
Find K shortest paths between two nodes.

## Core Idea
Use Yen's algorithm (Dijkstra as subroutine).

## Java Skeleton (conceptual)
```java
// Compute shortest path, then generate deviations to find K paths.
```

## Complexity
Time: `O(K * (E log V))`
Space: `O(K*V)`

## Diagram
```mermaid
flowchart TD
  A[shortest path] --> B[deviations]
```
