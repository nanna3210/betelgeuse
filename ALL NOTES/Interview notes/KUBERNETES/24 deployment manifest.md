---
notion_page_id: 3f5db6aa-17a8-813b-96fa-e1d330c33a7b
---
Great — let’s take the **Deployment manifest** we wrote for `account-service` and go through it **line by line in plain English** so you can see exactly what each part means.

---

```yml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: account-service
  namespace: banking-system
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
        envFrom:
        - configMapRef:
            name: account-config
        - secretRef:
            name: account-secret
        volumeMounts:
        - name: account-data
          mountPath: /data/db
      volumes:
      - name: account-data
        persistentVolumeClaim:
          claimName: account-pvc

```

### 📄 Deployment Manifest Explained

```yaml
apiVersion: apps/v1
```

➡️ This says: _We’re using the “apps/v1” API group_, which is the standard version for Deployments in Kubernetes.

```yaml
kind: Deployment
```

➡️ This tells Kubernetes: _The object we’re creating is a Deployment_. A Deployment manages Pods and keeps the right number of replicas running.

```yaml
metadata:
  name: account-service
  namespace: banking-system
```

➡️ **metadata** is basic info:

- `name`: The Deployment will be called **account-service**.
- `namespace`: It lives inside the **banking-system** namespace (like a folder to organize resources).

```yaml
spec:
  replicas: 3
```

➡️ **spec** is the “specification” (the details of what we want).

- `replicas: 3` means: _Run 3 copies (Pods) of this microservice_ for scaling and reliability.

```yaml
  selector:
    matchLabels:
      app: account
```

➡️ This tells Kubernetes: _Find Pods with the label `app=account`_.  
That’s how the Deployment knows which Pods it manages.

```yaml
  template:
    metadata:
      labels:
        app: account
```

➡️ **template** defines what each Pod should look like.

- `labels: app=account` → Every Pod created will be tagged with this label, so Services can find them.

```yaml
    spec:
      containers:
      - name: account
        image: account-service:latest
```

➡️ Inside each Pod:

- `name: account` → The container inside the Pod is called **account**.
- `image: account-service:latest` → Run the Docker image `account-service:latest`.

```yaml
        ports:
        - containerPort: 8080
```

➡️ This says: _The container listens on port 8080_.  
That’s the port your microservice exposes inside the Pod.

```yaml
        envFrom:
        - configMapRef:
            name: account-config
        - secretRef:
            name: account-secret
```

➡️ This injects environment variables:

- From a **ConfigMap** called `account-config` (non-sensitive settings).
- From a **Secret** called `account-secret` (sensitive data like DB passwords).

```yaml
        volumeMounts:
        - name: account-data
          mountPath: /data/db
```

➡️ This mounts a storage volume into the container at `/data/db`.  
That’s where the service will store its database files.

```yaml
      volumes:
      - name: account-data
        persistentVolumeClaim:
          claimName: account-pvc
```

➡️ This defines the actual volume:

- `persistentVolumeClaim: account-pvc` → Attach the PVC named `account-pvc`.  
    That PVC connects to a PersistentVolume (disk), so data survives Pod restarts.

---

### 🧠 Summary

- **apiVersion/kind** → What type of object.
- **metadata** → Name + namespace.
- **spec.replicas** → How many Pods to run.
- **selector/template** → Which Pods belong to this Deployment.
- **containers** → What image to run, what port to expose.
- **envFrom** → Configs + Secrets injected.
- **volumeMounts/volumes** → Persistent storage attached.

---

👉 Would you like me to now do the same **line‑by‑line breakdown for the Service manifest** (ClusterIP + NodePort), so you see how traffic flows into these Pods?
I see where your confusion comes from — the **nested `spec` sections** and the repeated `app: account` labels can look overwhelming at first. Let’s untangle it step by step.

---

### 🧩 Why there are multiple `spec` blocks

- **Deployment spec**: The outer `spec` belongs to the Deployment itself. It describes _how many Pods to run_ and _how to select them_.
- **Pod template spec**: Inside the Deployment, there’s a `template` section. That’s literally the “blueprint” for each Pod. It has its own `spec` because Pods themselves need details (containers, volumes, etc.).

So:

- Outer `spec` → Deployment’s instructions (replicas, selector).
- Inner `spec` → Pod’s instructions (containers, images, ports, volumes).

---

### 🧩 Why `app: account` appears multiple times

This is about **labels and selectors**:

1. **Deployment selector**:

```yaml
selector:
  matchLabels:
    app: account
```

➡️ The Deployment says: _I will manage Pods that have the label `app=account`._

2. **Pod template labels**:

```yaml
template:
  metadata:
    labels:
      app: account
```

➡️ Every Pod created by this Deployment will automatically get the label `app=account`.

3. **Service selector** (in a separate Service manifest):

```yaml
selector:
  app: account
```

➡️ The Service says: _I will send traffic to Pods that have the label `app=account`._

---

### 🧠 Why this repetition matters

- It’s not accidental duplication — it’s **how Kubernetes links objects together**.
- The Deployment uses the label to know which Pods belong to it.
- The Service uses the same label to know which Pods to route traffic to.
- The Pod template sets the label so everything matches up.

Think of it like a **tag system**:

- Deployment says: “I manage Pods tagged `app=account`.”
- Service says: “I send traffic to Pods tagged `app=account`.”
- Pod template says: “Every Pod I create will be tagged `app=account`.”

That’s why you see `app: account` repeated — it’s the glue that ties Deployment, Pods, and Services together.

---

👉 Would you like me to **draw a small diagram** showing how the label `app=account` connects Deployment → Pods → Service, so you can visually see why the repetition is necessary?

![bco.2b85f020-88a9-4d4c-8a11-cd0420326f7a.png](.assets/obsidian-1796022676920/Interview-notes-KUBERNETES-BCO.2b85f020-88a9-4d4c-8a11-cd0420326f7a.png)

Here’s the diagram that explains a **Deployment manifest visually** — showing how the outer `spec`, inner `spec`, labels, Pod template, and Service all connect together.

🔗 [View Deployment explained diagram](https://copilot.microsoft.com/th/id/BCO.2b85f020-88a9-4d4c-8a11-cd0420326f7a.png)

---

### 🧠 How to read this diagram

- **Deployment section (top left)**
    
    - Defines the object type (`apiVersion`, `kind`, `metadata`).
    - Outer `spec` says: _Run 3 replicas_ and _manage Pods with label `app=account`_.
- **Pod Template section (middle)**
    
    - Inner `spec` is the Pod blueprint.
    - It defines containers, images, ports, environment variables, and volumes.
    - Labels (`app=account`) are applied here so Pods match the Deployment and Service.
- **Pods (right side)**
    
    - The Deployment creates 3 Pods (replicas).
    - Each Pod runs the `account-service:latest` image, listens on port 8080, and mounts `/data/db`.
- **Service (bottom)**
    
    - Uses the same label (`app=account`) to find Pods.
    - Routes traffic to them via ClusterIP/NodePort.
- **Persistent Storage (bottom right)**
    
    - PVC/PV ensures data survives Pod restarts.

---

So the repetition of `app: account` is intentional — it’s the **linking mechanism** between Deployment → Pods → Service.

Would you like me to now **expand this diagram to include NodePort and Ingress flow**, so you can see how external clients reach these Pods through Services?