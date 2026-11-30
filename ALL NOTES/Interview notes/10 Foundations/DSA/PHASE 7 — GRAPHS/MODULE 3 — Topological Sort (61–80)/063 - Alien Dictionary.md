---
notion_page_id: 3f5db6aa-17a8-81de-9c0c-e6ced89decc4
---
# 063 - Alien Dictionary

## Summary
Given sorted words, infer a valid character order (topological order).

## Core Idea
Build edges from first differing character between adjacent words. Topo sort.

## Java Skeleton (conceptual)
```java
// Build graph of characters, then Kahn's algorithm.
```

## Complexity
Time: `O(total letters)`
Space: `O(V+E)`

## Diagram
```mermaid
flowchart TD
  A[first diff] --> B[edge]
```
