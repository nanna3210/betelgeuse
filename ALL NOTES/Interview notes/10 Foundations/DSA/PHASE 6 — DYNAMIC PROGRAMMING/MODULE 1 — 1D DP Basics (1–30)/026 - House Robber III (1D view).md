---
notion_page_id: 3f5db6aa-17a8-8185-8fe2-eacc16f3f1c6
---
# 026 - House Robber III (1D view)

## Summary
Variant of house robber with tree reduced to arrays (conceptual).

## Pattern
DP with include/exclude.

## Approach
Use two states: take vs skip.

## Step-by-Step
1. For each node, compute take/skip.
2. Answer = max(take, skip).

## Example
Input: tree/array
Output: max sum

## Code Skeleton (Java)
```java
int[] dfs(TreeNode node) {
    // return [take, skip]
    return new int[2];
}
```

## Complexity
- Time: O(n)
- Space: O(h)

## Diagram
```mermaid
flowchart LR
  A[node] --> B[take/skip]
```
