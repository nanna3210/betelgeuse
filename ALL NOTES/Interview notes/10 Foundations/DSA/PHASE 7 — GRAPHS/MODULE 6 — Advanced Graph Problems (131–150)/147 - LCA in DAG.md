---
notion_page_id: 3f5db6aa-17a8-813f-a283-fe74e3b4f542
---
# 147 - Lowest Common Ancestor in DAG (Advanced)

## Summary
Find LCA in a DAG (not tree).

## Core Idea
Compute ancestors sets for both nodes, take intersection with maximum depth/topo order.

## Java Skeleton (conceptual)
```java
// Precompute ancestors using DP or bitsets.
```

## Complexity
Depends on approach; bitset O(V^2/word).

## Diagram
```mermaid
flowchart TD
  A[ancestor sets] --> B[intersection]
```
