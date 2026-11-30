---
notion_page_id: 3f5db6aa-17a8-8149-9c7d-cae057bbe24d
---
Perfect—this is the **right abstraction level** to understand Temporal properly.  
I’ll show you:

1. 🧱 **Class / Bean Dependency Diagram**
    
2. 🔁 **Bean Creation Flow (Sequence)**
    
3. 🚀 **Workflow Execution Flow (Sequence)**
    
4. 🧠 **Plain-English explanation of each component**
    

---

# 🧱 1. Class / Bean Dependency Diagram

This shows:

- which class depends on which
    
- how Spring injects them
    
- who creates whom
    

```mermaid
classDiagram

class WorkflowServiceStubs {
  +connectToTemporal()
}

class WorkflowClient {
  +startWorkflow()
  +signalWorkflow()
}

class WorkerFactory {
  +newWorker()
  +start()
}

class Worker {
  +registerWorkflow()
  +registerActivity()
}

class TravelWorkFlowImpl {
  +bookTrip()
}

class TravelActivitiesImpl {
  +bookFlight()
  +bookHotel()
  +arrangeTransport()
}

class WorkerStarter {
  +start()
}

%% Relationships

WorkflowClient --> WorkflowServiceStubs : depends on
WorkerFactory --> WorkflowClient : depends on
Worker --> WorkerFactory : created by
Worker --> TravelWorkFlowImpl : executes
Worker --> TravelActivitiesImpl : executes

WorkerStarter --> WorkerFactory : injected

```

---

# 🧠 How to Read This

- `WorkflowServiceStubs` → base connection
    
- `WorkflowClient` → built on top of it
    
- `WorkerFactory` → built using client
    
- `Worker` → created by factory
    
- `WorkerStarter` → starts everything
    

---

# 🔁 2. Bean Creation Flow (Spring Startup)

This shows what happens when your app starts.

```mermaid
sequenceDiagram

participant Spring
participant TemporalConfig
participant WorkflowServiceStubs
participant WorkflowClient
participant WorkerFactory
participant Worker
participant WorkerStarter

Spring->>TemporalConfig: create config class

TemporalConfig->>WorkflowServiceStubs: create bean
TemporalConfig->>WorkflowClient: create bean using serviceStubs
TemporalConfig->>WorkerFactory: create bean using client

WorkerFactory->>Worker: newWorker(TRAVEL_TASK_QUEUE)
Worker->>Worker: register workflows + activities

Spring->>WorkerStarter: create bean
WorkerStarter->>WorkerFactory: inject dependency

WorkerStarter->>WorkerFactory: start()
```

---

# 🚀 3. Workflow Execution Flow (Runtime)

When you hit your API:

```mermaid
sequenceDiagram

participant Controller
participant WorkflowClient
participant TemporalServer
participant WorkerFactory
participant Worker
participant WorkflowImpl
participant ActivityImpl

Controller->>WorkflowClient: create workflow stub
Controller->>WorkflowClient: workflow.bookTrip()

WorkflowClient->>TemporalServer: start workflow

TemporalServer->>Worker: task in queue

Worker->>WorkflowImpl: execute bookTrip()

WorkflowImpl->>TemporalServer: schedule activity (flight)
TemporalServer->>Worker: activity task
Worker->>ActivityImpl: bookFlight()

WorkflowImpl->>TemporalServer: schedule hotel
Worker->>ActivityImpl: bookHotel()

WorkflowImpl->>TemporalServer: schedule transport
Worker->>ActivityImpl: arrangeTransport()

WorkflowImpl-->>TemporalServer: complete
```

---

# 🧠 4. Each Component in Simple Language

Now the most important part—what each actually _does_.

---

## 🔹 `WorkflowServiceStubs`

👉 Think:

> “Connection to Temporal server”

- Like DB connection
    
- Like HTTP client
    
- Uses gRPC internally
    

---

## 🔹 `WorkflowClient`

👉 Think:

> “Tool to start workflows”

You use it to:

- start workflow
    
- signal workflow
    
- query workflow
    

---

## 🔹 `WorkerFactory`

👉 Think:

> “Factory that creates workers”

- manages lifecycle
    
- creates workers for task queues
    

---

## 🔹 `Worker`

👉 Think:

> “Executor”

- listens to a queue
    
- runs workflows
    
- runs activities
    

---

## 🔹 `Workflow Implementation`

👉 Think:

> “Manager / brain”

- defines order
    
- handles failures
    
- orchestrates steps
    

---

## 🔹 `Activity Implementation`

👉 Think:

> “Actual worker”

- API calls
    
- DB calls
    
- real business logic
    

---

## 🔹 `WorkerStarter`

👉 Think:

> “Bootstraps the system”

- starts worker when app starts
    

---

# 🎯 Dependency Chain (Very Important)

```text
WorkflowServiceStubs
        ↓
WorkflowClient
        ↓
WorkerFactory
        ↓
Worker
```

---

# 🧠 Mental Model (Final)

```text
Client side:
Controller → WorkflowClient

Execution side:
WorkerFactory → Worker → Workflow → Activity

Bridge:
Temporal Server (stores state)
```

---

# ⚠️ Key Insight

- Client side → starts workflow
    
- Worker side → executes workflow
    
- Temporal server → coordinates everything
    

---

# 🚀 If You Want Next Level Understanding

Now that structure is clear, the next powerful concept is:

👉 **how retry + failure + state persistence works internally**

---

Say:  
👉 **“show retry + failure flow diagram”**

That’s where Temporal becomes _very real_ 🔥