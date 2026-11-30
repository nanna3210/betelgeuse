---
notion_page_id: 3f5db6aa-17a8-8195-95fd-e7d95406cfc4
---
# MODULE 5 — Basic Query Performance Thinking

## Summary
This module builds performance intuition: full table scans, why scanning is expensive, how cost and cardinality work, and how to read EXPLAIN at a beginner level.

## Concepts
- What is full table scan?
- Why scanning is expensive
- What is cost?
- What is cardinality?
- Intro to EXPLAIN

## Enables
- Index chapter
- Optimizer chapter

## Module Map
```mermaid
flowchart TD
  A[Module 5] --> B[Full Table Scan]
  A --> C[Why Scanning Is Expensive]
  A --> D[Cost]
  A --> E[Cardinality]
  A --> F[Intro to EXPLAIN]
```

## Mini-Lab
1. Run a simple query on a large table.
2. Observe the time.
3. Add an index and compare.

## Interview Questions
1. What is a full table scan?
2. Why is scanning expensive?
3. What does EXPLAIN show?
