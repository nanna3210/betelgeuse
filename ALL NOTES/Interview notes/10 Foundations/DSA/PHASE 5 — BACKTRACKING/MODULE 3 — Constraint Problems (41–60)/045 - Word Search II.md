---
notion_page_id: 3f5db6aa-17a8-8168-83b3-dff32b8f9f75
---
# 045 - Word Search II

## Summary
Find all words from a list that exist in the board.

## Pattern
Backtracking + Trie.

## Approach
Build a Trie of words, DFS board with pruning.

## Step-by-Step
1. Insert words into Trie.
2. For each cell, DFS following Trie edges.
3. When node is word-end, record.

## Example
Input: board + words
Output: list of words found

## Code Skeleton (Java)
```java
List<String> findWords(char[][] board, String[] words) {
    // build trie, dfs board
    return new ArrayList<>();
}
```

## Complexity
- Time: O(m*n*4^L)
- Space: O(total word length)

## Diagram
```mermaid
flowchart TD
  A[Trie] --> B[DFS board]
```
