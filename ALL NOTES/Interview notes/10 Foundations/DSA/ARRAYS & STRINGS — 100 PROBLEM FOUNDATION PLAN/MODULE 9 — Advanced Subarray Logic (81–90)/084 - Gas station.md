---
notion_page_id: 3f5db6aa-17a8-81c2-b26d-cf7eeef77977
---
# 084. Gas station

## Summary
Find the starting gas station to complete the circuit.

## Pattern
Greedy (balance).

## Approach
If total gas < total cost, impossible. Otherwise greedy start.

## Step-by-Step
1. Track total balance and current balance.
2. If current balance drops below 0, reset start to next index.
3. If total balance >= 0, return start.

## Example
Input: gas = [1,2,3,4,5], cost = [3,4,5,1,2]
Output: 3

## Code Skeleton (Java)
```java
int canCompleteCircuit(int[] gas, int[] cost) {
    int total = 0, curr = 0, start = 0;
    for (int i = 0; i < gas.length; i++) {
        int diff = gas[i] - cost[i];
        total += diff;
        curr += diff;
        if (curr < 0) { curr = 0; start = i + 1; }
    }
    return total >= 0 ? start : -1;
}
```

## Complexity
- Time: O(n)
- Space: O(1)

## Diagram
```mermaid
flowchart LR
  A[total=0,curr=0,start=0] --> B[Scan stations]
  B --> C[curr += gas-cost]
  C --> D{curr < 0?}
  D -->|Yes| E[start=i+1, curr=0]
  D -->|No| F[Continue]
  E --> B
  F --> B
```
