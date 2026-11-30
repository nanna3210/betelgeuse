---
notion_page_id: 3f5db6aa-17a8-8123-9a84-f30c8ddd3ead
---
Perfect topic, Nanna 🔐

Let’s break down **symmetric vs asymmetric cryptography** in a clear, practical way (with examples you’ll actually relate to as a developer 👩‍💻).

---

## ⚖️ 1️⃣ Symmetric Cryptography (Shared Key)

### 🧠 Definition:

Symmetric cryptography uses **one single key** for both:

- **Encryption** (locking the message 🔒)
    
- **Decryption** (unlocking the message 🔓)
    

That same key must be **shared secretly** between sender and receiver.

---

### 🧩 Example:

```text
Key: "mySecret123"

Encrypt("hello", mySecret123) → "Xk9%a!"
Decrypt("Xk9%a!", mySecret123) → "hello"
```

🧍Sender and receiver **both know the same key** — if anyone else gets that key, security is broken.

---

### ⚙️ Common Algorithms

- AES (Advanced Encryption Standard)
    
- DES / 3DES
    
- Blowfish
    
- ChaCha20
    

---

### ✅ Advantages

- **Very fast** 🔥 (used for encrypting large data)
    
- Simple to implement
    

### ❌ Disadvantages

- **Key distribution problem** → how to share the key securely?
    
- **Less scalable** → each pair of users needs their own shared key
    

---

### 📦 Real-world Use

- Encrypting data at rest (files, databases)
    
- HTTPS (for data transfer after handshake)
    
- Disk encryption (BitLocker, AES)
    

---

## ⚖️ 2️⃣ Asymmetric Cryptography (Public/Private Key)

### 🧠 Definition:

Asymmetric cryptography uses **two keys**:

- **Public Key** (shared openly 📨)
    
- **Private Key** (kept secret 🔒)
    

Anything encrypted with one key can only be decrypted with the **other**.

---

### 🧩 Example:

```text
Public key → encrypts
Private key → decrypts
```

If you encrypt a message using someone’s **public key**,  
only their **private key** can decrypt it.

---

### ⚙️ Common Algorithms

- RSA (Rivest–Shamir–Adleman)
    
- ECC (Elliptic Curve Cryptography)
    
- DSA (Digital Signature Algorithm)
    

---

### ✅ Advantages

- **No need to share secret keys** publicly
    
- Enables **digital signatures**
    
- **More secure** for key exchange and identity verification
    

### ❌ Disadvantages

- **Slower** 🐢 than symmetric encryption
    
- **More CPU intensive**
    

---

### 📦 Real-world Use

- HTTPS (used during TLS handshake for secure key exchange)
    
- SSH authentication
    
- JWT signing
    
- Email encryption (PGP/GPG)
    
- Blockchain wallets (public/private keys)
    

---

## 🧩 🔄 How They Work Together in Practice

In modern systems (like HTTPS, JWT, or payment APIs), both are **used together**:

1. **Asymmetric** cryptography (RSA/ECC) → used to securely exchange a symmetric session key.
    
2. **Symmetric** cryptography (AES) → used afterward for fast, ongoing data encryption.
    

So you get the **best of both worlds** 💪  
Secure key exchange 🔒 + High-speed encryption ⚡

---

## 🧮 Quick Comparison Table

|Feature|Symmetric|Asymmetric|
|---|---|---|
|Keys Used|One shared key|Public key + Private key|
|Speed|Fast|Slow|
|Security|Depends on key secrecy|More secure for transmission|
|Key Distribution|Hard to share securely|Easy (public key can be shared)|
|Example Algorithms|AES, DES|RSA, ECC|
|Common Use|Encrypting data|Key exchange, signatures|

---

Would you like me to show how **HTTPS uses both symmetric and asymmetric cryptography step-by-step** (like what happens during SSL/TLS handshake)?