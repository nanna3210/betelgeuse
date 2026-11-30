---
notion_page_id: 3f5db6aa-17a8-81fd-9234-ffed027214d9
---
# 091 - Letter Tile Possibilities

## Summary
Count all possible non-empty sequences from letter tiles.

## Pattern
Backtracking with frequency map.

## Approach
Pick each available letter and recurse.

## Step-by-Step
1. Build frequency map.
2. For each letter with count>0, choose and recurse.
3. Count all sequences.

## Example
Input: "AAB"
Output: 8

## Code Skeleton (Java)
```java
int numTilePossibilities(String tiles) {
    // backtrack with freq
    return 0;
}
```

## Complexity
- Time: O(n!)
- Space: O(n)

## Diagram
```mermaid
flowchart TD
  A[choose letter] --> B[recurse]
```
