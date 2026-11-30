---
notion_page_id: 3f5db6aa-17a8-8172-96c3-fc77edea8adc
---
```mermaid
flowchart TD
    A[Rate Limiting Algorithms] --> B1[Fixed Window]
    A --> B2[Sliding Window]
    A --> B3[Token Bucket]
    A --> B4[Leaky Bucket]

    %% Fixed Window flow
    B1 --> C1[Check Counter in Current Window]
    C1 --> D1{Counter < Limit?}
    D1 -->|Yes| E1[Allow Request]
    D1 -->|No| F1[Reject Request]

    %% Sliding Window flow
    B2 --> C2[Remove Old Requests]
    C2 --> D2[Count Requests in Window]
    D2 --> E2{Count < Limit?}
    E2 -->|Yes| F2[Allow Request]
    E2 -->|No| G2[Reject Request]

    %% Token Bucket flow
    B3 --> C3{Token Available?}
    C3 -->|Yes| D3[Consume Token & Allow Request]
    C3 -->|No| E3[Reject Request]
    F3[Refill Tokens at Fixed Rate] --> C3

    %% Leaky Bucket flow
    B4 --> C4[Bucket Queue]
    C4 --> D4{Bucket Full?}
    D4 -->|No| E4[Enqueue Request]
    D4 -->|Yes| F4[Reject Request]
    E4 --> G4[Leak Requests at Constant Rate]

```