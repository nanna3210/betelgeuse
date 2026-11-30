---
notion_page_id: 3f5db6aa-17a8-81fe-819e-daab7d1c9cf7
---
# Temp Files

## Summary
When memory is insufficient, the database spills to disk using temporary files.

## Mermaid: Spill
```mermaid
flowchart LR
  A[Memory Limit] --> B[Spill to Temp File]
  B --> C[Disk I/O]
```

## Why It Matters
- Temp file usage increases latency
- Disk I/O dominates cost

## Interview Questions
- How do you detect temp file usage?
- Why are temp files slow?
