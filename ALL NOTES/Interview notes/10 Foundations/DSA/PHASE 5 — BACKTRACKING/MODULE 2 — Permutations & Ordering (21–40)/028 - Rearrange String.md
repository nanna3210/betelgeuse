---
notion_page_id: 3f5db6aa-17a8-819f-9d42-f1c3451f5a64
---
# 028 - Rearrange String

## Summary
Generate all rearrangements (permutations) of a string.

## Pattern
Backtracking.

## Approach
Same as string permutations.

## Step-by-Step
1. Swap each candidate into position idx.
2. Recurse to next index.

## Example
Input: "ab"
Output: ["ab","ba"]

## Code Skeleton (Java)
```java
void rearrange(char[] arr, int idx, List<String> res) {
    if (idx == arr.length) { res.add(new String(arr)); return; }
    for (int i = idx; i < arr.length; i++) {
        swap(arr, idx, i);
        rearrange(arr, idx + 1, res);
        swap(arr, idx, i);
    }
}
```

## Complexity
- Time: O(n!)
- Space: O(n)

## Diagram
```mermaid
flowchart TD
  A[idx] --> B[swap]
  B --> C[next]
```
