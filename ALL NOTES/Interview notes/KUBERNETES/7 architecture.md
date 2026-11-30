---
notion_page_id: 3f5db6aa-17a8-8113-b532-ee90699f9f92
---
Alright — let’s do this properly as a **clean, connected explanation with diagrams first**, then explanation built around them.

---

# 🧠 Kubernetes Architecture (High-Level View)

```mermaid
flowchart LR

    subgraph ControlPlane
        A[API Server]
        B[Scheduler]
        C[Controller Manager]
        D[etcd]
    end

    subgraph WorkerNode1
        E[Kubelet]
        F[Kube Proxy]
        G[Pod 1]
        H[Pod 2]
    end

    subgraph WorkerNode2
        I[Kubelet]
        J[Kube Proxy]
        K[Pod 3]
        L[Pod 4]
    end

    A --> B
    A --> C
    A --> D

    A --> E
    A --> I

    E --> G
    E --> H

    I --> K
    I --> L

    F --> G
    F --> H

    J --> K
    J --> L
```

---

# 🧠 How to Read This Diagram

Kubernetes is divided into **two major parts**:

### 1. Control Plane (Brain of the system)

### 2. Worker Nodes (Where your applications run)

---

# 🧠 Control Plane — The Decision Layer

The control plane is responsible for **managing the entire cluster**. It does not run your application directly; instead, it decides _what should happen_.

At the center is the **API Server**. Every command you run, like:

```bash
kubectl get pods
```

goes to the API Server first.

The API Server then interacts with other components:

- The **Scheduler** decides _which node should run a pod_.
    
- The **Controller Manager** ensures the system matches the desired state (for example, if 3 pods are required, it ensures 3 are always running).
    
- **etcd** stores the entire cluster state, like a database for Kubernetes.
    

---

# 🧠 Worker Nodes — The Execution Layer

Worker nodes are where your actual applications (pods) run.

Each node contains:

- **Kubelet**: the agent that talks to the API Server and ensures pods are running
    
- **Kube-proxy**: handles networking and routing (services, ClusterIP, etc.)
    
- **Pods**: your actual containers (like your nginx or payment service)
    

---

# 🔥 Flow of a Request (Very Important)

Let’s say you run:

```bash
kubectl run nginx-pod --image=nginx
```

The flow looks like this:

```mermaid
sequenceDiagram
    participant User
    participant API as API Server
    participant Scheduler
    participant Node
    participant Kubelet
    participant Pod

    User->>API: Create Pod Request
    API->>Scheduler: Assign Node
    Scheduler->>API: Node Selected
    API->>Kubelet: Start Pod
    Kubelet->>Pod: Create Container
```

---

# 🧠 What Actually Happens Internally

When you request a pod:

1. The API Server receives your request
    
2. It stores the desired state in etcd
    
3. The Scheduler picks a suitable node
    
4. The Kubelet on that node creates the pod
    
5. Kube-proxy ensures networking works
    

---

# 🌐 Networking Layer in Architecture

Now connect this with what you learned earlier (IP concepts):

```mermaid
flowchart LR
    A[Service ClusterIP] --> B[Kube Proxy]
    B --> C[Pod IP 1]
    B --> D[Pod IP 2]
```

Here:

- Service provides stable access
    
- Kube-proxy routes traffic
    
- Pods handle requests
    

---

# 🧠 Another View (Layered Architecture)

```mermaid
flowchart TD
    A[User / kubectl]

    subgraph Control Plane
        B[API Server]
        C[Scheduler]
        D[Controller Manager]
        E[etcd]
    end

    subgraph Worker Node
        F[Kubelet]
        G[Kube Proxy]
        H[Pods]
    end

    A --> B
    B --> C
    B --> D
    B --> E

    B --> F
    F --> H
    G --> H
```

---

# 🧠 Final Understanding

Kubernetes works like a **declarative system**:

- You say: “I want 3 pods”
    
- Kubernetes ensures: “There are always 3 pods”
    

The control plane **decides**, and the worker nodes **execute**.

---

If you want next, we can go deeper into:

- how **Scheduler decides nodes (real logic)**
    
- or how **kube-proxy actually implements ClusterIP using iptables/IPVS**
    

Both are where things become truly “expert-level.”