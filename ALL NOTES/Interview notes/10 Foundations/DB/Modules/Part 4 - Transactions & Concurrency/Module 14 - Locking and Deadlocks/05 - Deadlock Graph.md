---
notion_page_id: 3f5db6aa-17a8-81b1-8170-c26193857057
---
# Deadlock Graph

## Summary
A deadlock graph shows transactions waiting on each other in a cycle.

## Mermaid
```mermaid
flowchart LR
  T1 -->|waits| T2
  T2 -->|waits| T3
  T3 -->|waits| T1
```

## Interview Questions
- What is a wait-for graph?
- How can a cycle indicate deadlock?
