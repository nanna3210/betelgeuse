---
notion_page_id: 3f5db6aa-17a8-818f-971d-df0811633f64
---
# 030. Reverse string

## Summary
Reverse a character array in-place.

## Pattern
Two pointers.

## Approach
Swap elements from both ends moving inward.

## Step-by-Step
1. Set left = 0, right = n-1.
2. Swap s[left], s[right].
3. Move left++, right-- until they cross.

## Example
Input: "hello"
Output: "olleh"

## Code Skeleton (Java)
```java
void reverseString(char[] s) {
    int l = 0, r = s.length - 1;
    while (l < r) {
        char tmp = s[l]; s[l] = s[r]; s[r] = tmp;
        l++; r--;
    }
}
```

## Complexity
- Time: O(n)
- Space: O(1)

## Diagram
```mermaid
flowchart LR
  A[l=0,r=n-1] --> B[Swap s[l], s[r]]
  B --> C[l++, r--]
  C --> D{l < r?}
  D -->|Yes| B
  D -->|No| E[Done]
```
