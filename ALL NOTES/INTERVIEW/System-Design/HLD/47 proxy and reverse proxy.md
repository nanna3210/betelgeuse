---
notion_page_id: 3f5db6aa-17a8-81ce-9c47-d34ec9a64dcf
---
Good question 👍 Let’s break this down step by step.

---

## 🔹 What is a **Proxy**?

A **proxy server** is a middleman between a **client (you)** and the **internet/server**.

- When you request something (e.g., open a website), the request first goes to the proxy.
    
- The proxy forwards the request to the destination server, fetches the response, and sends it back to you.
    

👉 **Use cases:**

- Hide client IP (anonymity)
    
- Control access (firewalls, filtering)
    
- Cache content to improve performance
    
- Bypass restrictions
    

---

## 🔹 What is a **Reverse Proxy**?

A **reverse proxy** is a middleman between a **client (user)** and your **application/server(s)**.

- Clients don’t directly connect to your backend servers.
    
- Instead, they connect to the reverse proxy, which forwards requests to the right server.
    

👉 **Use cases:**

- Load balancing (distribute requests across servers)
    
- SSL termination (handle HTTPS at proxy, backend can use HTTP)
    
- Protect backend servers (hide internal network)
    
- Caching & compression for better performance
    

---

### 🖼️ Simple Diagram

```
Proxy (forward):
Client → Proxy → Internet/Server

Reverse Proxy:
Client → Reverse Proxy → Backend Server(s)
```

---

## 🔹 How to Enable a Proxy

### 1. **System/Browser Proxy (Forward Proxy)**

- On **Windows**:
    
    - Settings → Network & Internet → Proxy
        
    - Enter proxy IP/port.
        
- On **Linux** (temporary):
    
    ```bash
    export http_proxy="http://proxy_ip:port"
    export https_proxy="http://proxy_ip:port"
    ```
    
- For **permanent setup**, add to `~/.bashrc` or `/etc/environment`.
    

---

### 2. **Reverse Proxy with Nginx**

Nginx is very common for reverse proxy.

**Install Nginx (Linux):**

```bash
sudo apt update && sudo apt install nginx -y
```

**Basic reverse proxy config (`/etc/nginx/sites-available/myapp`):**

```nginx
server {
    listen 80;

    server_name myapp.com;

    location / {
        proxy_pass http://127.0.0.1:8080;  # backend app
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }
}
```

Enable it:

```bash
sudo ln -s /etc/nginx/sites-available/myapp /etc/nginx/sites-enabled/
sudo nginx -t
sudo systemctl restart nginx
```

Now `http://myapp.com` will forward traffic to your app on port `8080`.

---

✅ **In short:**

- **Proxy** → hides client from server.
    
- **Reverse Proxy** → hides server(s) from client, adds load balancing, SSL, etc.
    
- You can enable forward proxies in system settings, and reverse proxies usually with tools like **Nginx, Apache, HAProxy, or Traefik**.
    

---

Do you want me to also explain **how to set up a forward proxy with Squid** (popular Linux proxy software) or just stick with reverse proxy examples like Nginx?