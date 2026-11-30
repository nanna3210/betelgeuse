---
notion_page_id: 3f5db6aa-17a8-814a-830f-c4e4b263bbbc
---
# 005 - Linked List Cycle II

## Summary
Return the node where the cycle begins, or null if no cycle.

## Pattern
Floyd’s cycle detection + entry finding.

## Approach
First detect meeting point. Then move one pointer to head, advance both by 1; their meeting point is cycle start.

## Step-by-Step
1. Use slow/fast to detect a cycle.
2. If no cycle, return null.
3. Reset slow to head.
4. Move slow and fast one step until they meet.
5. Return that node.

## Example
Input: 3 → 2 → 0 → -4 → (back to 2)
Output: node with value 2

## Code Skeleton (Java)
```java
ListNode detectCycle(ListNode head) {
    ListNode slow = head, fast = head;
    while (fast != null && fast.next != null) {
        slow = slow.next;
        fast = fast.next.next;
        if (slow == fast) {
            slow = head;
            while (slow != fast) {
                slow = slow.next;
                fast = fast.next;
            }
            return slow;
        }
    }
    return null;
}
```

## Complexity
- Time: O(n)
- Space: O(1)

## Diagram
```mermaid
flowchart LR
  A[Detect cycle] --> B{meet?}
  B -->|No| C[return null]
  B -->|Yes| D[slow=head]
  D --> E[slow++ , fast++]
  E --> F{slow==fast?}
  F -->|No| E
  F -->|Yes| G[return entry]
```
