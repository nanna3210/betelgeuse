---
notion_page_id: 3f5db6aa-17a8-8172-83bd-ea9cef900e79
---
# 19 Jenkins Pipeline Diagram Step 19

## Jenkins Quality Gate Flow

```mermaid
flowchart TD
    A[Git push / PR] --> B[Jenkins pipeline trigger]
    B --> C[Checkout]
    C --> D[mvn clean verify]
    D --> E[Unit + Integration tests]
    D --> F[JaCoCo report]
    F --> G[Coverage check >= 70%]
    E --> H{All tests pass?}
    G --> I{Coverage gate pass?}
    H -->|No| X[Build failed]
    I -->|No| X
    H -->|Yes| J[Publish JUnit]
    I -->|Yes| J
    J --> K[Archive JaCoCo artifacts]
    K --> L[Build success]
```

## Optional Sonar Stage

```mermaid
flowchart LR
    A[SONAR_ENABLED=false] --> B[Skip Sonar stage]
    C[SONAR_ENABLED=true] --> D[Run SonarQube analysis]
```
