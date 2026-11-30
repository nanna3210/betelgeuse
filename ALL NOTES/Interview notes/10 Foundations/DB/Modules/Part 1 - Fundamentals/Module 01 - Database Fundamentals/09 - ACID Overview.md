---
notion_page_id: 3f5db6aa-17a8-81b2-ae90-e2c1b5676d9b
---
# ACID Overview

## Summary
ACID describes the guarantees provided by a transaction in an RDBMS: Atomicity, Consistency, Isolation, Durability.

## Atomicity
All operations in a transaction succeed or none do.

## Consistency
A transaction moves the database from one valid state to another, preserving constraints.

## Isolation
Concurrent transactions do not interfere with each other’s intermediate states.

## Durability
Once committed, changes persist even after crashes.

## Mermaid: ACID Flow
```mermaid
flowchart LR
  A[Transaction] --> B[Atomicity]
  A --> C[Consistency]
  A --> D[Isolation]
  A --> E[Durability]
```
