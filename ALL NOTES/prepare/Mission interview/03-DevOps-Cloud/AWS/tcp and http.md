---
notion_page_id: 3f5db6aa-17a8-813b-977b-d2c953f664d3
---
Perfect — this is **the core networking confusion**, so let’s reset everything and explain it **from absolute zero**.  
No AWS for a minute. Just **what HTTP and TCP ports actually are**.

---

## First: what is a PORT? (forget HTTP/TCP for 30 seconds)

Imagine **one computer = one building** 🏢  
Inside the building are **many rooms**.

Each **room number = a PORT**.

So:

- IP address → which building
    
- Port number → which room
    

Example:

```
10.0.1.15:8080
```

Means:

> “Go to building 10.0.1.15, room 8080”

---

## Now: what is TCP?

**TCP** is:

> **A reliable delivery system**

Think:

- guarantees delivery
    
- keeps packets in order
    
- resends if lost
    

Like:

> 📦 Courier service with tracking & signature

Most internet apps use TCP.

---

## Then: what is HTTP?

**HTTP** is:

> **A language that applications speak**

It’s a set of rules like:

```
GET /index.html
POST /login
```

Important:

> **HTTP runs ON TOP OF TCP**

So:

```
HTTP → uses TCP → uses IP
```

---

## Stack it visually (this is important)

```
HTTP  (rules for web communication)
TCP   (reliable transport)
IP    (finding the machine)
```

---

## Why “HTTP port 80”?

Because by convention:

- **HTTP → port 80**
    
- **HTTPS → port 443**
    

Browsers assume:

```
http://example.com  → port 80
https://example.com → port 443
```

You _can_ run HTTP on any port, but 80 is the default.

---

## Why backend uses “TCP 8080” then?

Your backend app:

- listens on **port 8080**
    
- speaks **HTTP**
    
- but SG doesn’t inspect HTTP
    

So at firewall level:

```
Allow TCP traffic on port 8080
```

That’s why it’s called **Custom TCP**.

---

## Important mental rule 🧠

> **Ports belong to TCP/UDP, not HTTP**

HTTP just _chooses_ a port.

---

## Real example (step by step)

You open a website:

```
http://myapp.com
```

What happens:

1. Browser uses **HTTP**
    
2. HTTP uses **TCP**
    
3. TCP connects to **port 80**
    
4. Server replies
    

---

## Another example (backend)

ALB forwards request:

```
HTTP request
over TCP
to EC2:8082
```

So SG rule:

```
TCP 8082 from ALB SG
```

---

## Common ports (just to recognize)

|Port|Usually used for|
|---|---|
|80|HTTP|
|443|HTTPS|
|22|SSH|
|3306|MySQL|
|5432|PostgreSQL|
|8080|Web apps|
|6379|Redis|

---

## One analogy to lock it in 🔒

- **IP** = phone number
    
- **Port** = extension
    
- **TCP** = reliable phone call
    
- **HTTP** = language spoken on the call
    

---

## One-line takeaway (burn this in 🔥)

> **HTTP is what is said, TCP is how it’s delivered, and the port is where it enters.**

If you want next:

- UDP vs TCP (gaming vs web)
    
- HTTPS vs HTTP
    
- how ALB terminates HTTPS
    
- why health checks use HTTP
    

Just say it 😄