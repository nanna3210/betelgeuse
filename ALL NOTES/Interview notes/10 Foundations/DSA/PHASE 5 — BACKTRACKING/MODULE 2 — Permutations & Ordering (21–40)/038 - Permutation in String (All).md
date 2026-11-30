---
notion_page_id: 3f5db6aa-17a8-8152-b79d-e33ae77b7b9c
---
# 038 - Permutation in String (All)

## Summary
Generate all permutations of a string and return them.

## Pattern
Backtracking.

## Approach
Pick each unused character and recurse.

## Step-by-Step
1. If path length == n, record.
2. For each char not used, choose and recurse.

## Example
Input: "abc"
Output: 6 permutations

## Code Skeleton (Java)
```java
void permuteString(char[] arr, boolean[] used, StringBuilder sb, List<String> res) {
    if (sb.length() == arr.length) { res.add(sb.toString()); return; }
    for (int i = 0; i < arr.length; i++) {
        if (used[i]) continue;
        used[i] = true;
        sb.append(arr[i]);
        permuteString(arr, used, sb, res);
        sb.deleteCharAt(sb.length()-1);
        used[i] = false;
    }
}
```

## Complexity
- Time: O(n!)
- Space: O(n)

## Diagram
```mermaid
flowchart TD
  A[choose char] --> B[recurse]
```
