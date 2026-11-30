---
notion_page_id: 3f5db6aa-17a8-8142-878a-c0cdbfb07d29
---
Got it 👍 You want the **internal architecture of Spring Cloud Gateway** expressed as a **Mermaid diagram**.

Here’s a clear breakdown of its main flow and components:

- **Client Request** enters the **Gateway Handler Mapping**.
    
- The **Gateway Handler Mapping** identifies the route.
    
- A **Route** consists of:
    
    - **Predicate(s)** → matches the request (e.g., path, header, method).
        
    - **Filter(s)** → logic to apply before/after forwarding (e.g., authentication, logging, rate limiting, rewriting).
        
- Once matched, the request is passed through a **Filter Chain**.
    
- Finally, the request is forwarded via the **Netty Web Client** (Reactor Netty) to the **Backend Service**.
    

Here’s the **Mermaid diagram**:

```mermaid
flowchart TD
    %% Request path
    A[Client Request] --> B[Gateway Handler Mapping]
    B --> C{Route Predicate Match?}
    C -->|No Match| X[404 Not Found]
    C -->|Yes| D[Pre-Filters: Auth, Logging, Rate Limit]
    D --> E[Filter Chain Execution]
    E --> F[Netty Web Client - Reactor Netty]
    F --> G[Backend Microservice]

    %% Response path
    G --> H[Response from Microservice]
    H --> I[Post-Filters: Transform, Metrics, Tracing]
    I --> J[Send Response to Client]

    %% Group Gateway components
    subgraph Gateway
        B
        C
        D
        E
        F
        I
    end


```

---

📌 **Explanation:**

- **Handler Mapping** → Finds routes based on predicates.
    
- **Predicates** → Define _when_ a route applies.
    
- **Filters** → Define _what to do_ with the request/response.
    
- **Reactor Netty** → Non-blocking engine that forwards the request.
    
- **Backend Service** → Target microservice (like booking-service, payment-service, etc.).
    
### 🔎 Component Breakdown

- **Client Request** → User request (browser, mobile app, etc.) enters the system.
    
- **Gateway Handler Mapping** → Finds the right route based on configured predicates.
    
- **Route Predicate Match?** → Checks rules like path, method, headers, etc.
    
    - If no match → returns **404 Not Found**.
        
    - If match → request flows to filters.
        
- **Pre-Filters** → Run **before** request is forwarded (Auth, Logging, Rate limiting).
    
- **Filter Chain Execution** → Pipeline that links all filters.
    
- **Netty Web Client** → Asynchronous, non-blocking HTTP client that sends request to target microservice.
    
- **Backend Microservice** → Actual service (Booking, Payment, etc.) that processes request.
    
- **Response from Microservice** → Comes back to the Gateway.
    
- **Post-Filters** → Run **after** response is received (Response transform, Metrics, Tracing, Security headers).
    
- **Send Response to Client** → Final step returning processed response.
---

Do you want me to also include **Eureka / Service Discovery** in this diagram (so it shows how the Gateway looks up backend services dynamically), or keep it just the internal Gateway flow?