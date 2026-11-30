---
notion_page_id: 3f5db6aa-17a8-8163-b326-eeb1af386ac3
---
Perfect — let’s walk through the diagram step by step so you can see how Kubernetes objects interact in practice.

---

### 🟩 **Workloads (What runs)**

- **Deployment → ReplicaSet → Pod → Container**
    - You define a **Deployment** (e.g., “run 3 replicas of my web app”).
    - Kubernetes creates a **ReplicaSet** to maintain that count.
    - The ReplicaSet spawns **Pods**, each containing one or more **Containers** (your actual app code).
    - If a Pod crashes, the ReplicaSet recreates it automatically.
- **StatefulSet** → Used for apps needing stable identity and storage (databases).
- **DaemonSet** → Ensures one Pod per node (for logging, monitoring).
- **CronJob** → Runs scheduled tasks (like backups or reports).

---

### 🟦 **Networking (How they connect)**

- **Service** → Stable virtual IP that load-balances traffic to Pods.
- **Ingress** → Routes external HTTP/HTTPS traffic into Services.
- **NetworkPolicy** → Defines which Pods can talk to which (security rules).
- **Endpoint** → Lists actual Pod IPs behind a Service.

---

### 🟧 **Configuration (How they’re configured)**

- **ConfigMap** → Stores non-sensitive settings (e.g., environment variables).
- **Secret** → Stores sensitive data (passwords, tokens).  
    These are mounted into Pods or injected as environment variables.

---

### 🟪 **Storage (How they persist data)**

- **PersistentVolume (PV)** → Actual storage resource (disk, NFS, cloud volume).
- **PersistentVolumeClaim (PVC)** → Pod’s request for storage.
- **StorageClass** → Defines storage types and provisioning rules.  
    Together, they ensure data survives Pod restarts.

---

### 🟩 **Cluster Management (How the cluster is organized)**

- **Namespace** → Logical grouping of resources (like folders).
- **Node** → Physical or virtual machine running Pods.
- **Role / ClusterRole** → Define permissions.
- **ServiceAccount** → Identity used by Pods to access the API securely.

---

### 🧠 Putting It All Together

A **Deployment** creates Pods → a **Service** exposes them → an **Ingress** routes external traffic → **ConfigMaps/Secrets** configure them → **PVCs/PVs** persist their data → all managed within a **Namespace** and secured by **Roles** and **ServiceAccounts**.

---

Would you like me to expand this into a **Mermaid architecture diagram** showing how these objects connect (Pods, Services, Ingress, ConfigMaps, PVCs, etc.) in a typical application flow? It’s a great way to visualize the relationships end to end.