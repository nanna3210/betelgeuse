---
notion_page_id: 3f5db6aa-17a8-811d-bae1-d92a69062f63
---
Ah! Exactly — now we’re diving **one layer deeper**: the container **runtime vs orchestrator** distinction. Let me explain carefully.

---

## **1. Container Runtime vs Orchestrator**

- **Container runtime** = the low-level software that **actually runs containers** using the OS kernel.
    
- **Orchestrator** = software that manages many containers, schedules them, scales them (e.g., Kubernetes).
    

Many people confuse Docker with container runtimes, but Docker is **a full platform** that uses a runtime under the hood.

---

## **2. Examples of Container Runtimes**

|Runtime|Description|
|---|---|
|**runc**|The **reference OCI runtime**. Lightweight, CLI-based. Docker and containerd use this under the hood by default.|
|**crun**|A faster, C-based OCI runtime alternative to runc, optimized for speed and low memory.|
|**containerd**|Container runtime daemon that **manages images and containers**, uses runc or crun to run containers. Often used by Kubernetes.|
|**gVisor**|A **sandboxed runtime** from Google. Runs containers more securely by isolating syscalls from the host kernel. Slower, but safer.|
|**Docker Engine**|Actually a full platform. Uses **containerd + runc** internally.|

---

### **3. How they relate**

- When you run:
    

```bash
docker run myimage:latest
```

Here’s what happens under the hood:

1. **Docker CLI (client)** sends command → Docker Daemon.
    
2. **Docker Daemon** uses **containerd** (manages containers & images).
    
3. **containerd** calls **runc** (or crun) to create a container process.
    
4. Linux kernel namespaces & cgroups isolate the container.
    

- Kubernetes doesn’t need Docker anymore; it talks directly to **containerd or CRI-O**, which in turn use **runc/crun**.
    

---

### **4. gVisor difference**

- gVisor is **not a standard runtime**; it **sandboxes syscalls** from the host.
    
- Used in **high-security environments** (e.g., Google Cloud Run).
    
- Slower than runc/crun but safer.
    

---

### **5. Key Takeaways**

1. **Docker, Podman, Kubernetes** → high-level tools/orchestrators
    
2. **runc, crun, containerd, gVisor** → low-level runtimes that **actually execute containers**
    
3. Any container image (like the one you build with Spring Boot) can be run on **any runtime that implements the OCI spec**.
    

---

💡 **Analogy**:

- Container image = a packaged app
    
- Runtime = engine that “runs the app” (runc/crun/containerd)
    
- Orchestrator = manager that schedules engines and apps (Docker, Kubernetes, OpenShift)
    

---

If you want, I can draw a **diagram showing image → runtime → orchestrator → Linux kernel** to make this very clear.

Do you want me to do that?

Ah! Got it — you want a **clear mapping** of popular container tools/orchestrators to the **container runtimes they actually use**. Here’s a detailed list:

---

## **1. Docker**

- **Type**: Container platform / daemon
    
- **Default runtime**: `runc` (OCI-compliant)
    
- **Runtime manager**: Uses `containerd` under the hood
    
- **Optional runtimes**: Can be configured to use `crun` instead of `runc` on Linux
    

---

## **2. Podman**

- **Type**: Daemonless container engine (Docker alternative)
    
- **Default runtime**: `runc`
    
- **Optional runtimes**: `crun` for faster execution / lower memory footprint
    
- **Notes**: Doesn’t need a daemon like Docker; interacts directly with container runtimes
    

---

## **3. Kubernetes**

- **Type**: Container orchestrator
    
- **Default runtime (legacy)**: Docker via Dockershim (deprecated)
    
- **Current recommended runtimes**:
    
    - `containerd` (most common now)
        
    - `CRI-O` (lightweight, optimized for Kubernetes)
        
- **Underlying runtimes**: `runc` / `crun`
    
- **Optional sandboxed runtime**: `gVisor` (for security)
    

---

## **4. OpenShift**

- **Type**: Enterprise Kubernetes platform
    
- **Runtime**:
    
    - Default: `CRI-O` (optimized Kubernetes runtime)
        
    - Underlying low-level: `runc`
        
    - Optional sandbox: `gVisor`
        

---

## **5. Google Cloud Run**

- **Type**: Serverless container platform
    
- **Runtime**: Sandboxed `gVisor` for security
    
- **Notes**: Users don’t manage runc/containerd directly
    

---

## **6. CRI-O**

- **Type**: Lightweight Kubernetes container runtime
    
- **Underlying runtimes**: `runc`, `crun`
    
- **Notes**: Only implements the **Kubernetes CRI (Container Runtime Interface)**
    

---

## **7. containerd**

- **Type**: Container runtime daemon (used by Docker, Kubernetes, Podman indirectly)
    
- **Underlying runtimes**: `runc`, `crun`
    
- **Notes**: Handles **image pulling, storage, container lifecycle**
    

---

### **Summary Table**

|Tool / Orchestrator|Default Runtime|Underlying Runtime / Engine|Notes|
|---|---|---|---|
|Docker|containerd|runc (default), crun (optional)|Full container platform|
|Podman|container engine|runc (default), crun (optional)|Daemonless|
|Kubernetes|containerd / CRI-O|runc / crun|Orchestrator, can use gVisor for sandbox|
|OpenShift|CRI-O|runc / crun, optional gVisor|Enterprise Kubernetes|
|Google Cloud Run|gVisor|n/a|Fully sandboxed serverless containers|
|containerd|n/a|runc / crun|Low-level runtime daemon|
|CRI-O|n/a|runc / crun|Lightweight Kubernetes runtime|

