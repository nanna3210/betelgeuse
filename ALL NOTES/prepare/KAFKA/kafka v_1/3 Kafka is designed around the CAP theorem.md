---
notion_page_id: 3f5db6aa-17a8-81fa-a653-cbd81d9ed40c
---
**Kafka is designed around the CAP theorem as a partition‑tolerant system that can be tuned toward either consistency or availability depending on configuration. By default, Kafka emphasizes partition tolerance and availability, but with settings like `acks=all` and in‑sync replicas, it can lean toward stronger consistency at the cost of availability.**

---

## 🔑 CAP Theorem Refresher

- **Consistency (C)** → Every read gets the most recent write or an error.
- **Availability (A)** → Every request gets a response, but it may not be the latest data.
- **Partition Tolerance (P)** → System continues to operate despite network partitions.

In distributed systems, **P is non‑negotiable** because network partitions are inevitable. So the trade‑off is always between **C vs A**.

---

## 📊 Kafka’s Approach to CAP

|CAP Property|Kafka’s Behavior|Configurations That Influence It|
|---|---|---|
|**Partition Tolerance (P)**|Always prioritized. Kafka is distributed across brokers and must handle network partitions.|Built into design (replication, leader election).|
|**Consistency (C)**|Achievable with strict settings. Producers can require acknowledgments from all in‑sync replicas (`acks=all`). Consumers read only committed data from leaders.|`acks=all`, ISR (in‑sync replicas), min.insync.replicas.|
|**Availability (A)**|Kafka can favor availability by allowing writes even if some replicas are lagging. This ensures the system stays responsive but risks stale data.|`acks=1` or `acks=0`, leader election to less‑than‑fully‑synced replicas.|

---

## ⚙️ Practical Implications

- **High Consistency Mode**:
    
    - Use `acks=all` and require multiple in‑sync replicas.
    - Safer for financial transactions, critical logs.
    - Trade‑off: If replicas lag or a leader fails, Kafka may reject writes → reduced availability.
- **High Availability Mode**:
    
    - Use `acks=1` (leader only) or `acks=0` (fire‑and‑forget).
    - Keeps system responsive even during broker failures.
    - Trade‑off: Consumers may read stale or incomplete data.

---

## 🧩 Example

- **Banking system** → Needs consistency. If a debit is written, all replicas must confirm before acknowledging.
- **IoT telemetry** → Needs availability. Sensor data should keep flowing even if some replicas lag; occasional stale reads are acceptable.

---

## ⚠️ Risks & Trade‑offs

- **Consistency focus** → Higher latency, possible downtime during failover.
- **Availability focus** → Risk of data loss or stale reads if a leader fails before replicas catch up.
- **Partition tolerance** → Always guaranteed, but the balance between C and A depends on configuration.

---

## ⚙️ Analogy

Think of Kafka as a **distributed notebook**:

- Partition tolerance → Even if some notebooks are disconnected, Kafka keeps writing.
- Consistency → Everyone must copy the same notes before the teacher moves on.
- Availability → The teacher keeps writing even if some students haven’t caught up.

---

**In short:** Kafka is **partition‑tolerant by design** and lets you choose between stronger **consistency** or higher **availability** depending on your workload.

👉 Nav, would you like me to sketch a **Mermaid diagram showing Kafka producers → brokers → replicas, with arrows highlighting how different `acks` settings tilt toward consistency vs availability**? That would make the CAP trade‑off visually clear.