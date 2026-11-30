---
notion_page_id: 3f5db6aa-17a8-8127-acac-d1ee069bece2
---
Got it 👍 You’re asking for **separate Mermaid diagrams for each load balancing algorithm** so that you can use them one by one (instead of a giant single diagram that gave errors).

Here’s a clean set for each algorithm:



### 1. Round Robin

```mermaid
flowchart TD
    Client1 --> LB[Load Balancer]
    Client2 --> LB
    Client3 --> LB

    LB --> S1[Server1]
    LB --> S2[Server2]
    LB --> S3[Server3]

    note[Round Robin: Requests go 1→2→3, then repeat]
```

📌 **If 10 requests come:**  
Order → S1, S2, S3, S1, S2, S3, S1, S2, S3, S1

- Server1 = 4 requests
    
- Server2 = 3 requests
    
- Server3 = 3 requests
    

---

### 2. Least Connections

```mermaid
flowchart TD
    Client1 --> LB[Load Balancer]
    Client2 --> LB

    LB --> S1[Server1: 2 conns]
    LB --> S2[Server2: 1 conn]
    LB --> S3[Server3: 0 conns]

    note[Least Connections: Next request goes to server with fewest connections]
```

📌 **If 10 requests come (assuming new servers start empty):**  
Requests will go to whichever server currently has the least active requests, so distribution may be uneven. Example:

- If requests last long, server3 gets first → then server2 → then server1, etc.
    

---

### 3. Least Response Time

```mermaid
flowchart TD
    Client1 --> LB[Load Balancer]
    Client2 --> LB

    LB --> S1[Server1: resp200ms]
    LB --> S2[Server2: resp80ms]
    LB --> S3[Server3: resp150ms]

    note[Least Response Time: Requests go to server with fastest average response]
```

📌 **If 10 requests come:**

- Server2 (80ms) will take most requests until load increases.
    
- Server1 and Server3 will only get requests if their response time improves relative to S2.
    

---

### 4. IP Hash

```mermaid
flowchart TD
    Client1[IP_192_168_1_10] --> LB[Load Balancer]
    Client2[IP_192_168_1_20] --> LB
    Client3[IP_192_168_1_30] --> LB

    LB --> S1[Server1]
    LB --> S2[Server2]
    LB --> S3[Server3]

    note[IP Hash: Same client IP always mapped to same server]
```

📌 **If 10 requests come from 3 clients:**

- Client1 → always Server1
    
- Client2 → always Server2
    
- Client3 → always Server3  
    (Sticky sessions per IP).
    

---

### 5. Weighted Round Robin

```mermaid
flowchart TD
    Client1 --> LB[Load Balancer]
    Client2 --> LB

    LB -->|Weight3| S1[Server1]
    LB -->|Weight2| S2[Server2]
    LB -->|Weight1| S3[Server3]

    note[Weighted RR: Servers get requests based on weights]
```

📌 **If 10 requests come:**

- S1 (weight 3) → gets 5 requests
    
- S2 (weight 2) → gets 3 requests
    
- S3 (weight 1) → gets 2 requests
    

---

### 6. Random

```mermaid
flowchart TD
    Client1 --> LB[Load Balancer]
    Client2 --> LB
    Client3 --> LB

    LB --> S1[Server1]
    LB --> S2[Server2]
    LB --> S3[Server3]

    note[Random: Requests distributed randomly across servers]
```

📌 **If 10 requests come:**  
Distribution may be uneven, e.g.

- S1 = 2
    
- S2 = 5
    
- S3 = 3  
    (or any random combination).
    

---

👉 Nanna, do you also want me to make a **side-by-side table** showing exactly how the **10 requests are distributed** for each algorithm (Round Robin, Weighted, etc.)? That way you can compare them at a glance.