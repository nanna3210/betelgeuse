---
notion_page_id: 3f5db6aa-17a8-8156-8415-fa8eec8ee0a6
---
# 007 - Delete Node in Linked List

## Summary
Delete a node (not tail) given only access to that node.

## Pattern
Copy next node data.

## Approach
Copy value and next pointer from the next node into the current node.

## Step-by-Step
1. Set node.val = node.next.val.
2. Set node.next = node.next.next.

## Example
Input: node = 3 in 1 → 2 → 3 → 4
Output: 1 → 2 → 4

## Code Skeleton (Java)
```java
void deleteNode(ListNode node) {
    node.val = node.next.val;
    node.next = node.next.next;
}
```

## Complexity
- Time: O(1)
- Space: O(1)

## Diagram
```mermaid
flowchart LR
  A[node] --> B[copy next.val]
  B --> C[skip next node]
```
