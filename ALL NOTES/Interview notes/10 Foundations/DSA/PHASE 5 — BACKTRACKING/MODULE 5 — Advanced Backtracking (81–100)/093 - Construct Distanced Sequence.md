---
notion_page_id: 3f5db6aa-17a8-818d-91da-f2cd23494075
---
# 093 - Construct Distanced Sequence

## Summary
Construct sequence where each number k appears twice with distance k.

## Pattern
Backtracking with placement.

## Approach
Place largest numbers first to prune.

## Step-by-Step
1. Try placing k at position i and i+k.
2. Recurse for next number.

## Example
Input: n=3
Output: [3,1,2,3,2]

## Code Skeleton (Java)
```java
int[] constructDistancedSequence(int n) {
    // backtrack placement
    return new int[2*n-1];
}
```

## Complexity
- Time: Exponential
- Space: O(n)

## Diagram
```mermaid
flowchart TD
  A[place k] --> B[recurse]
```
