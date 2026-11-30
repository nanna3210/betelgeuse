---
notion_page_id: 3f5db6aa-17a8-81ec-88e9-fe9ffeecb416
---
# 075. String compression

## Summary
Compress a string by replacing repeating characters with char+count.

## Pattern
Two pointers / run-length encoding.

## Approach
Scan and count consecutive characters, then append char and count.

## Step-by-Step
1. Set i = 0.
2. Count how many times s[i] repeats.
3. Append char and count to result.
4. Move i forward by count.

## Example
Input: "aabcccccaaa"
Output: "a2b1c5a3"

## Code Skeleton (Java)
```java
String compress(String s) {
    StringBuilder sb = new StringBuilder();
    int i = 0;
    while (i < s.length()) {
        int j = i;
        while (j < s.length() && s.charAt(j) == s.charAt(i)) j++;
        sb.append(s.charAt(i)).append(j - i);
        i = j;
    }
    return sb.toString();
}
```

## Complexity
- Time: O(n)
- Space: O(n)

## Diagram
```mermaid
flowchart LR
  A[i=0] --> B[Count run length]
  B --> C[Append char+count]
  C --> D[i = next run]
  D --> A
```
