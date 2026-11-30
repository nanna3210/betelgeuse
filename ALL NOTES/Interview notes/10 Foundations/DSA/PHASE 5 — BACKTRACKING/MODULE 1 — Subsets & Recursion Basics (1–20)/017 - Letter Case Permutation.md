---
notion_page_id: 3f5db6aa-17a8-81b9-9a85-d692acd2aa08
---
# 017 - Letter Case Permutation

## Summary
Generate all strings by toggling case of letters.

## Pattern
Backtracking with branching on letter.

## Approach
At each character, if letter, branch lower/upper; if digit, keep.

## Step-by-Step
1. If idx == n, record.
2. If letter: choose lower and upper branches.
3. If digit: continue.

## Example
Input: "a1b2"
Output: ["a1b2","a1B2","A1b2","A1B2"]

## Code Skeleton (Java)
```java
List<String> letterCasePermutation(String s) {
    List<String> res = new ArrayList<>();
    backtrack(0, s.toCharArray(), res);
    return res;
}

void backtrack(int idx, char[] arr, List<String> res) {
    if (idx == arr.length) { res.add(new String(arr)); return; }
    if (Character.isLetter(arr[idx])) {
        arr[idx] = Character.toLowerCase(arr[idx]);
        backtrack(idx + 1, arr, res);
        arr[idx] = Character.toUpperCase(arr[idx]);
        backtrack(idx + 1, arr, res);
    } else {
        backtrack(idx + 1, arr, res);
    }
}
```

## Complexity
- Time: O(2^L)
- Space: O(n)

## Diagram
```mermaid
flowchart TD
  A[letter?] --> B[lower]
  A --> C[upper]
```
