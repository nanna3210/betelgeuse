---
notion_page_id: 3f5db6aa-17a8-81dc-99c2-f5702c629eec
---
# 137 - Critical Connections

## Summary
Find all critical connections (bridges) in a network.

## Core Idea
Same as bridges using Tarjan.

## Java Skeleton
```java
// Tarjan bridge-finding.
```

## Complexity
Time: `O(V + E)`
Space: `O(V + E)`

## Diagram
```mermaid
flowchart TD
  A[DFS low-link] --> B[bridge]
```
