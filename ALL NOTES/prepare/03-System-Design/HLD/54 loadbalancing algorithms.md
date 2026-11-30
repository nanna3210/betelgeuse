---
notion_page_id: 3f5db6aa-17a8-8114-8874-cbc492df29d2
---
Perfect 🚀 — let’s make a **Mermaid diagram** showing the **different load balancing algorithms** and how they distribute requests to backend servers.

---

## 🔹 Mermaid Diagram of Load Balancing Algorithms

```mermaid
flowchart TB

    subgraph Clients["Clients"]
        C1[Client 1]
        C2[Client 2]
        C3[Client 3]
        C4[Client 4]
        C5[Client 5]
    end

    subgraph LB["Load Balancer Algorithms"]
        RR[Round Robin]
        LC[Least Connections]
        IPH[IP Hash]
        WRR[Weighted Round Robin]
        RND[Random]
        GEO[Geographic Routing]
    end

    subgraph Servers["Backend Servers"]
        S1[Server 1]
        S2[Server 2]
        S3[Server 3]
    end

    %% Round Robin
    C1 --> RR --> S1
    C2 --> RR --> S2
    C3 --> RR --> S3
    C4 --> RR --> S1
    C5 --> RR --> S2

    %% Least Connections
    C1 -.-> LC -.-> S2
    C2 -.-> LC -.-> S1
    C3 -.-> LC -.-> S2

    %% IP Hash
    C1 --> IPH --> S1
    C2 --> IPH --> S2
    C3 --> IPH --> S1

    %% Weighted Round Robin
    C1 --> WRR --> S1
    C2 --> WRR --> S1
    C3 --> WRR --> S2
    C4 --> WRR --> S3

    %% Random
    C1 -.-> RND -.-> S3
    C2 -.-> RND -.-> S1
    C3 -.-> RND -.-> S2

    %% Geographic Routing
    C1 --> GEO --> S1
    C2 --> GEO --> S2
    C3 --> GEO --> S3

```

---

### 🔹 Legend

- **Round Robin** → cycles through servers evenly.
    
- **Least Connections** → sends to the server with the fewest active connections.
    
- **IP Hash** → same client always routed to the same server.
    
- **Weighted Round Robin** → stronger servers get more requests.
    
- **Random** → sends to any server randomly.
    
- **Geographic (Geo)** → routes based on client’s location (US/EU/Asia).
    

---

Do you want me to also make a **simplified separate diagram for each algorithm** (one per diagram) so it’s crystal clear for learning or presentation?