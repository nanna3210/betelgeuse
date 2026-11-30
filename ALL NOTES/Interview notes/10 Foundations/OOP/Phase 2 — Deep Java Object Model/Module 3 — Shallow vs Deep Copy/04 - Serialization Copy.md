---
notion_page_id: 3f5db6aa-17a8-8189-98bc-d2bf50c0f097
---
# Serialization-Based Copy

## Summary
Serialize + deserialize to deep copy (slow but easy).

## Key Ideas
- requires Serializable
- performance cost
- use with care

## Mini Lab
Serialize object to byte array and back.

## Diagram
```mermaid
flowchart LR
  A[Serialize] --> B[Deserialize]
```
