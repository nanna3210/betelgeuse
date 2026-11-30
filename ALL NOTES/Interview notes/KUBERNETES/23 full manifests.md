---
notion_page_id: 3f5db6aa-17a8-8191-8db9-f13572e3642d
---
Here’s a **complete manifest set** for your `account-service` microservice — showing how Deployment, Service, Ingress, and PVC all fit together in Kubernetes.

---

### 🧱 Deployment (Pods + Config + Secrets + PVC)

```yaml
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

---

### 🟦 Service (ClusterIP + NodePort)

```yaml
apiVersion: v1
kind: Service
metadata:
  name: account-service
  namespace: banking-system
spec:
  selector:
    app: account
  ports:
  - port: 8080
    targetPort: 8080
    nodePort: 30080
  type: NodePort
```

- **ClusterIP**: assigned automatically (e.g., `10.96.12.34`) for internal communication.
- **NodePort**: exposes the service externally on port `30080`.

---

### 🌐 Ingress (External Routing)

```yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: banking-ingress
  namespace: banking-system
spec:
  rules:
  - host: banking.example.com
    http:
      paths:
      - path: /account
        pathType: Prefix
        backend:
          service:
            name: account-service
            port:
              number: 8080
```

- Routes external traffic from `banking.example.com/account` → `account-service`.

---

### 📦 PersistentVolumeClaim (PVC)

```yaml
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: account-pvc
  namespace: banking-system
spec:
  accessModes:
  - ReadWriteOnce
  resources:
    requests:
      storage: 5Gi
```

- Requests **5Gi** of storage for the Account DB.

---

### 🧠 Supporting Configs

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: account-config
  namespace: banking-system
data:
  DB_HOST: account-db
  FEATURE_FLAG: "true"
---
apiVersion: v1
kind: Secret
metadata:
  name: account-secret
  namespace: banking-system
type: Opaque
data:
  DB_PASSWORD: bXlwYXNzd29yZA==   # base64 encoded
```

---

✅ This set defines everything: Pods, Service (ClusterIP + NodePort), Ingress, PVC, ConfigMap, and Secret.

Would you like me to **mirror this manifest for loan-service** as well, so you can compare side‑by‑side how two microservices are defined and connected to their own databases?