---
notion_page_id: 3f5db6aa-17a8-8162-8eea-d5ba57a90a1e
---
# 033 - Next Permutation in String

## Summary
Compute next lexicographic permutation of a string.

## Pattern
Pivot + reverse suffix.

## Approach
Find pivot where s[i] < s[i+1], swap with next bigger, reverse suffix.

## Step-by-Step
1. Scan from right to find pivot.
2. Swap with next greater char.
3. Reverse suffix.

## Example
Input: "abdc"
Output: "acbd"

## Code Skeleton (Java)
```java
String nextPerm(String s) {
    char[] a = s.toCharArray();
    int i = a.length - 2;
    while (i >= 0 && a[i] >= a[i+1]) i--;
    if (i >= 0) {
        int j = a.length - 1;
        while (a[j] <= a[i]) j--;
        char t = a[i]; a[i] = a[j]; a[j] = t;
    }
    reverse(a, i + 1, a.length - 1);
    return new String(a);
}
```

## Complexity
- Time: O(n)
- Space: O(1)

## Diagram
```mermaid
flowchart LR
  A[Find pivot] --> B[Swap] --> C[Reverse suffix]
```
