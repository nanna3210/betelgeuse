# 073. Reverse words in string

## Summary
Reverse the order of words in a string while trimming spaces.

## Pattern
Split + rebuild.

## Approach
Split on whitespace, then join in reverse order.

## Step-by-Step
1. Trim and split the string.
2. Append words from end to start.
3. Join with a single space.

## Example
Input: "  the sky is  blue "
Output: "blue is sky the"

## Code Skeleton (Java)
```java
String reverseWords(String s) {
    String[] parts = s.trim().split("\\s+");
    StringBuilder sb = new StringBuilder();
    for (int i = parts.length - 1; i >= 0; i--) {
        sb.append(parts[i]);
        if (i > 0) sb.append(' ');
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
  A[Split words] --> B[Append reverse order]
  B --> C[Return string]
```
