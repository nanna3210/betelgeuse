---
notion_page_id: 3f5db6aa-17a8-8114-85ad-d170019412ca
---
# Hash Join

## Summary
Hash join builds a hash table on the smaller input, then probes it with the larger input.

## Mermaid: Hash Join
```mermaid
flowchart LR
  A[Build Hash on Small Table] --> B[Hash Table]
  C[Scan Large Table] --> D[Probe Hash]
  D --> E[Match]
```

## When It Is Good
- Large tables with no indexes
- Equality joins

## Interview Questions
- Why does hash join need memory?
- What happens if hash table does not fit in memory?
