---
notion_page_id: 3f5db6aa-17a8-81ec-8dc2-e0b5ebf6c59f
---
Think of `WorkflowServiceStubs` as the **phone line** your app uses to talk to the Temporal server in Temporal.

You don’t use it to “run workflows.” You use it to **establish the connection**. Everything else (starting workflows, signaling them, querying them) sits on top of that connection.

---

### 🧠 What it actually does (in plain terms)

When you create it:

```java
WorkflowServiceStubs service = WorkflowServiceStubs.newInstance();
```

you’re effectively saying:

> “Open a communication channel to the Temporal server (default `localhost:7233`).”

Behind the scenes it:

- opens a **gRPC connection** to the Temporal service
    
- knows **where** the server is
    
- handles **sending requests and receiving responses**
    

But it doesn’t know anything about your business logic like “bookTrip” or “cancelFlight”.

---

### 🧱 How it fits with the rest

Once you have that connection, you build higher-level tools on top of it:

```java
WorkflowServiceStubs service = WorkflowServiceStubs.newInstance();

WorkflowClient client = WorkflowClient.newInstance(service);
```

Now:

- `service` → just the **connection**
    
- `client` → the **API you actually use**
    

So when you later do:

```java
workflow.bookTrip(request);
```

the flow is:

```text
Your code → WorkflowClient → WorkflowServiceStubs → Temporal Server
```

---

### 📞 Simple analogy

Imagine calling a company:

- `WorkflowServiceStubs` = the **phone network connection**
    
- `WorkflowClient` = the **person you talk to (operator)**
    
- `workflow stub` = the **specific department you’re connected to**
    

Without the phone line, nothing else works.

---

### ⚠️ Important thing to understand

You usually:

- create `WorkflowServiceStubs` **once**
    
- reuse it everywhere
    

Because opening connections repeatedly is expensive.

---

### 🎯 One clean sentence

`WorkflowServiceStubs` is the low-level connection layer that lets your application communicate with the Temporal server, on top of which `WorkflowClient` and other APIs operate.

---

If you want, next I can show you what happens **inside the network call when you trigger a workflow**—that’s where this class becomes very concrete.