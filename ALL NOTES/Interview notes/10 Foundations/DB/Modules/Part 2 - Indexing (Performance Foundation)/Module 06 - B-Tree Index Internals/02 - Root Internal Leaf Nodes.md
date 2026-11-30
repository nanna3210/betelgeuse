---
notion_page_id: 3f5db6aa-17a8-814a-901d-cc84a3278d18
---
# Root, Internal, Leaf Nodes

## Summary
B-Tree nodes are stored in pages. Root points to internal nodes, internal nodes point to leaf nodes, leaf nodes contain actual keys and row references.

## Mermaid: Node Types
```mermaid
flowchart TD
  A[Root Node] --> B[Internal Node]
  A --> C[Internal Node]
  B --> D[Leaf Node]
  C --> E[Leaf Node]
```

## Key Ideas
- Root and internal nodes store key ranges
- Leaf nodes store key + row pointer

## Interview Questions
- What is stored in leaf nodes?
- Why are internal nodes smaller than leaf nodes?
