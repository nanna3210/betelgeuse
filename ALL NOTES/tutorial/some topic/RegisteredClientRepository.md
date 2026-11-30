---
notion_page_id: 3f5db6aa-17a8-8124-a507-d76d345b0c4d
---
In **Spring Authorization Server** (used with Spring Boot 3/4), the `RegisteredClientRepository` is the **central interface for managing OAuth2 clients**. Think of it as the "database" of all applications that can connect to your authorization server.

---

## 🔑 What It Is

- **RegisteredClient** → represents a client application (like a web app, mobile app, or service) with its client ID, secret, redirect URIs, grant types, scopes, etc.
- **RegisteredClientRepository** → is the abstraction that stores and retrieves those clients.
- It’s used by the authorization server during login and token issuance to validate the client.

---

## ⚙️ Implementations

Spring Authorization Server provides:

- **InMemoryRegisteredClientRepository** → for demos or testing.
- **JdbcRegisteredClientRepository** → for production, backed by a relational database.
- You can also implement your own (e.g., MongoDB, Redis).

---

## 📊 Example: In‑Memory Setup

```java
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.oauth2.server.authorization.client.*;

@Configuration
public class AuthorizationServerConfig {

    @Bean
    public RegisteredClientRepository registeredClientRepository() {
        RegisteredClient registeredClient = RegisteredClient.withId("client-1")
                .clientId("my-client")
                .clientSecret("{noop}secret")
                .redirectUri("http://localhost:8080/login/oauth2/code/my-client")
                .authorizationGrantType(AuthorizationGrantType.AUTHORIZATION_CODE)
                .scope("read")
                .scope("write")
                .build();

        return new InMemoryRegisteredClientRepository(registeredClient);
    }
}
```

---

## 📊 Example: JDBC Setup

```java
@Bean
public RegisteredClientRepository registeredClientRepository(DataSource dataSource) {
    return new JdbcRegisteredClientRepository(dataSource);
}
```

Spring Authorization Server provides a schema for storing clients in a database.

---

## ✅ Summary

- `RegisteredClientRepository` is the **store of OAuth2 clients**.
- It validates clients during authorization and token requests.
- Use **InMemory** for quick setups, **JDBC** (or custom) for production.

---

Would you like me to also show you a **Mermaid diagram of the OAuth2 flow** highlighting where the `RegisteredClientRepository` is consulted (Client → Auth Server → Repository → Token issuance)? That would give you a clear visual of its role in the pipeline.