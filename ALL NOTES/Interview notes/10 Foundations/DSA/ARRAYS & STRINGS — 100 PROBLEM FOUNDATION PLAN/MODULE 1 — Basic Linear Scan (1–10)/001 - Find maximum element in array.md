---
notion_page_id: 3f5db6aa-17a8-81f8-90f6-cbb3e10dc76a
---
# 001. Find maximum element in array

## Summary
Find the largest value in an array by scanning once.

## Pattern
Basic linear scan.

## Approach
Track a running maximum while iterating through the array.

## Step-by-Step
1. Initialize `max` with the first element.
2. For each element, if it is larger, update `max`.
3. Return `max`.

## Example
Input: `[3, 7, 2, 9, 4]`
Output: `9`

## Code Skeleton (Java)
```java
int findMax(int[] arr) {
    int max = arr[0];
    for (int x : arr) {
        if (x > max) max = x;
    }
    return max;
}
```

## Complexity
- Time: O(n)
- Space: O(1)

## Diagram
```mermaid
flowchart LR
  A[Start] --> B[Set max = first element]
  B --> C[Scan elements]
  C --> D{element > max?}
  D -->|Yes| E[Update max]
  D -->|No| F[Keep max]
  E --> C
  F --> C
  C --> G[Return max]
```
