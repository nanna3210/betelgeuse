---
notion_page_id: 3f5db6aa-17a8-815f-a108-ffab9b6aede2
---
Got it 👍 You want a **detailed, side-by-side architecture diagram** showing how Spring **Web MVC** (Servlet stack) vs **WebFlux** (Reactive stack) route requests differently.

Here’s a **comprehensive Mermaid diagram** comparing both flows:

```mermaid
flowchart TD
    A[Client Request] --> B{"Spring Boot App Type?"}

    %% MVC Path
    B -->|Spring Web MVC| M1["Servlet Container - Tomcat or Jetty or Undertow"]
    M1 --> M2["DispatcherServlet"]
    M2 --> M3["HandlerMapping"]
    M3 --> M4["HandlerAdapter"]
    M4 --> M5["Controller or RestController"]
    M5 --> M6["ViewResolver or HttpMessageConverter"]
    M6 --> M7["Response to Client"]

    %% WebFlux Path
    B -->|Spring WebFlux| W1["Reactive Server - Netty or Jetty or Undertow"]
    W1 --> W2["DispatcherHandler"]
    W2 --> W3["HandlerMapping - RouterFunction or Annotations"]
    W3 --> W4["HandlerAdapter - Reactive Adapter"]
    W4 --> W5["Handler - RestController or HandlerFunction"]
    W5 --> W6["Encoder/Decoder - Reactive HttpMessageWriter"]
    W6 --> W7["Response - Mono or Flux to Client"]

    %% Group MVC
    subgraph "Spring Web MVC"
        M1 --> M2 --> M3 --> M4 --> M5 --> M6 --> M7
    end

    %% Group WebFlux
    subgraph "Spring WebFlux"
        W1 --> W2 --> W3 --> W4 --> W5 --> W6 --> W7
    end

```

---

### 🔎 Explanation

#### **Spring Web MVC (Servlet-based, Blocking)**

- Runs on a **Servlet container** (Tomcat, Jetty, Undertow).
    
- Central dispatcher: **`DispatcherServlet`**.
    
- Uses **HandlerMapping → HandlerAdapter → Controller** pattern.
    
- Returns synchronous responses (blocking threads).
    
- Uses **ViewResolver / HttpMessageConverter** for rendering or JSON serialization.
    

#### **Spring WebFlux (Reactive, Non-blocking)**

- Runs on **Netty** (default), or reactive Jetty/Undertow/Servlet 3.1+.
    
- Central dispatcher: **`DispatcherHandler`** (reactive equivalent of `DispatcherServlet`).
    
- HandlerMapping supports both **annotations** (`@RestController`) and **functional routes** (`RouterFunction`).
    
- Uses **ReactiveAdapter** for non-blocking flow.
    
- Returns **Publisher types (`Mono`, `Flux`)**.
    
- Uses **Reactive HttpMessageWriter/Encoder** for response serialization.
    

---

⚡ With this, you can clearly see **same conceptual flow** but different engines & abstractions:

- `DispatcherServlet` (MVC) ↔ `DispatcherHandler` (WebFlux).
    
- `HttpMessageConverter` (MVC) ↔ `Reactive HttpMessageWriter` (WebFlux).
    
- Blocking (one thread/request) ↔ Non-blocking (event loop).
    

---

Do you also want me to **add cross-cutting layers** (Security, Filters, Interceptors, WebFilters) to show how they intercept requests differently in MVC vs WebFlux?