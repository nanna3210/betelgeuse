---
notion_page_id: 3f5db6aa-17a8-81ae-a1a1-ff5464adf334
---
# 049 - Split Into Fibonacci

## Summary
Split string into a Fibonacci-like sequence.

## Pattern
Backtracking with numeric constraints.

## Approach
Build numbers in order, each next = sum of previous two.

## Step-by-Step
1. Try all splits for first and second number.
2. For each next, check if sum matches.
3. If full string consumed, record.

## Example
Input: "11235813"
Output: [1,1,2,3,5,8,13]

## Code Skeleton (Java)
```java
List<Integer> splitIntoFibonacci(String s) {
    List<Integer> res = new ArrayList<>();
    backtrack(s, 0, res);
    return res;
}
```

## Complexity
- Time: Exponential
- Space: O(n)

## Diagram
```mermaid
flowchart TD
  A[choose numbers] --> B[check sum]
```
