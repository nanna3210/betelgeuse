---
notion_page_id: 3f5db6aa-17a8-81d6-a206-e439e08b543a
---
# 130 - Number of Good Paths

## Summary
Count number of good paths where max value on path equals endpoints.

## Core Idea
Sort nodes by value, union edges as values increase, count pairs per component.

## Java Skeleton (conceptual)
```java
// Union nodes in increasing order, count frequencies per component.
```

## Complexity
Time: `O((n+e) log n)`
Space: `O(n)`

## Diagram
```mermaid
flowchart TD
  A[increase value] --> B[union + count]
```
