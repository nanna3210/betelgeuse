---
notion_page_id: 3f5db6aa-17a8-81bd-b36a-f42ae515ad0b
---
# 008 - Generate Parentheses

## Summary
Generate all valid parentheses combinations for n pairs.

## Pattern
Backtracking with constraints.

## Approach
Track counts of open/close. Add '(' if open < n, add ')' if close < open.

## Step-by-Step
1. If length == 2n, record path.
2. If open < n, add '(' and recurse.
3. If close < open, add ')' and recurse.

## Example
Input: n=3
Output: ["((()))","(()())","(())()","()(())","()()()"]

## Code Skeleton (Java)
```java
List<String> generateParenthesis(int n) {
    List<String> res = new ArrayList<>();
    backtrack(0, 0, n, new StringBuilder(), res);
    return res;
}

void backtrack(int open, int close, int n, StringBuilder sb, List<String> res) {
    if (sb.length() == 2 * n) { res.add(sb.toString()); return; }
    if (open < n) {
        sb.append('(');
        backtrack(open + 1, close, n, sb, res);
        sb.deleteCharAt(sb.length() - 1);
    }
    if (close < open) {
        sb.append(')');
        backtrack(open, close + 1, n, sb, res);
        sb.deleteCharAt(sb.length() - 1);
    }
}
```

## Complexity
- Time: O(Catalan(n))
- Space: O(n)

## Diagram
```mermaid
flowchart TD
  A[(] --> B[((]
  A --> C[()]
  B --> D[((()]
```
