---
notion_page_id: 3f5db6aa-17a8-8122-b117-c961896ea1e8
---
# Why Scanning Is Expensive

## Summary
Scanning is expensive because it reads lots of pages from disk and uses CPU to evaluate every row.

## Key Reasons
- Disk I/O is slow
- CPU must evaluate filters row by row
- Cache misses if table is larger than memory

## Mermaid: I/O Cost
```mermaid
flowchart LR
  A[Large Table] --> B[Many Page Reads]
  B --> C[High I/O Cost]
```

## Example
If a table has 25,000 pages, a scan must read all 25,000 pages.

## Real-World Scenario
Reporting queries on large tables often scan entire datasets and become slow during peak hours.

## Mini-Lab
1. Run a scan query twice.
2. Compare time (cache effect).
3. Restart DB and run again.

## Interview Questions
- Why is disk I/O the main bottleneck?
- Why is cache critical for scans?
