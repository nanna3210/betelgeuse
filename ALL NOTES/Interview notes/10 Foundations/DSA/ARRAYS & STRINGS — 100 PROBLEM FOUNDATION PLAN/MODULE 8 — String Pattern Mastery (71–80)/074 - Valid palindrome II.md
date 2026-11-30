---
notion_page_id: 3f5db6aa-17a8-8142-9ce9-f4e7f2aff83b
---
# 074. Valid palindrome II

## Summary
Check if a string can be a palindrome by deleting at most one character.

## Pattern
Two pointers with one skip.

## Approach
Use two pointers; on mismatch, skip either left or right once.

## Step-by-Step
1. Set left = 0, right = n-1.
2. If match, move inward.
3. If mismatch, check palindrome for [left+1,right] or [left,right-1].

## Example
Input: "abca"
Output: true

## Code Skeleton (Java)
```java
boolean validPalindrome(String s) {
    int l = 0, r = s.length() - 1;
    while (l < r) {
        if (s.charAt(l) != s.charAt(r)) {
            return isPal(s, l + 1, r) || isPal(s, l, r - 1);
        }
        l++; r--;
    }
    return true;
}

boolean isPal(String s, int l, int r) {
    while (l < r) {
        if (s.charAt(l++) != s.charAt(r--)) return false;
    }
    return true;
}
```

## Complexity
- Time: O(n)
- Space: O(1)

## Diagram
```mermaid
flowchart LR
  A[l=0,r=n-1] --> B{chars match?}
  B -->|Yes| C[l++, r--]
  B -->|No| D[Check skip left or right]
  C --> B
```
