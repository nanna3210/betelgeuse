---
notion_page_id: 3f5db6aa-17a8-8184-ab48-ce9be7945f27
---
# 086 - Maximum Length Concatenated String

## Summary
Find max length by concatenating strings with unique characters.

## Pattern
Backtracking with bitmask.

## Approach
Track used characters as bitmask and choose/non-choose each string.

## Step-by-Step
1. If string has duplicates, skip.
2. If mask & strMask == 0, can choose.
3. Recurse with updated mask.

## Example
Input: ["un","iq","ue"]
Output: 4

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
