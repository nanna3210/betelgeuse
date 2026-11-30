---
notion_page_id: 3f5db6aa-17a8-81b3-916b-c3c79d6d1c3a
---
# 169 - Tree DP: Maximum Path Sum with Exactly K Nodes

## Summary
Find max path sum that uses exactly K nodes (path can go downward).

## DP State
`dp[node][k]` = max sum of downward path of length k starting at node.

## Transition
`dp[node][k] = node.val + max(dp[left][k-1], dp[right][k-1])`

## Java Skeleton (conceptual)
```java
// DFS returns array of size K+1 for each node
```

## Complexity
Time: `O(n*K)`
Space: `O(n*K)`

## Diagram
```mermaid
flowchart TD
  A[node] --> B[combine child dp for k-1]
```
