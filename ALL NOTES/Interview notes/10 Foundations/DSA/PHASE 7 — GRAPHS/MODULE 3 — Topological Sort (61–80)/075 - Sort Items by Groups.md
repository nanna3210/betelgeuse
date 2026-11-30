---
notion_page_id: 3f5db6aa-17a8-8141-b729-e88dcaa9553c
---
# 075 - Sort Items by Groups (Topological)

## Summary
Given items with group constraints and dependencies, return a valid order.

## Core Idea
Topological sort on group graph and item graph separately, then combine.

## Java Skeleton (conceptual)
```java
// Build group graph and item graph. Topo sort groups, then topo sort items within groups.
```

## Complexity
Time: `O(V + E)`
Space: `O(V + E)`

## Diagram
```mermaid
flowchart TD
  A[group topo] --> B[item topo within]
```
