---
notion_page_id: 3f5db6aa-17a8-813c-9534-e541931fe5fd
---
Ah! Now we’re talking about **Spring Cloud Config Server’s built-in encryption/decryption support** — this is a really powerful feature for managing secrets like passwords, API keys, or emails in your config files. I’ll explain this **step by step** with examples and all the keys/details.

---

## 1️⃣ How Spring Boot Config Server Provides Encryption

Spring Cloud Config Server can **encrypt/decrypt property values** stored in Git, local files, or any supported backend.

- You add the dependency:
    

```xml
<dependency>
    <groupId>org.springframework.cloud</groupId>
    <artifactId>spring-cloud-starter-config</artifactId>
</dependency>
```

- The server can be configured with a **symmetric key** (AES) or **asymmetric keys** (RSA) for encrypting/decrypting values.
    
- Encrypted values are written in the config files as:
    

```
my-secret: "{cipher}ENCRYPTED_STRING_HERE"
```

When a client fetches `/accounts,prod`, the config server automatically **decrypts** the `{cipher}` values.

---

## 2️⃣ Symmetric Key Encryption Example

### Step 1: Configure Config Server

In `configserv/application.yml`:

```yaml
server:
  port: 8071

spring:
  application:
    name: configserv
  profiles:
    active: native
  cloud:
    config:
      server:
        native:
          search-locations: classpath:/config
  encrypt:
    key: mysecretkey123456 # symmetric AES key (16, 24, 32 bytes)
```

> The `spring.encrypt.key` is your **AES symmetric key**.

---

### Step 2: Encrypt values

You can use **Config Server’s `/encrypt` endpoint**.

Run Config Server, then:

```bash
curl -X POST http://localhost:8071/encrypt -d "my-email=smitha@eazybank.com"
```

You’ll get back a value like:

```
{cipher}U2FsdGVkX1+u3p9C7H8p9a...
```

Similarly for a password:

```bash
curl -X POST http://localhost:8071/encrypt -d "my-password=nanna32100"
```

---

### Step 3: Use encrypted value in config

In `accounts-prod.yml`:

```yaml
accounts:
  email: "{cipher}U2FsdGVkX1+u3p9C7H8p9a..."
  password: "{cipher}U2FsdGVkX1+2H4q3G7x2Q=="
```

---

### Step 4: Decrypt automatically

When the **accounts service** fetches the config from Config Server:

```yaml
spring:
  application:
    name: accounts
  config:
    import: optional:configserver:http://localhost:8071
```

- The `{cipher}` value is automatically **decrypted** by the Config Server.
    
- Your service will get:
    

```yaml
accounts:
  email: "smitha@eazybank.com"
  password: "nanna32100"
```

---

## 3️⃣ Asymmetric Key Encryption (RSA)

Instead of a single AES key, you can use **RSA public/private keys**:

- **Private key** stored only on the Config Server for decryption
    
- **Public key** used for encryption anywhere
    

### Step 1: Configure RSA keys

Generate keys:

```bash
openssl genrsa -out private.pem 2048
openssl rsa -in private.pem -pubout -out public.pem
```

In `application.yml`:

```yaml
spring:
  cloud:
    config:
      server:
        encrypt:
          key-store:
            location: classpath:keystore.jks
            password: changeit
            alias: mykey
```

> You store private/public key in a JKS keystore and Spring will handle encrypt/decrypt.

### Step 2: Encrypt using public key

```bash
curl -X POST http://localhost:8071/encrypt -d "my-password=nanna32100"
```

- Config Server returns `{cipher}ENCRYPTED_VALUE`
    
- Only Config Server can decrypt using the private key
    

---

## 4️⃣ Example `accounts-prod.yml` with encrypted properties

```yaml
accounts:
  email: "{cipher}U2FsdGVkX1+abc123..."   # encrypted email
  password: "{cipher}U2FsdGVkX1+xyz456..." # encrypted password
```

- `spring.cloud.config.server.encrypt.key` (AES) or RSA private key handles decryption.
    
- Your clients **never see the key**; only Config Server decrypts values on fetch.
    

---

## 5️⃣ Test locally

- Start Config Server
    
- Hit actuator `/env` or fetch `/accounts,prod` from your client service:
    

```bash
curl http://localhost:8071/accounts,prod
```

You should see **decrypted values** in JSON automatically.

---

## 6️⃣ Tips / Best Practices

1. **Never store plain secrets in Git** — always encrypt.
    
2. Use **symmetric AES key** for simplicity, RSA for production with public key encryption.
    
3. For AES: key length must be **16, 24, or 32 bytes**.
    
4. For RSA: store private key **securely on server**, public key for encrypting values.
    
5. Use **actuator endpoints** `/encrypt` and `/decrypt` for testing.
    

---

If you want, I can make a **full working example** for your `accounts-prod.yml` with **email and password encrypted**, including the curl commands and resulting JSON from Config Server.

Do you want me to do that?