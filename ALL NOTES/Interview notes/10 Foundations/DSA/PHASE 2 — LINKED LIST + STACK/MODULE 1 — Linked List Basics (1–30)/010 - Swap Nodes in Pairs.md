---
notion_page_id: 3f5db6aa-17a8-8136-ac23-e0dc77699d12
---
# 010 - Swap Nodes in Pairs

## Summary
Swap every two adjacent nodes in the list.

## Pattern
Pointer rewiring with dummy node.

## Approach
Swap pairs by adjusting `next` pointers without changing values.

## Step-by-Step
1. Use dummy before head.
2. Let `first = prev.next`, `second = first.next`.
3. Rewire: `prev.next = second`, `first.next = second.next`, `second.next = first`.
4. Move `prev` to `first` and continue.

## Example
Input: 1 → 2 → 3 → 4
Output: 2 → 1 → 4 → 3

## Code Skeleton (Java)
```java
ListNode swapPairs(ListNode head) {
    ListNode dummy = new ListNode(0);
    dummy.next = head;
    ListNode prev = dummy;
    while (prev.next != null && prev.next.next != null) {
        ListNode first = prev.next;
        ListNode second = first.next;
        prev.next = second;
        first.next = second.next;
        second.next = first;
        prev = first;
    }
    return dummy.next;
}
```

## Complexity
- Time: O(n)
- Space: O(1)

## Diagram
```mermaid
flowchart LR
  A[prev->first->second] --> B[prev.next=second]
  B --> C[first.next=second.next]
  C --> D[second.next=first]
  D --> E[prev=first]
  E --> F{more pairs?}
  F -->|Yes| A
  F -->|No| G[return]
```
