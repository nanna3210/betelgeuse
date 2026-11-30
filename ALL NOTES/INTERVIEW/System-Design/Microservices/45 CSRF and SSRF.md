---
notion_page_id: 3f5db6aa-17a8-815d-a1f0-c851fedb850c
---
Excellent question, Nanna 👏 — **CSRF** and **SSRF** sound similar but are _completely different types_ of web security vulnerabilities.

Let’s break it down simply 👇

---

## 🛡️ **CSRF — Cross-Site Request Forgery**

### 🔍 **Meaning**

- An attacker **tricks a logged-in user** into making a **malicious request** to a website **where they are already authenticated**.
    
- It **exploits the user’s session** and **trust that the website has in the user’s browser**.
    

### 💥 **Example**

You are logged into your bank account on one tab.  
Then you visit a malicious website that silently sends a **money transfer request** to your bank (using your stored session cookie).

✅ You didn’t click "Transfer" on your bank site,  
❌ But the bank server still receives a _legitimate request from your browser_ (because cookies are automatically included).

**Result:** Money transferred without your consent.

### 🧩 **Key Points**

|Concept|Description|
|---|---|
|Target|The **user/victim**|
|Attack surface|**Browser** sends malicious requests|
|Exploits|**User’s session** and **site trust**|
|Prevention|CSRF Tokens, SameSite cookies, disabling automatic credential sending on unsafe methods|

---

## 🌐 **SSRF — Server-Side Request Forgery**

### 🔍 **Meaning**

- Attacker tricks the **server** into making a **request** (HTTP, DNS, etc.) to **internal or external systems** that **the attacker shouldn’t have access to**.
    
- It **exploits the server’s trust** in its internal network.
    

### 💥 **Example**

A web app lets users enter a URL to fetch data from it (say, a product image).  
If the app fetches that URL directly, an attacker could input:

```
http://localhost:8080/admin
```

or

```
http://169.254.169.254/latest/meta-data
```

This makes the **server itself** access internal or private resources.

**Result:** Attacker gets sensitive data or internal access.

### 🧩 **Key Points**

|Concept|Description|
|---|---|
|Target|The **server**|
|Attack surface|**Server making outbound requests**|
|Exploits|**Server’s trust** in internal network|
|Prevention|Whitelisting URLs, validating inputs, blocking internal IP ranges|

---

## ⚔️ Summary Table

|Feature|**CSRF**|**SSRF**|
|---|---|---|
|Full Form|Cross-Site Request Forgery|Server-Side Request Forgery|
|Target|User (via browser)|Server|
|Exploits|User session & browser trust|Server’s network trust|
|Origin of attack|Attacker’s webpage or email|Attacker’s crafted request (URL, API input)|
|Goal|Make the user perform unwanted actions|Make the server request internal/external resources|
|Protection|CSRF tokens, SameSite cookies|Input validation, allow-list URLs, block internal IPs|

---

Would you like me to make a **simple visual diagram** showing how both attacks work step-by-step (browser ↔ server ↔ attacker)? It really helps to understand the flow.