---
notion_page_id: 3f5db6aa-17a8-8199-bf33-e31a16e0716c
---
Perfect, let’s break it down clearly 👌

I’ll first **explain each factor** and then give you **Mermaid diagrams** that visualize both **12-Factor** and **15-Factor** apps.

---

# 🔹 The 12 Factors Explained

1. **Codebase** – One codebase per app, tracked in Git, many deployments.
    
2. **Dependencies** – Declare dependencies explicitly (e.g., via Maven, npm, pip).
    
3. **Config** – Store configs in environment variables, not in code.
    
4. **Backing services** – Treat DBs, queues, caches as attached resources.
    
5. **Build, release, run** – Separate build (compile), release (config + build), and run (execution).
    
6. **Processes** – Run the app as stateless processes.
    
7. **Port binding** – Expose services via a port instead of relying on an external server.
    
8. **Concurrency** – Scale horizontally by running more processes.
    
9. **Disposability** – Fast startup, graceful shutdown, easy scaling.
    
10. **Dev/prod parity** – Keep environments similar (same OS, same dependencies).
    
11. **Logs** – Treat logs as event streams; don’t manage log files.
    
12. **Admin processes** – Run one-off admin tasks (migrations, scripts) separately.
    

---

### ✅ Mermaid Diagram – 12 Factors

```mermaid
flowchart TD
    F1[Codebase]
    F2[Dependencies]
    F3[Config]
    F4[Backing Services]
    F5[Build-Release-Run]
    F6[Processes]
    F7[Port Binding]
    F8[Concurrency]
    F9[Disposability]
    F10[Dev/Prod Parity]
    F11[Logs]
    F12[Admin Processes]

    F1 --> F2 --> F3 --> F4 --> F5 --> F6 --> F7 --> F8 --> F9 --> F10 --> F11 --> F12

```

---

# 🔹 The 15 Factors Explained

It extends the above with **3 new principles**:

13. **API First** – Every service should expose functionality via APIs (REST, gRPC).
    
14. **Telemetry** – Collect metrics, logs, and traces for observability.
    
15. **Security** – Apply secure coding, secrets management, encryption.
    

---

### ✅ Mermaid Diagram – 15 Factors

```mermaid
flowchart TD
    F1[Codebase]
    F2[Dependencies]
    F3[Config]
    F4[Backing Services]
    F5[Build-Release-Run]
    F6[Processes]
    F7[Port Binding]
    F8[Concurrency]
    F9[Disposability]
    F10[Dev/Prod Parity]
    F11[Logs]
    F12[Admin Processes]
    F13[API First]
    F14[Telemetry]
    F15[Security]

    F1 --> F2 --> F3 --> F4 --> F5 --> F6 --> F7 --> F8 --> F9 --> F10 --> F11 --> F12 --> F13 --> F14 --> F15

```

---

# 🔹 Difference Visualization (Highlighting Extra 3)

```mermaid
flowchart LR
  subgraph Twelve [12-Factor App]
    D1[Codebase]
    D2[Dependencies]
    D3[Config]
    D4[Backing Services]
    D5[Build-Release-Run]
    D6[Processes]
    D7[Port Binding]
    D8[Concurrency]
    D9[Disposability]
    D10[Dev/Prod Parity]
    D11[Logs]
    D12[Admin Processes]
  end

  subgraph Fifteen [15-Factor App]
    D1
    D2
    D3
    D4
    D5
    D6
    D7
    D8
    D9
    D10
    D11
    D12
    D13[API First ⭐]
    D14[Telemetry ⭐]
    D15[Security ⭐]
  end
```

---

✅ With this, you now have:

1. **Detailed explanation of each factor**
    
2. **Diagrams for 12-factor and 15-factor apps**
    
3. **A comparative diagram highlighting the extra 3**
    

---

Would you like me to also make a **real-world analogy** (like comparing to running a **restaurant** 🏪 — where each factor maps to how a restaurant is run) to make these principles easier to remember?