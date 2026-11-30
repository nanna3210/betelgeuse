---
notion_page_id: 3f5db6aa-17a8-81d6-a8ef-c36ec4a18735
---
# 146 - Min Cost Max Flow

## Summary
Compute max flow with minimum total cost.

## Core Idea
Use successive shortest augmenting path (SPFA or Dijkstra with potentials).

## Java Skeleton (conceptual)
```java
// Use residual graph with costs and potentials.
```

## Complexity
Time: `O(F * E log V)`
Space: `O(V+E)`

## Diagram
```mermaid
flowchart TD
  A[shortest augmenting path] --> B[augment]
```
