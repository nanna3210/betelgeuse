---
notion_page_id: 3f5db6aa-17a8-8130-96ca-d00a3112122c
---
# 097 - Split String Into Descending Values

## Summary
Check if string can be split into descending consecutive values.

## Pattern
Backtracking with numeric check.

## Approach
Try first number, then ensure next is prev-1.

## Step-by-Step
1. Choose first number.
2. Recurse ensuring next = prev-1.

## Example
Input: "54321"
Output: true

## Code Skeleton (Java)
```java
boolean splitDescending(String s) {
    // backtrack parse numbers
    return false;
}
```

## Complexity
- Time: Exponential
- Space: O(n)

## Diagram
```mermaid
flowchart TD
  A[first num] --> B[next = prev-1]
```
