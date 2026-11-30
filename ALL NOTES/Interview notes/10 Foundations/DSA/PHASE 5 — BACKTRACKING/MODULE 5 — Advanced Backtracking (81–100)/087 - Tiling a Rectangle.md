---
notion_page_id: 3f5db6aa-17a8-819f-b146-d90d10fa2b98
---
# 087 - Tiling a Rectangle

## Summary
Find minimum number of squares to tile a rectangle.

## Pattern
Backtracking with pruning.

## Approach
Place largest possible square first, backtrack.

## Step-by-Step
1. Find first empty cell.
2. Try squares of possible sizes.
3. Recurse and track min.

## Example
Input: n=2, m=3
Output: 3

## Code Skeleton (Java)
```java
int tilingRectangle(int n, int m) {
    // backtracking
    return 0;
}
```

## Complexity
- Time: Exponential
- Space: O(n*m)

## Diagram
```mermaid
flowchart TD
  A[empty cell] --> B[place square]
```
