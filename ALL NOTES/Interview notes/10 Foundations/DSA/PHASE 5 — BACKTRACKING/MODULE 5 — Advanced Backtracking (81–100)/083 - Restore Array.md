---
notion_page_id: 3f5db6aa-17a8-81a0-a9bf-dda5c763dc0c
---
# 083 - Restore Array

## Summary
Restore a permutation based on a pattern string.

## Pattern
Backtracking with constraints.

## Approach
Try numbers 1..n that satisfy the pattern at each step.

## Step-by-Step
1. If length==n, record.
2. Choose next number that satisfies I/D pattern.

## Example
Input: "ID"
Output: [1,3,2] etc.

## Code Skeleton (Java)
```java
void restoreFromPattern(String pattern) {
    // backtracking using pattern constraints
}
```

## Complexity
- Time: O(n!)
- Space: O(n)

## Diagram
```mermaid
flowchart TD
  A[pattern] --> B[choose number]
```
