---
notion_page_id: 3f5db6aa-17a8-8199-9b22-f10bd9fc12a5
---
# 099 - Maximum Length of Unique Concatenation (Advanced)

## Summary
Max length of concatenated strings with unique chars (advanced).

## Pattern
Backtracking + bitmask.

## Approach
Try include/exclude each string, track mask.

## Step-by-Step
1. If overlap, skip.
2. Recurse with updated mask.

## Example
Input: ["cha","r","act","ers"]
Output: 6

## Code Skeleton (Java)
```java
int maxLength(List<String> arr) {
    // backtrack with mask
    return 0;
}
```

## Complexity
- Time: O(2^n)
- Space: O(n)

## Diagram
```mermaid
flowchart TD
  A[mask] --> B[choose]
```
