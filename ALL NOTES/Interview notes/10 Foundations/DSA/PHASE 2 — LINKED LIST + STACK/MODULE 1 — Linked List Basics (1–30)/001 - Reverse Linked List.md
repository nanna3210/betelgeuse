---
notion_page_id: 3f5db6aa-17a8-816c-bcca-da5eb24e84f2
---
# 001 - Reverse Linked List

## Summary
Reverse a singly linked list so the direction of all `next` pointers is flipped.

## Pattern
Iterative pointer reversal (prev, curr, next).

## Approach
Walk through the list once. For each node, redirect `next` to the previous node, then advance.

## Step-by-Step
1. Initialize `prev = null`, `curr = head`.
2. Save `next = curr.next`.
3. Set `curr.next = prev` (reverse the link).
4. Move `prev = curr`, `curr = next`.
5. Repeat until `curr == null`.
6. New head is `prev`.

## Example
Input: 1 → 2 → 3 → 4 → null
Output: 4 → 3 → 2 → 1 → null

## Code Skeleton (Java)
```java
ListNode reverseList(ListNode head) {
    ListNode prev = null;
    ListNode curr = head;
    while (curr != null) {
        ListNode next = curr.next;
        curr.next = prev;
        prev = curr;
        curr = next;
    }
    return prev;
}
```

## Complexity
- Time: O(n)
- Space: O(1)

## Diagram
```mermaid
flowchart LR
  A[prev=null, curr=head] --> B[save next]
  B --> C[curr.next = prev]
  C --> D[prev=curr, curr=next]
  D --> E{curr == null?}
  E -->|No| B
  E -->|Yes| F[return prev]
```
