---
notion_page_id: 3f5db6aa-17a8-81d7-8114-cd82ff7d6c59
---
# 098 - Restore IP Addresses (Advanced)

## Summary
Advanced restore IP with pruning and memo.

## Pattern
Backtracking.

## Approach
Prune invalid segments early.

## Step-by-Step
1. Try segment lengths 1–3.
2. Validate and recurse.

## Example
Input: "010010"
Output: ["0.10.0.10","0.100.1.0"]

## Code Skeleton (Java)
```java
List<String> restoreIpAddresses(String s) {
    // backtrack
    return new ArrayList<>();
}
```

## Complexity
- Time: O(3^4)
- Space: O(1)

## Diagram
```mermaid
flowchart TD
  A[segment] --> B[recurse]
```
