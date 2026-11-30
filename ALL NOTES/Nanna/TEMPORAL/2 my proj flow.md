---
notion_page_id: 3f5db6aa-17a8-817f-a890-f3ff912c31ba
---
Perfect—this is exactly the right way to solidify your understanding.  
I’ll give you **3 diagrams** for your exact code:

1. 🧭 **High-level flow (Mermaid)**
    
2. 🧱 **Class diagram**
    
3. 🔁 **Sequence diagram (step-by-step execution)**
    

---

# 🧭 1. High-Level Flow Diagram

This shows how everything connects in your system.

```mermaid
flowchart LR

A[Controller / Service] --> B[WorkflowClient]
B --> C[Workflow Stub]

C --> D[Temporal Server]

D --> E[Worker Factory]
E --> F[Worker TRAVEL_TASK_QUEUE]

F --> G[TravelWorkFlowImpl]

G --> H[Activity Stub]

H --> I[TravelActivitiesImpl]

I --> J[(External Systems / DB / APIs)]
```

---

# 🧱 2. Class Diagram (Your Code Structure)

This shows your actual classes, interfaces, and relationships.

```mermaid
classDiagram

class TravelWorkFlow {
  <<interface>>
  +bookTrip(TravelRequest)
}

class TravelWorkFlowImpl {
  +bookTrip(TravelRequest)
}

class TravelActivites {
  <<interface>>
  +bookFlight(TravelRequest)
  +bookHotel(TravelRequest)
  +arrangetransport(TravelRequest)
}

class TravelActivitiesImpl {
  +bookFlight(TravelRequest)
  +bookHotel(TravelRequest)
  +arrangetransport(TravelRequest)
}

class TemporalConfig {
  +serviceStubs()
  +workerFactory()
  +startWorker()
}

class WorkflowClient
class WorkflowServiceStubs
class WorkerFactory
class Worker

TravelWorkFlow <|.. TravelWorkFlowImpl
TravelActivites <|.. TravelActivitiesImpl

TemporalConfig --> WorkflowServiceStubs
TemporalConfig --> WorkflowClient
TemporalConfig --> WorkerFactory
WorkerFactory --> Worker

TravelWorkFlowImpl --> TravelActivites
```

---

# 🔁 3. Sequence Diagram (Real Execution Flow)

This is the MOST important one—this shows **what happens when you call the workflow**.

```mermaid
sequenceDiagram

participant User
participant Controller
participant WorkflowClient
participant TemporalServer
participant Worker
participant WorkflowImpl
participant ActivityImpl

User->>Controller: POST /book-trip
Controller->>WorkflowClient: create workflow stub
Controller->>WorkflowClient: workflow.bookTrip(request)

WorkflowClient->>TemporalServer: Start Workflow Execution

TemporalServer->>Worker: Task available (TRAVEL_TASK_QUEUE)

Worker->>WorkflowImpl: execute bookTrip()

WorkflowImpl->>TemporalServer: schedule bookFlight activity
TemporalServer->>Worker: execute activity
Worker->>ActivityImpl: bookFlight()

WorkflowImpl->>TemporalServer: schedule bookHotel
Worker->>ActivityImpl: bookHotel()

WorkflowImpl->>TemporalServer: schedule transport
Worker->>ActivityImpl: arrangetransport()

WorkflowImpl-->>TemporalServer: completed

TemporalServer-->>WorkflowClient: result (if blocking)
WorkflowClient-->>Controller: response
Controller-->>User: response
```

---

# 🧠 How to Read These Together

### 🧭 Flow diagram → Big picture

Shows **who talks to whom**

---

### 🧱 Class diagram → Structure

Shows:

- interfaces
    
- implementations
    
- dependencies
    

---

### 🔁 Sequence diagram → Runtime behavior

Shows:

- exact execution order
    
- who calls whom
    
- how Temporal orchestrates
    

---

# 🎯 Final Understanding (Tie Everything Together)

- **Class diagram** = what you wrote
    
- **Sequence diagram** = what actually happens
    
- **Flow diagram** = system architecture
    

---

# 🚀 Next Step (Highly Recommended)

Now that you see the flow visually:

👉 break `bookHotel()` with an exception  
👉 watch retry happen in UI

---

Say:  
👉 **“show retry sequence diagram”**

That will show how Temporal **handles failures internally** 🔥