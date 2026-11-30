---
notion_page_id: 3f5db6aa-17a8-8109-a449-e003541675aa
---
# 148 - Eulerian Circuit in Directed Graph

## Summary
Check and construct Eulerian circuit (use each edge exactly once).

## Core Idea
All vertices with nonzero degree must be in one component and indeg=outdeg.
Use Hierholzer.

## Java Skeleton
```java
// Verify degree, then Hierholzer traversal.
```

## Complexity
Time: `O(V + E)`
Space: `O(V + E)`

## Diagram
```mermaid
flowchart TD
  A[degree check] --> B[Hierholzer]
```
