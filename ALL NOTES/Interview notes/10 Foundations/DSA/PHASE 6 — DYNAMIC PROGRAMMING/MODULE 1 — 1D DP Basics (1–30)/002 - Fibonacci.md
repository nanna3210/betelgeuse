---
notion_page_id: 3f5db6aa-17a8-81c2-b35d-d005257cc74d
---
# 002 - Fibonacci

## Summary
Compute the nth Fibonacci number.

## Pattern
1D DP / iterative.

## Approach
Build from base cases using rolling variables.

## Step-by-Step
1. Base: F(0)=0, F(1)=1.
2. Iterate to n, updating a,b.

## Example
Input: n=5
Output: 5

## Code Skeleton (Java)
```java
int fib(int n) {
    if (n <= 1) return n;
    int a = 0, b = 1;
    for (int i = 2; i <= n; i++) {
        int c = a + b;
        a = b; b = c;
    }
    return b;
}
```

## Complexity
- Time: O(n)
- Space: O(1)

## Diagram
```mermaid
flowchart LR
  A[F(n)=F(n-1)+F(n-2)] --> B[Iterate]
```
