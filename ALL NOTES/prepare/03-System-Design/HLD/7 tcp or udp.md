---
notion_page_id: 3f5db6aa-17a8-812f-be41-d5619514989f
---
Excellent question ⚡ — this is where networking gets really interesting.  
The answer is: **Yes, a single application/system can use both TCP and UDP at the same time**, but **not for the same individual connection**.

---

## 🔑 Why?

- **TCP** and **UDP** are two _different transport protocols_.
    
- A single connection (socket) can only use one of them (either TCP or UDP).
    
- But an **application** can open multiple sockets → some over TCP, some over UDP.
    

---

## 📌 Real-World Examples

### 1. **DNS (Domain Name System)**

- By default → uses **UDP** (port 53) for speed.
    
- If the response is too large ( > 512 bytes in classic DNS, or for zone transfers) → it **switches to TCP**.  
    👉 So DNS can use **UDP for queries** and **TCP for larger/more reliable transfers**.
    

---

### 2. **WebRTC (Video/Audio Calls)**

- Uses **UDP** for audio/video streams (low latency).
    
- Uses **TCP/TLS/WebSockets** for signaling or fallback when UDP fails.  
    👉 Hybrid approach.
    

---

### 3. **QUIC (used in HTTP/3)**

- Actually built on top of **UDP**, but provides reliability features like TCP.
    
- A browser can still use **TCP (HTTP/2)** and **UDP (QUIC/HTTP/3)** depending on what server supports.
    

---

### 4. **VPNs**

- Some VPNs use **TCP (OpenVPN-TCP)** for reliability.
    
- Others use **UDP (OpenVPN-UDP, WireGuard, IPSec-UDP)** for performance.
    
- Same VPN app may open **both types of sockets** for different purposes.
    

---

## ✅ Conclusion

- A **single connection** = either TCP **or** UDP.
    
- A **single application/session** = can (and often does) use **both** simultaneously for different tasks.
    

---

👉 Do you want me to draw a **visual diagram** (like side-by-side TCP+UDP sockets for one app, e.g., DNS or WebRTC) so it becomes crystal clear?

![pasted image 20260703081646.png](.assets/obsidian-1796022676920/prepare-Pasted-image-20260703081646.png)