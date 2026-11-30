---
notion_page_id: 3f5db6aa-17a8-8125-a266-eb66c2e99330
---
# 081 - Expression Add Operators

## Summary
Insert +, -, * between digits to reach target.

## Pattern
Backtracking with expression evaluation.

## Approach
Build expression step by step, track current value and last multiplied term.

## Step-by-Step
1. Choose a split for next number.
2. Add as +, -, or *.
3. Recurse with updated totals.

## Example
Input: num="123", target=6
Output: ["1+2+3","1*2*3"]

## Code Skeleton (Java)
```java
void addOperators(String num, int target) {
    // backtrack with running total and prev
}
```

## Complexity
- Time: Exponential
- Space: O(n)

## Diagram
```mermaid
flowchart TD
  A[split] --> B[+/-/*]
```
