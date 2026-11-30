---
notion_page_id: 3f5db6aa-17a8-816c-a614-c4890a6329c1
---
# 100 - Restore Array (Full Backtracking)

## Summary
Restore array from given constraints using full backtracking.

## Pattern
Backtracking with pruning.

## Approach
Try all placements, prune when constraint violated.

## Step-by-Step
1. Choose next candidate.
2. Validate.
3. Recurse.

## Example
Input: constraints
Output: valid array

## Code Skeleton (Java)
```java
void restoreArray(int idx, int[] arr) {
    // backtracking
}
```

## Complexity
- Time: Exponential
- Space: O(n)

## Diagram
```mermaid
flowchart TD
  A[choose] --> B[validate]
```
