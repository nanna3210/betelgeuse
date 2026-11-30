---
notion_page_id: 3f5db6aa-17a8-81e6-b818-c6fdb0a1df09
---
Here’s the **Mermaid architecture diagram** that visually connects all major Kubernetes objects in a typical application flow — from Pods and Services to ConfigMaps and PersistentVolumes.

```mermaid
graph TD
    subgraph Workloads
        A[Deployment] --> B[ReplicaSet]
        B --> C[Pod]
        C --> D[Container]
        A --> S[StatefulSet]
        A --> DS[DaemonSet]
        A --> CJ[CronJob]
    end

    subgraph Networking
        F[Ingress] --> E[Service]
        E --> C
        NP[NetworkPolicy] --> C
        EP[Endpoint] --> E
    end

    subgraph Configuration
        CM[ConfigMap] --> C
        Sec[Secret] --> C
    end

    subgraph Storage
        PVC[PersistentVolumeClaim] --> PV[PersistentVolume]
        C --> PVC
        SC[StorageClass] --> PV
    end

    subgraph ClusterManagement
        NS[Namespace] --> A
        SA[ServiceAccount] --> C
        Role[Role/ClusterRole] --> SA
        Node[Node] --> C
    end

```

---

### 🧠 How to read this:

- **Workloads**: Deployments create ReplicaSets → ReplicaSets manage Pods → Pods run Containers.
- **Networking**: Services expose Pods internally; Ingress exposes Services externally; NetworkPolicies secure traffic.
- **Configuration**: ConfigMaps and Secrets inject configuration and credentials into Pods.
- **Storage**: Pods claim storage via PVCs, which bind to PVs provisioned by StorageClasses.
- **Cluster Management**: Namespaces organize resources; ServiceAccounts and Roles secure access.

---

This diagram shows the **declarative relationships** that make Kubernetes self-healing and modular.  
Would you like me to expand this next into a **sequence diagram** showing how a request flows from an external client → Ingress → Service → Pod → Container → PersistentVolume? That’s the runtime view complementing this architecture map.

Here’s the **runtime sequence diagram** showing how a request flows through Kubernetes objects — from an external client all the way down to the Pod and its storage:

```mermaid
sequenceDiagram
    participant Client as External Client
    participant Ingress as Ingress Controller
    participant Service as ClusterIP Service
    participant Pod as Pod
    participant Container as Container
    participant PVC as PersistentVolumeClaim
    participant PV as PersistentVolume

    Client->>Ingress: HTTP/HTTPS Request
    Ingress->>Service: Route to Service (ClusterIP)
    Service->>Pod: Forward request to Pod IP
    Pod->>Container: Deliver request to running app
    Container->>PVC: Read/Write data
    PVC->>PV: Persist data on underlying storage
    Container-->>Pod: Response generated
    Pod-->>Service: Send response back
    Service-->>Ingress: Return response
    Ingress-->>Client: Response delivered
```

---

### 🧠 How to interpret this flow:

1. **Client** sends a request (e.g., browser hitting your app).
2. **Ingress** routes external traffic into the cluster.
3. **Service (ClusterIP)** provides a stable entry point and load-balances across Pods.
4. **Pod → Container** executes the application logic.
5. If persistence is needed, the **Container** interacts with a **PVC**, which binds to a **PV** (real storage).
6. Response flows back the same path to the client.

---

This complements the architecture diagram you saw earlier:

- The **architecture map** shows _relationships_ between objects.
- The **sequence diagram** shows _runtime flow_ of a request.

Would you like me to now expand this into a **side-by-side comparison** of how traffic flows in a **stateless Deployment vs a stateful StatefulSet**? That contrast will make the “declarative + stateful” idea much more concrete.