---

✅ **Key idea:**

- **Orchestrators** (Kubernetes, OpenShift, Cloud Run) schedule containers and talk to runtimes.
    
- **Container runtimes** (runc, crun, gVisor) are what **actually create processes isolated in the kernel**.
    
- **Docker / Podman / containerd / CRI-O** sit in between as higher-level tools or runtime daemons.
    

---

If you want, I can also **draw a clear diagram showing this hierarchy**:

**Container Image → Runtime (runc/crun/gVisor) → Runtime Daemon (containerd/CRI-O) → Orchestrator (K8s/OpenShift/Docker)**

It makes it super easy to visualize who uses what.

Do you want me to do that?

```mermaid
graph TD
    subgraph ContainerImage
        CI["Container Image (your app + dependencies)"]
    end

    subgraph RuntimeLayer
        R1["runc"]
        R2["crun"]
        R3["gVisor (sandboxed)"]
    end

    subgraph RuntimeDaemons
        D1["containerd"]
        D2["CRI-O"]
    end

    subgraph Orchestrators
        O1["Docker Engine"]
        O2["Podman"]
        O3["Kubernetes"]
        O4["OpenShift"]
        O5["Google Cloud Run"]
    end

    CI --> R1
    CI --> R2
    CI --> R3

    R


```

```plantuml
@startuml
scale 2
!theme plain
!define RECTANGLE component
skinparam component {
    BackgroundColor<<Image>> #ADD8E6
    BackgroundColor<<Runtime>> #FFA500
    BackgroundColor<<Daemon>> #90EE90
    BackgroundColor<<Orchestrator>> #D8BFD8
    FontSize 16
    StereotypeFontSize 16
    Padding 30
    RoundCorner 15
}

' ===== Container Image =====
RECTANGLE "Container Image\n(your app + dependencies)" <<Image>> as CI

' ===== Runtime Layer =====
RECTANGLE "runc" <<Runtime>> as R1
RECTANGLE "crun" <<Runtime>> as R2
RECTANGLE "gVisor\n(sandboxed)" <<Runtime>> as R3

' ===== Runtime Daemons =====
RECTANGLE "containerd" <<Daemon>> as D1
RECTANGLE "CRI-O" <<Daemon>> as D2

' ===== Orchestrators / Engines =====
RECTANGLE "Docker Engine" <<Orchestrator>> as O1
RECTANGLE "Podman" <<Orchestrator>> as O2
RECTANGLE "Kubernetes" <<Orchestrator>> as O3
RECTANGLE "OpenShift" <<Orchestrator>> as O4
RECTANGLE "Google Cloud Run" <<Orchestrator>> as O5

' ===== Connections =====
CI --> R1
CI --> R2
CI --> R3

R1 --> D1
R2 --> D1
R1 --> D2
R2 --> D2
R3 --> O5

D1 --> O1
D1 --> O2
D1 --> O3
D2 --> O3
D2 --> O4

' ===== Notes =====
note right of R3
  gVisor: sandboxed runtime, more secure, slower
end note

note right of D1
  containerd: runtime daemon, manages images and containers
end note

note right of D2
  CRI-O: lightweight Kubernetes runtime
end note

note right of CI
  Container Image: built via Spring Boot Buildpacks, Docker, or Jib
end note
@enduml


```

```d2
ContainerImage: `Container Image\n(App + Dependencies)` {
    style.fill: "#ADD8E6"
}

RuntimeRunc: `runc` {
    style.fill: "#FFA500"
}

RuntimeCrun: `crun` {
    style.fill: "#FFA500"
}

RuntimeGVisor: `gVisor (sandboxed)` {
    style.fill: "#FFA500"
}

DaemonContainerd: `containerd` {
    style.fill: "#90EE90"
}

DaemonCRIO: `CRI-O` {
    style.fill: "#90EE90"
}

OrchestratorDocker: `Docker Engine` {
    style.fill: "#D8BFD8"
}

OrchestratorPodman: `Podman` {
    style.fill: "#D8BFD8"
}

OrchestratorK8s: `Kubernetes` {
    style.fill: "#D8BFD8"
}

OrchestratorOpenShift: `OpenShift` {
    style.fill: "#D8BFD8"
}

OrchestratorGCR: `Google Cloud Run` {
    style.fill: "#D8BFD8"
}

// ===== Connections =====
ContainerImage -> RuntimeRunc
ContainerImage -> RuntimeCrun
ContainerImage -> RuntimeGVisor

RuntimeRunc -> DaemonContainerd
RuntimeCrun -> DaemonContainerd
RuntimeRunc -> DaemonCRIO
RuntimeCrun -> DaemonCRIO
RuntimeGVisor -> OrchestratorGCR

DaemonContainerd -> OrchestratorDocker
DaemonContainerd -> OrchestratorPodman
DaemonContainerd -> OrchestratorK8s
DaemonCRIO -> OrchestratorK8s
DaemonCRIO -> OrchestratorOpenShift



```


