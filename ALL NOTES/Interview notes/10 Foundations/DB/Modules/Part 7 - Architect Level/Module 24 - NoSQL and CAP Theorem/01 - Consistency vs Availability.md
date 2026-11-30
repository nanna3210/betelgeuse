---
notion_page_id: 3f5db6aa-17a8-8172-90c9-e096e197473b
---
# Consistency vs Availability

## Summary
CAP theorem says you can only fully guarantee two of Consistency, Availability, and Partition Tolerance.

## Mermaid
```mermaid
flowchart TD
  CAP --> C[Consistency]
  CAP --> A[Availability]
  CAP --> P[Partition Tolerance]
```

## Interview Questions
- Why is partition tolerance unavoidable?
- Which tradeoff do most distributed DBs choose?
