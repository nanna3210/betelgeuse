---
notion_page_id: 3f5db6aa-17a8-814a-81f3-d3134c66cc0b
---
# 029. Valid palindrome

## Summary
Check if a string is a palindrome ignoring non-alphanumeric and case.

## Pattern
Two pointers with skip.

## Approach
Move left/right inward, skipping non-alphanumeric characters.

## Step-by-Step
1. Set left = 0, right = n-1.
2. Skip non-alphanumeric on each side.
3. Compare lowercased chars.
4. If mismatch, return false.

## Example
Input: "A man, a plan, a canal: Panama"
Output: true

## Code Skeleton (Java)
```java
boolean isPalindrome(String s) {
    int l = 0, r = s.length() - 1;
    while (l < r) {
        while (l < r && !Character.isLetterOrDigit(s.charAt(l))) l++;
        while (l < r && !Character.isLetterOrDigit(s.charAt(r))) r--;
        if (Character.toLowerCase(s.charAt(l)) != Character.toLowerCase(s.charAt(r))) return false;
        l++; r--;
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
  A[l=0,r=n-1] --> B[Skip non-alnum]
  B --> C[Compare chars]
  C --> D{match?}
  D -->|No| E[Return false]
  D -->|Yes| F[l++, r--]
  F --> B
```
