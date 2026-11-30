---
notion_page_id: 3f5db6aa-17a8-81b6-8769-fc69e6c0d4b1
---
Nice, you’re connecting the dots now 😄  
Let’s answer this **clean + practical**.

---

## Short answer

**A LOT of protocols use TCP.**  
Basically anything that needs **reliability**.

---

## First, remember the stack 🧠

```
Application Protocol
↓
TCP
↓
IP
```

So these protocols **sit on top of TCP**.

---

## Most common protocols that use TCP

### 🌐 Web & APIs

|Protocol|Default Port|
|---|---|
|HTTP|80|
|HTTPS|443|
|WebSocket|80 / 443|
|gRPC|443|

---

### 🔐 Remote access / admin

|Protocol|Port|
|---|---|
|SSH|22|
|Telnet|23 (old, insecure)|
|RDP|3389|

---

### 📧 Email

|Protocol|Port|
|---|---|
|SMTP|25|
|POP3|110|
|IMAP|143|

---

### 🗄️ Databases

|Protocol|Port|
|---|---|
|MySQL|3306|
|PostgreSQL|5432|
|MongoDB|27017|
|Oracle|1521|
|MS SQL|1433|

---

### 📁 File transfer

|Protocol|Port|
|---|---|
|FTP|21|
|FTPS|990|
|SFTP (over SSH)|22|

---

### 🔧 Infrastructure / DevOps

|Protocol|Port|
|---|---|
|DNS (TCP fallback)|53|
|LDAP|389|
|LDAPS|636|
|Kubernetes API|6443|
|Docker API|2375 / 2376|

---

### 📡 Messaging & queues

|Protocol|Port|
|---|---|
|AMQP (RabbitMQ)|5672|
|MQTT|1883|
|Kafka|9092|

---

## Why do all these use TCP?

Because TCP gives:

- guaranteed delivery
    
- correct order
    
- retransmission on loss
    
- congestion control
    

Perfect for:

- logins
    
- money
    
- files
    
- APIs
    
- databases
    

---

## Quick contrast: who does NOT use TCP?

### UDP-based protocols (just so you know)

|Protocol|Why UDP|
|---|---|
|DNS (mostly)|faster|
|VoIP|real-time|
|Video streaming|no waiting|
|Online gaming|low latency|

---

## AWS tie-in (light)

- ALB → **HTTP/HTTPS over TCP**
    
- NLB → raw **TCP / UDP**
    
- SG rules → **TCP or UDP only**
    

---

## One-line takeaway 🔥

> **If data must arrive correctly, in order, and complete — it almost always uses TCP.**

If you want:

- deep TCP vs UDP comparison
    
- why HTTP/3 uses UDP
    
- when NLB is better than ALB
    
- how TLS fits into TCP
    

Just say it 😄
Got you 👍  
Here’s a **simple Mermaid diagram** that shows **HTTP, TCP, ports, ALB, and backend services** all together.

```mermaid
flowchart LR
    User[User Browser] -->|HTTP :80| ALB[Application Load Balancer]

    ALB -->|TCP :8080| App1[Backend Service 1]
    ALB -->|TCP :8081| App2[Backend Service 2]
    ALB -->|TCP :8082| App3[Backend Service 3]
    ALB -->|TCP :8083| App4[Backend Service 4]
    ALB -->|TCP :8084| App5[Backend Service 5]
```

### How to read this (noob-friendly)

- **HTTP :80** → what users speak to the ALB
    
- **ALB** → traffic manager
    
- **TCP :808x** → internal ports where backend apps listen
    
- Security Groups enforce this exact flow 🔒
    

### Mental model

```
User talks HTTP
ALB listens on 80
ALB forwards via TCP
Apps listen on 8080–8084
```

If you want, I can:

- add **security groups** into this diagram
    
- show **public vs private subnet**
    
- show **HTTPS (443) termination**
    
- convert this to **AWS interview-style diagram**
    

Just say 😄