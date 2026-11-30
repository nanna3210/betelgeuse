---
notion_page_id: 3f5db6aa-17a8-811c-a9d1-c6756f1a6ae5
---
# 036 - Combination Iterator

## Summary
Generate combinations in lexicographic order (iterator style).

## Pattern
Backtracking / next-combination.

## Approach
Use indices array and advance to next combination.

## Step-by-Step
1. Initialize first combination indices.
2. Return current combination.
3. Move from right to find index to increment.

## Example
Input: characters="abc", k=2
Output: ab, ac, bc

## Code Skeleton (Java)
```java
class CombinationIterator {
    int[] idx;
    char[] arr;
    boolean hasNext;
    CombinationIterator(String characters, int k) {
        arr = characters.toCharArray();
        idx = new int[k];
        for (int i = 0; i < k; i++) idx[i] = i;
        hasNext = true;
    }
    String next() {
        StringBuilder sb = new StringBuilder();
        for (int i : idx) sb.append(arr[i]);
        advance();
        return sb.toString();
    }
    void advance() {
        int k = idx.length;
        int n = arr.length;
        int i = k - 1;
        while (i >= 0 && idx[i] == n - k + i) i--;
        if (i < 0) { hasNext = false; return; }
        idx[i]++;
        for (int j = i + 1; j < k; j++) idx[j] = idx[j-1] + 1;
    }
    boolean hasNext() { return hasNext; }
}
```

## Complexity
- Time: O(k) per next
- Space: O(k)

## Diagram
```mermaid
flowchart LR
  A[current indices] --> B[increment rightmost]
```
