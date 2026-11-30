---
notion_page_id: 3f5db6aa-17a8-8168-b106-c0cdbe54e2b9
---
# 085 - Word Break II

## Summary
Return all sentences that can be formed from dictionary words.

## Pattern
Backtracking + memo.

## Approach
DFS on prefix matches, memoize results per index.

## Step-by-Step
1. For each prefix in dict, recurse on suffix.
2. Combine prefix with results of suffix.

## Example
Input: s="catsanddog"
Output: ["cats and dog","cat sand dog"]

## Code Skeleton (Java)
```java
List<String> wordBreak(String s, List<String> wordDict) {
    // dfs with memo
    return new ArrayList<>();
}
```

## Complexity
- Time: Exponential (pruned by memo)
- Space: O(n)

## Diagram
```mermaid
flowchart TD
  A[prefix] --> B[recurse]
```
