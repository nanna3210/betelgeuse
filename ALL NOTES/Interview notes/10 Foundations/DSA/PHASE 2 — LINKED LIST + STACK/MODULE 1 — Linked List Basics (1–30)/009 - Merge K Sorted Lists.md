---
notion_page_id: 3f5db6aa-17a8-818e-b734-f5a2600e4fb9
---
# 009 - Merge K Sorted Lists

## Summary
Merge k sorted linked lists into one sorted list.

## Pattern
Min-heap (priority queue).

## Approach
Push the head of each list into a min-heap, repeatedly extract min and push its next.

## Step-by-Step
1. Add all non-null list heads to a min-heap by value.
2. Pop smallest node, attach to result, push its next.
3. Repeat until heap is empty.

## Example
Input: [1→4→5, 1→3→4, 2→6]
Output: 1→1→2→3→4→4→5→6

## Code Skeleton (Java)
```java
ListNode mergeKLists(ListNode[] lists) {
    PriorityQueue<ListNode> pq = new PriorityQueue<>((a,b) -> a.val - b.val);
    for (ListNode n : lists) if (n != null) pq.add(n);
    ListNode dummy = new ListNode(0), tail = dummy;
    while (!pq.isEmpty()) {
        ListNode node = pq.poll();
        tail.next = node;
        tail = tail.next;
        if (node.next != null) pq.add(node.next);
    }
    return dummy.next;
}
```

## Complexity
- Time: O(N log k)
- Space: O(k)

## Diagram
```mermaid
flowchart LR
  A[Push list heads] --> B[Pop min]
  B --> C[Attach to result]
  C --> D[Push next]
  D --> E{Heap empty?}
  E -->|No| B
  E -->|Yes| F[Done]
```
