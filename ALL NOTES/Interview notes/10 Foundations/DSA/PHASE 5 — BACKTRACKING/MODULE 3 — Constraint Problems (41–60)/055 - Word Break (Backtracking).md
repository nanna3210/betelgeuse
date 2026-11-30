---
notion_page_id: 3f5db6aa-17a8-814d-a6ce-dd180312f999
---
# 055 - Word Break (Backtracking)

## Summary
Determine if string can be segmented into dictionary words.

## Pattern
Backtracking with memo.

## Approach
Try each prefix; recurse on suffix.

## Step-by-Step
1. If idx==n, return true.
2. For each word that matches prefix, recurse.

## Example
Input: s="leetcode", dict=["leet","code"]
Output: true

## Code Skeleton (Java)
```java
boolean wordBreak(String s, Set<String> dict, int idx) {
    if (idx == s.length()) return true;
    for (int i = idx + 1; i <= s.length(); i++) {
        if (dict.contains(s.substring(idx, i)) && wordBreak(s, dict, i)) return true;
    }
    return false;
}
```

## Complexity
- Time: Exponential
- Space: O(n)

## Diagram
```mermaid
flowchart TD
  A[idx] --> B[prefix]
  B --> C[recurse]
```
