---
notion_page_id: 3f5db6aa-17a8-811e-9103-d03f594d7a42
---
# 095 - Word Ladder II (Backtracking)

## Summary
Find all shortest transformation sequences.

## Pattern
BFS + Backtracking.

## Approach
BFS to build graph, then backtrack paths.

## Step-by-Step
1. BFS levels from begin word.
2. Backtrack using parent map.

## Example
Input: begin="hit", end="cog"
Output: paths

## Code Skeleton (Java)
```java
List<List<String>> findLadders(String begin, String end, List<String> wordList) {
    // BFS + backtrack
    return new ArrayList<>();
}
```

## Complexity
- Time: Exponential
- Space: O(N)

## Diagram
```mermaid
flowchart TD
  A[BFS graph] --> B[backtrack paths]
```
