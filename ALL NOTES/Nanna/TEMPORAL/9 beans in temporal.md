---
notion_page_id: 3f5db6aa-17a8-81bb-903a-f2eec6390c24
---
Let’s do this in a **clean, simple way**, without overcomplicating it.

---

## 🧠 First understand what you’re trying to do

A `WorkerFactory` in Temporal is:

> the component that creates and manages workers which actually execute your workflows and activities.

So in Spring Boot, creating a **bean** just means:

> “Let Spring create and manage this object for me.”

---

## 🧱 How to create a `WorkerFactory` bean (step by step)

You need **one dependency**:

👉 `WorkflowServiceStubs` (the connection to Temporal)

From that, you build everything.

---

## ✅ Clean Configuration Class

```java
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

import io.temporal.serviceclient.WorkflowServiceStubs;
import io.temporal.client.WorkflowClient;
import io.temporal.worker.WorkerFactory;
import io.temporal.worker.Worker;

@Configuration
public class TemporalConfig {

    // 1️⃣ Connection to Temporal
    @Bean
    public WorkflowServiceStubs workflowServiceStubs() {
        return WorkflowServiceStubs.newInstance();
    }

    // 2️⃣ Client (uses connection)
    @Bean
    public WorkflowClient workflowClient(WorkflowServiceStubs serviceStubs) {
        return WorkflowClient.newInstance(serviceStubs);
    }

    // 3️⃣ WorkerFactory (uses client)
    @Bean
    public WorkerFactory workerFactory(WorkflowClient client) {

        WorkerFactory factory = WorkerFactory.newInstance(client);

        // Create a worker listening to a queue
        Worker worker = factory.newWorker("TRAVEL_TASK_QUEUE");

        // Register workflow implementation
        worker.registerWorkflowImplementationTypes(TravelWorkFlowImpl.class);

        // Register activity implementation
        worker.registerActivitiesImplementations(new TravelActivitiesImpl());

        return factory;
    }
}
```

---

## 🚀 Start the Worker (IMPORTANT)

Creating the bean is not enough—you must **start it**.

Create a separate class:

```java
import jakarta.annotation.PostConstruct;
import org.springframework.stereotype.Component;
import io.temporal.worker.WorkerFactory;

@Component
public class WorkerStarter {

    private final WorkerFactory workerFactory;

    public WorkerStarter(WorkerFactory workerFactory) {
        this.workerFactory = workerFactory;
    }

    @PostConstruct
    public void start() {
        workerFactory.start();
    }
}
```

---

## 🧠 What is happening here (simple story)

When your app starts:

1. Spring creates `WorkflowServiceStubs` → connection
    
2. Creates `WorkflowClient` → API to talk to Temporal
    
3. Creates `WorkerFactory` → manages workers
    
4. Creates a `Worker` → listens on `"TRAVEL_TASK_QUEUE"`
    
5. Registers:
    
    - your workflow class
        
    - your activity class
        
6. `WorkerStarter` starts the worker
    

Now your system is ready to:  
👉 receive workflow tasks  
👉 execute them

---

## 🎯 One-line understanding

> A `WorkerFactory` bean is created using a `WorkflowClient`, and it is responsible for creating workers that execute workflows and activities.

---

## ⚠️ Common mistake (you already hit this earlier)

❌ Don’t do this inside config:

```java
@PostConstruct
workerFactory().start();
```

👉 This causes circular dependency issues.

Always start it in a **separate component**.

---

## 🚀 Next Step

Now that your worker is running:

👉 you can start workflows from your controller  
👉 and see them executed in Temporal UI

---

If you want next:

👉 I can show you **full Spring Boot flow (Controller → Workflow → Activity → UI)** step-by-step.