---
notion_page_id: 3f5db6aa-17a8-812c-a8cf-f6845a59ed5c
---
# 007 - Letter Combinations of Phone Number

## Summary
Generate all letter combinations from digit string using phone keypad mapping.

## Pattern
Backtracking with choices per digit.

## Approach
For each digit, append each mapped letter and recurse to next digit.

## Step-by-Step
1. If index == digits.length, record path.
2. Get letters for current digit.
3. For each letter: add to path, recurse, backtrack.

## Example
Input: "23"
Output: ["ad","ae","af","bd","be","bf","cd","ce","cf"]

## Code Skeleton (Java)
```java
List<String> letterCombinations(String digits) {
    if (digits.isEmpty()) return new ArrayList<>();
    String[] map = {"", "", "abc", "def", "ghi", "jkl", "mno", "pqrs", "tuv", "wxyz"};
    List<String> res = new ArrayList<>();
    backtrack(0, digits, new StringBuilder(), map, res);
    return res;
}

void backtrack(int idx, String digits, StringBuilder sb, String[] map, List<String> res) {
    if (idx == digits.length()) { res.add(sb.toString()); return; }
    String letters = map[digits.charAt(idx) - '0'];
    for (char c : letters.toCharArray()) {
        sb.append(c);
        backtrack(idx + 1, digits, sb, map, res);
        sb.deleteCharAt(sb.length() - 1);
    }
}
```

## Complexity
- Time: O(4^n)
- Space: O(n)

## Diagram
```mermaid
flowchart TD
  A[Digit 2] --> B[a]
  A --> C[b]
  A --> D[c]
  B --> E[Digit 3]
```
