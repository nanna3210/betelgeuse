---
notion_page_id: 3f5db6aa-17a8-81fd-b502-f369d8737ba9
---
# 20 Release Baseline Diagram Step 20

## Release Flow

```mermaid
flowchart TD
    A[Feature complete] --> B[mvn clean verify]
    B --> C{Tests + coverage pass?}
    C -->|No| X[Fix and rerun]
    C -->|Yes| D[Update CHANGELOG]
    D --> E[Run release checklist]
    E --> F[Commit release baseline]
    F --> G[Create annotated tag]
    G --> H[Push main + tags]
```

## Baseline Artifacts

```mermaid
flowchart LR
    A[Source code] --> D[Release baseline]
    B[CHANGELOG.md] --> D
    C[RELEASE_BASELINE.md] --> D
    D --> E[Tag: auth-service-v1.0.0-foundation]
```
