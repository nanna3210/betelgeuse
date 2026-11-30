---
notion_page_id: 3f5db6aa-17a8-81b5-be80-f2d1d577fe68
---
# 030 - Beautiful Arrangement

## Summary
Count permutations of 1..n where at position i, either perm[i] % i == 0 or i % perm[i] == 0.

## Pattern
Backtracking with constraints.

## Approach
Place numbers position by position and prune invalid choices.

## Step-by-Step
1. If position > n, count 1.
2. For each unused number, if valid, place and recurse.

## Example
Input: n=2
Output: 2

## Code Skeleton (Java)
```java
int countArrangement(int n) {
    boolean[] used = new boolean[n + 1];
    return backtrack(1, n, used);
}

int backtrack(int pos, int n, boolean[] used) {
    if (pos > n) return 1;
    int count = 0;
    for (int i = 1; i <= n; i++) {
        if (!used[i] && (i % pos == 0 || pos % i == 0)) {
            used[i] = true;
            count += backtrack(pos + 1, n, used);
            used[i] = false;
        }
    }
    return count;
}
```

## Complexity
- Time: O(n!)
- Space: O(n)

## Diagram
```mermaid
flowchart TD
  A[pos] --> B[try number]
  B --> C[check constraint]
```
