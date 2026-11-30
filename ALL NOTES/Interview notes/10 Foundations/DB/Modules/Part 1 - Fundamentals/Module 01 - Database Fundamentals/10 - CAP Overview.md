---
notion_page_id: 3f5db6aa-17a8-8176-82a1-ed5ff62f688b
---
# CAP Overview (Intro)

## Summary
CAP says that in a distributed system, you can only guarantee two of Consistency, Availability, and Partition tolerance at the same time.

## C - Consistency
All clients see the same data at the same time.

## A - Availability
Every request gets a response (success or failure).

## P - Partition Tolerance
System continues to operate even if network splits occur.

## Mermaid: CAP Tradeoff
```mermaid
flowchart TD
  CAP --> C[Consistency]
  CAP --> A[Availability]
  CAP --> P[Partition Tolerance]
```
