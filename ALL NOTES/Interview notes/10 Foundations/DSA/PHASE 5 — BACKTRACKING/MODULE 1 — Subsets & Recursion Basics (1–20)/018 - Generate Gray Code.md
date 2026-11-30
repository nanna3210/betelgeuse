---
notion_page_id: 3f5db6aa-17a8-8104-8d04-c813cfeb2998
---
# 018 - Generate Gray Code

## Summary
Generate Gray code sequence of n bits.

## Pattern
Backtracking / reflective construction.

## Approach
Use iterative reflection: G(n) = G(n-1) + reverse(G(n-1)) with bit set.

## Step-by-Step
1. Start with [0].
2. For each bit i: reflect list and add (1<<i).
3. Return list.

## Example
Input: n=2
Output: [0,1,3,2]

## Code Skeleton (Java)
```java
List<Integer> grayCode(int n) {
    List<Integer> res = new ArrayList<>();
    res.add(0);
    for (int i = 0; i < n; i++) {
        int add = 1 << i;
        for (int j = res.size() - 1; j >= 0; j--) {
            res.add(res.get(j) + add);
        }
    }
    return res;
}
```

## Complexity
- Time: O(2^n)
- Space: O(2^n)

## Diagram
```mermaid
flowchart TD
  A[G(n-1)] --> B[Reflect]
  B --> C[Add bit]
```
