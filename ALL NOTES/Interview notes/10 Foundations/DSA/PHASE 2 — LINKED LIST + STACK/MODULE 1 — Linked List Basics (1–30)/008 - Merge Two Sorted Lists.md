---
notion_page_id: 3f5db6aa-17a8-817e-9e37-fba7f944d42c
---
# 008 - Merge Two Sorted Lists

## Summary
Merge two sorted linked lists into one sorted list.

## Pattern
Two pointers.

## Approach
Use a dummy head and attach the smaller node each time.

## Step-by-Step
1. Create dummy and tail.
2. Compare l1 and l2 values; attach smaller.
3. Move the pointer from which node was chosen.
4. Attach remaining list at end.

## Example
Input: 1 → 3 → 4 and 1 → 2 → 4
Output: 1 → 1 → 2 → 3 → 4 → 4

## Code Skeleton (Java)
```java
ListNode mergeTwoLists(ListNode l1, ListNode l2) {
    ListNode dummy = new ListNode(0);
    ListNode tail = dummy;
    while (l1 != null && l2 != null) {
        if (l1.val <= l2.val) { tail.next = l1; l1 = l1.next; }
        else { tail.next = l2; l2 = l2.next; }
        tail = tail.next;
    }
    tail.next = (l1 != null) ? l1 : l2;
    return dummy.next;
}
```

## Complexity
- Time: O(m+n)
- Space: O(1)

## Diagram
```mermaid
flowchart LR
  A[Compare l1,l2] --> B[Attach smaller]
  B --> C[Advance pointer]
  C --> D{Both lists?}
  D -->|Yes| A
  D -->|No| E[Attach remainder]
```
