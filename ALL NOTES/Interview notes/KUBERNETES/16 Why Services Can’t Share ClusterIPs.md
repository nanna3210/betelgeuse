---
notion_page_id: 3f5db6aa-17a8-812e-8cb9-c3cbea943257
---
You’re absolutely right to notice that — **each Service in Kubernetes gets its own unique ClusterIP**.

Here’s the key detail:

- A **ClusterIP** is assigned per **Service object**, not shared across multiple Services.
- So if you have `account-service` and `loan-service`, they will each get **different ClusterIPs** (e.g., `10.96.12.34` for account, `10.96.45.67` for loan).
- This uniqueness ensures that traffic is routed correctly to the right set of Pods.

---

## 🧩 Why Services Can’t Share ClusterIPs

- **ClusterIP = stable virtual IP for one Service.**
- If two Services had the same ClusterIP, kube‑proxy wouldn’t know which Pods to forward traffic to.
- Instead, each Service has its own ClusterIP, and DNS inside the cluster resolves names like:
    - `account-service.default.svc.cluster.local` → `10.96.12.34`
    - `loan-service.default.svc.cluster.local` → `10.96.45.67`

---

## 📊 Example

```yaml
apiVersion: v1
kind: Service
metadata:
  name: account-service
spec:
  selector:
    app: account
  ports:
  - port: 8080
    targetPort: 8080
  type: ClusterIP
---
apiVersion: v1
kind: Service
metadata:
  name: loan-service
spec:
  selector:
    app: loan
  ports:
  - port: 8080
    targetPort: 8080
  type: ClusterIP
```

- `account-service` → ClusterIP: `10.96.12.34`
- `loan-service` → ClusterIP: `10.96.45.67`

Both are unique, but Pods inside the cluster can reach them by **DNS name** instead of memorizing IPs.

---

## ⚠️ Special Case

- **Headless Service (`ClusterIP: None`)** → no ClusterIP at all, DNS resolves directly to Pod IPs.
- Useful for StatefulSets (databases) where each Pod needs direct addressing.

---

👉 So: **every Service normally gets its own ClusterIP, unless you explicitly make it headless.**

Would you like me to draw a **diagram showing multiple Services (account, loan, payment) each with their own ClusterIP, connected to their Pods and databases**? That would make the uniqueness of ClusterIPs visually clear.