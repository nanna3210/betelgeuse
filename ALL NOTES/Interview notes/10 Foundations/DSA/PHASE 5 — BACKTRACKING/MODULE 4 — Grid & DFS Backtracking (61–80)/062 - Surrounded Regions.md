---
notion_page_id: 3f5db6aa-17a8-8148-842f-c05ef0673936
---
# 062 - Surrounded Regions

## Summary
Capture all regions of 'O' surrounded by 'X'.

## Pattern
DFS from borders.

## Approach
Mark border-connected O's as safe, flip the rest.

## Step-by-Step
1. DFS from all border O's.
2. Mark safe O's.
3. Flip remaining O to X.

## Example
Input: board
Output: captured board

## Code Skeleton (Java)
```java
void solve(char[][] board) {
    // mark border-connected
    // flip remaining
}
```

## Complexity
- Time: O(m*n)
- Space: O(m*n)

## Diagram
```mermaid
flowchart TD
  A[Border O] --> B[Mark safe]
```
