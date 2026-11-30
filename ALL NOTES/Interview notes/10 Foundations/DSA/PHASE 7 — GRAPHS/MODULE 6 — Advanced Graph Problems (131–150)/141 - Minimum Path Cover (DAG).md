---
notion_page_id: 3f5db6aa-17a8-8156-b39b-e026a59bf9da
---
# 141 - Minimum Path Cover in DAG (Advanced)

## Summary
Find the minimum number of vertex-disjoint paths to cover all nodes in a DAG.

## Core Idea
Reduce to maximum bipartite matching. Answer = n - maxMatching.

## Java Skeleton (conceptual)
```java
// Build bipartite graph from DAG edges, run max matching.
```

## Complexity
Time: `O(V * E)` with simple matching
Space: `O(V+E)`

## Diagram
```mermaid
flowchart TD
  A[DAG] --> B[bipartite matching]
```
