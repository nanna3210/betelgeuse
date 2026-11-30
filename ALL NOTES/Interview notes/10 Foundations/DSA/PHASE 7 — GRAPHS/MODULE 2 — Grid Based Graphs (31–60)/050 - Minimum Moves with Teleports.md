---
notion_page_id: 3f5db6aa-17a8-8149-86ea-e930f910ef20
---
# 050 - Minimum Moves to Reach Target with Teleports

## Summary
Grid with portals/teleports. Find shortest path where stepping on a portal moves you instantly.

## Core Idea
BFS with adjacency augmented by teleport mapping.

## Java Skeleton (conceptual)
```java
// Build map from portal to target cell, BFS as usual but add teleport edges.
```

## Complexity
Time: `O(m*n)`
Space: `O(m*n)`

## Diagram
```mermaid
flowchart TD
  A[cell] --> B[teleport edge]
```
