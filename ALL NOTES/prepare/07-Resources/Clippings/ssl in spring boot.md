---
notion_page_id: 3f5db6aa-17a8-81b3-9038-efba9e9f4557
---
Great question! Setting up **asymmetric encryption with SSL** (TLS technically) between an Angular frontend (`localhost:4200`) and a Spring Boot backend (`localhost:8080`) is all about **enabling HTTPS** (SSL) on the backend and optionally securing the frontend.

### 🔐 TL;DR: You’ll secure communication using HTTPS on port `8080`, and let Angular make API requests over `https://localhost:8080`.

---

## ✅ Step-by-Step: Implement SSL in Your Setup

---

### 1. **Generate a Self-Signed SSL Certificate**

You can generate a self-signed certificate using the `keytool` (comes with JDK):

```bash
keytool -genkeypair -alias mycert -keyalg RSA -keysize 2048 \
  -storetype PKCS12 -keystore keystore.p12 \
  -validity 3650 -storepass changeit
```

- `keystore.p12`: the generated keystore file.
    
- `storepass`: changeit (or use your own).
    

---

### 2. **Configure Spring Boot to Use SSL**

In your `application.yml` or `application.properties`, add:

```yaml
server:
  port: 8443
  ssl:
    enabled: true
    key-store: classpath:keystore.p12
    key-store-password: changeit
    key-store-type: PKCS12
    key-alias: mycert
```

> ⛳ **Note:** You’ll need to put `keystore.p12` in your `/resources` directory.

---

### 3. **Update Angular to Call HTTPS API**

In your Angular service or environment config:

```ts
// environment.ts
export const environment = {
  production: false,
  apiUrl: 'https://localhost:8443'
};
```

---

### 4. **Bypass HTTPS Certificate Errors (for development)**

Since it's self-signed, your browser will show a warning. You can **click "Proceed anyway"** in the browser for dev.

For production, you should use a certificate from **Let's Encrypt** or a trusted CA.

---

### 5. **Enable CORS in Spring Boot (If Frontend & Backend on Different Ports)**

Add a CORS policy in your controller or globally:

```java
@Bean
public WebMvcConfigurer corsConfigurer() {
  return new WebMvcConfigurer() {
    @Override
    public void addCorsMappings(CorsRegistry registry) {
      registry.addMapping("/**")
              .allowedOrigins("https://localhost:4200")
              .allowedMethods("*");
    }
  };
}
```

---

### 6. (Optional) **Use HTTPS for Angular too**

To run Angular with HTTPS:

```bash
ng serve --ssl true --ssl-key /path/to/key.pem --ssl-cert /path/to/cert.pem --port 4200
```

You can use `openssl` to create key and cert for that, if needed.

---

## 🔐 What’s Encrypted?

With SSL/TLS:

- Your browser and backend communicate over **HTTPS** using **asymmetric encryption** (public/private key exchange) to establish a **secure session** (symmetric encryption).
    
- Angular doesn't need to implement encryption—**HTTPS takes care of it**.
    

---

Let me know if you want to see how to create a `key.pem` and `cert.pem` for Angular too!