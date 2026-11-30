---
notion_page_id: 3f5db6aa-17a8-81de-907f-d42ef38939e5
---
# 135 - Eulerian Path

## Summary
Check or construct an Eulerian path/trail in a graph.

## Core Idea
Use degree conditions + Hierholzer’s algorithm.

## Java Skeleton
```java
// Verify degrees, then use Hierholzer to build path.
```

## Complexity
Time: `O(V + E)`
Space: `O(V + E)`

## Diagram
```mermaid
flowchart TD
  A[degree check] --> B[Hierholzer]
```
