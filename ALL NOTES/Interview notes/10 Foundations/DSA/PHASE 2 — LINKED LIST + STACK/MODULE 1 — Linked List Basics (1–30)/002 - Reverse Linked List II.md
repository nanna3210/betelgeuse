# 002 - Reverse Linked List II

## Summary
Reverse a linked list between positions `left` and `right` (1-indexed) in one pass.

## Pattern
Sublist reversal using head-insertion.

## Approach
Use a dummy node to simplify. Move to node before `left`, then reverse the sublist by inserting nodes at the front of the sublist.

## Step-by-Step
1. Create dummy → head, move `prev` to node before `left`.
2. Set `curr = prev.next` (start of sublist).
3. Repeat `right-left` times:
   - Take `move = curr.next`.
   - Detach `move` and insert it after `prev`.
4. Return `dummy.next`.

## Example
Input: 1 → 2 → 3 → 4 → 5, left=2, right=4
Output: 1 → 4 → 3 → 2 → 5

## Code Skeleton (Java)
```java
ListNode reverseBetween(ListNode head, int left, int right) {
    ListNode dummy = new ListNode(0);
    dummy.next = head;
    ListNode prev = dummy;
    for (int i = 1; i < left; i++) prev = prev.next;

    ListNode curr = prev.next;
    for (int i = 0; i < right - left; i++) {
        ListNode move = curr.next;
        curr.next = move.next;
        move.next = prev.next;
        prev.next = move;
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
  A[prev before left] --> B[curr = prev.next]
  B --> C[move = curr.next]
  C --> D[detach move]
  D --> E[insert move after prev]
  E --> F{done?}
  F -->|No| C
  F -->|Yes| G[return head]
```
