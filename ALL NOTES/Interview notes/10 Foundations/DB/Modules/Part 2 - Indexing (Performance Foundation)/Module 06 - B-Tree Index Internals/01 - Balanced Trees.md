---
notion_page_id: 3f5db6aa-17a8-81aa-96ef-eae38bf75b50
---
# Balanced Trees

## Summary
A B-Tree keeps the tree height balanced so all searches take similar time.

## Why Balanced Matters
- If one branch is deeper, search becomes slow.
- Balanced tree ensures logarithmic lookup time.

## Mermaid: Balanced vs Unbalanced
```mermaid
flowchart LR
  A[Balanced Tree] --> B[Uniform Height]
  C[Unbalanced Tree] --> D[Long Path]
```

## Example
In a balanced tree, searching 1 million keys is about log2(1,000,000) ≈ 20 steps.

## Interview Questions
- Why is balancing important for performance?
- What happens if a tree becomes skewed?
