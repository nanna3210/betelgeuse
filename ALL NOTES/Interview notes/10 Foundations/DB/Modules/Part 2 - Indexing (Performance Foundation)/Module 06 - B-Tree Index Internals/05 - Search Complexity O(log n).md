---
notion_page_id: 3f5db6aa-17a8-8156-9e04-e5d8b3698192
---
# Search Complexity O(log n)

## Summary
B-Tree search is logarithmic because each level reduces the search space dramatically.

## Example
1,000,000 keys:
- log2(1,000,000) ≈ 20 comparisons

## Mermaid: Log Search
```mermaid
flowchart LR
  A[1,000,000 Keys] --> B[500,000]
  B --> C[250,000]
  C --> D[...]
```

## Interview Questions
- Why is B-Tree search O(log n)?
- How does fan-out affect search steps?
