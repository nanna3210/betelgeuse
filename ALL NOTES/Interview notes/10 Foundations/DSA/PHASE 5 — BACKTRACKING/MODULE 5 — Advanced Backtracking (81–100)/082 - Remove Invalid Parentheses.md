---
notion_page_id: 3f5db6aa-17a8-815a-9577-df1f4a33157a
---
# 082 - Remove Invalid Parentheses

## Summary
Remove minimum invalid parentheses to make all results valid.

## Pattern
Backtracking with pruning.

## Approach
Track counts of left/right removals, build valid strings.

## Step-by-Step
1. Count extra left/right to remove.
2. Backtrack, deciding to keep or remove.
3. Validate at end.

## Example
Input: "()())()"
Output: ["()()()","(())()"]

## Code Skeleton (Java)
```java
List<String> removeInvalidParentheses(String s) {
    // backtrack with removal counts
    return new ArrayList<>();
}
```

## Complexity
- Time: Exponential
- Space: O(n)

## Diagram
```mermaid
flowchart TD
  A[keep/remove] --> B[recurse]
```
