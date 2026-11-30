---
notion_page_id: 3f5db6aa-17a8-814d-85f7-e52557de8369
---
# 133 - Articulation Points

## Summary
Find all articulation points (cut vertices).

## Core Idea
Tarjan DFS with low-link; root with >1 child is articulation.

## Java Skeleton
```java
// Similar to bridges; track articulation condition.
```

## Complexity
Time: `O(V + E)`
Space: `O(V + E)`

## Diagram
```mermaid
flowchart TD
  A[DFS] --> B[articulation rule]
```
