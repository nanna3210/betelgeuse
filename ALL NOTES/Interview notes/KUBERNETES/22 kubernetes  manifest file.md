---
notion_page_id: 3f5db6aa-17a8-8188-aceb-ee09e7fce048
---
A **Kubernetes manifest file** is the **blueprint** that tells Kubernetes _what to create and how to configure it_.

Think of it as the **declarative definition** of your desired state — you describe what you want (Pods, Services, Deployments, Volumes, etc.), and Kubernetes makes sure the cluster matches that description.

---

### 🧩 Key Points

|Concept|Description|
|---|---|
|**Format**|YAML (most common) or JSON|
|**Purpose**|Defines Kubernetes objects — e.g., Pods, Deployments, Services, ConfigMaps|
|**Declarative**|You describe _what_ you want, not _how_ to do it|
|**Applied using**|`kubectl apply -f <filename>.yaml`|
|**Contains**|`apiVersion`, `kind`, `metadata`, and `spec` sections|

---

### 🧱 Example: Deployment Manifest

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: account-service
spec:
  replicas: 3
  selector:
    matchLabels:
      app: account
  template:
    metadata:
      labels:
        app: account
    spec:
      containers:
      - name: account
        image: account-service:latest
        ports:
        - containerPort: 8080
```

This manifest tells Kubernetes:

- Create a **Deployment** named `account-service`
- Run **3 replicas** of Pods
- Each Pod runs the container image `account-service:latest`
- Expose port `8080`

---

### 🧠 Why It Matters

- You can version‑control manifests (GitOps).
- They make deployments **repeatable and portable**.
- They define everything — from networking (Services, Ingress) to storage (PVCs) and configuration (ConfigMaps, Secrets).

---

Would you like me to show a **complete manifest set** (Deployment + Service + Ingress + PVC) for one of your microservices, like `account-service`? That would demonstrate how all pieces fit together in a real deployment.