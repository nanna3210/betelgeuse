---
notion_page_id: 3f5db6aa-17a8-8156-97cb-f3c9fd86d2ff
---
**Symmetric encryption** is one of the most fundamental types of encryption in cybersecurity, where **the same key is used for both encryption and decryption** of data.

---

### 🔐 **What is Symmetric Encryption?**

> A method of encryption where the **same secret key** is used by both the sender and the receiver to **encrypt** and **decrypt** data.

---

### 🧠 **How It Works**

1. The sender encrypts plaintext using a secret key → gets ciphertext.
    
2. The ciphertext is sent to the receiver.
    
3. The receiver decrypts the ciphertext using the **same key** to retrieve the original plaintext.
    

```
Plaintext → [Encryption Key] → Ciphertext → [Same Key] → Plaintext
```

---

### 🔑 **Common Symmetric Encryption Algorithms**

|Algorithm|Description|
|---|---|
|**AES** (Advanced Encryption Standard)|Most widely used today; secure and fast|
|**DES** (Data Encryption Standard)|Obsolete now due to small key size (56 bits)|
|**3DES** (Triple DES)|More secure than DES, but slower|
|**Blowfish** / **Twofish**|Used in some legacy systems; fast|
|**RC4** / **RC5** / **RC6**|Stream and block ciphers; RC4 is now insecure|

---

### ✅ **Advantages**

- **Fast and efficient** for encrypting large amounts of data.
    
- **Less computationally intensive** than asymmetric encryption.
    
- Simpler algorithm designs.
    

---

### ❌ **Disadvantages**

- **Key distribution problem**: Securely sharing the secret key between parties is hard.
    
- **Scalability issues**: For _n_ users to communicate securely, you need `n(n-1)/2` unique keys.
    
- **No non-repudiation**: Since both sender and receiver use the same key, you can't prove who sent the data.
    

---

### 🛡️ **Use Cases**

- **Disk encryption** (e.g., BitLocker, FileVault)
    
- **Encrypting files and backups**
    
- **VPNs** and **secure messaging** (e.g., Signal uses symmetric encryption internally after key exchange)
    
- **TLS/SSL** (symmetric encryption is used after an initial asymmetric key exchange)
    

---

### 🔄 **Example: AES in Action (Pseudocode)**

```java
SecretKey key = generateSecretKey();
String plaintext = "Hello, Nanna!";
String ciphertext = encrypt(plaintext, key);
String decryptedText = decrypt(ciphertext, key);
```

---

Want a real coding example using Java or Python? Or want to compare symmetric vs. asymmetric encryption?