---
notion_page_id: 3f5db6aa-17a8-81e4-946e-db990f77b00e
---
# 008. Find duplicate element

## Summary
Find a duplicate in an array with numbers 1..n using set or math.

## Pattern
Hashing.

## Approach
Use a HashSet to detect first repeated element.

## Step-by-Step
1. Create empty set.
2. For each element, if in set return it.
3. Else add to set.

## Example
Input: `[1, 3, 4, 2, 2]`
Output: `2`

## Code Skeleton (Java)
```java
int findDuplicate(int[] arr) {
    Set<Integer> seen = new HashSet<>();
    for (int x : arr) {
        if (seen.contains(x)) return x;
        seen.add(x);
    }
    return -1;
}
```

## Complexity
- Time: O(n)
- Space: O(n)

## Diagram
```mermaid
flowchart LR
  A[Scan] --> B{Seen before?}
  B -->|Yes| C[Return duplicate]
  B -->|No| D[Add to set]
```
