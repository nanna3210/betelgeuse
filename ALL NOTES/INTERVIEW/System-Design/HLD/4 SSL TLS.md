---
notion_page_id: 3f5db6aa-17a8-8193-85aa-f429b3f6bcf9
---
Good question 👍

No, **SSL** (Secure Sockets Layer) and **TLS** (Transport Layer Security) are **not encryption techniques** themselves.  
They are **security protocols** that **use encryption techniques** to secure communication over a network (like the internet).

### 🔑 Breakdown:

- **Encryption technique** = The actual algorithm (like AES, RSA, ECC, ChaCha20).
    
- **SSL/TLS** = A **protocol** that defines how to use those algorithms for:
    
    1. **Encryption** (protect data from eavesdropping)
        
    2. **Authentication** (verify the identity of server/client using certificates)
        
    3. **Integrity** (ensure data is not modified in transit, using MAC/HMAC).
        

### 📌 Example

- When you open `https://example.com`, your browser uses **TLS** (modern replacement of SSL).
    
- TLS internally uses **RSA/ECDSA** for key exchange, and **AES** or **ChaCha20** for encrypting the actual data.
    

👉 So you can say:

- **SSL/TLS = security protocols**
    
- **AES, RSA, etc. = encryption techniques used inside those protocols**
    

Do you want me to also give you a **step-by-step flow of how TLS handshake works** (how encryption keys are exchanged before secure data transfer starts)?