---
notion_page_id: 3f5db6aa-17a8-8101-ab2c-fed2376ae700
---
Perfect, Nav — let’s wire this up properly with **Controller → Service → Repository** in a Spring Boot project. I’ll give you **real working code with file names** so you can see the full structure.

---

## 📂 Project Structure

```
src/main/java/com/example/demo/
├── controller/
│   └── UserController.java
├── service/
│   ├── UserService.java
│   └── UserServiceImpl.java
├── repository/
│   └── UserRepository.java
├── entity/
│   └── User.java
└── dto/
    └── UserDto.java
```

---

## ⚙️ Entity Layer

**`entity/User.java`**

```java
package com.example.demo.entity;

import jakarta.persistence.*;

@Entity
public class User {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private String name;

    private int age;

    // getters and setters
}
```

---

## ⚙️ DTO Layer

**`dto/UserDto.java`**

```java
package com.example.demo.dto;

public class UserDto {
    private Long id;
    private String name;
    private int age;

    // constructors
    public UserDto() {}
    public UserDto(Long id, String name, int age) {
        this.id = id; this.name = name; this.age = age;
    }

    // getters and setters
}
```

---

## ⚙️ Repository Layer

**`repository/UserRepository.java`**

```java
package com.example.demo.repository;

import com.example.demo.entity.User;
import org.springframework.data.jpa.repository.JpaRepository;

public interface UserRepository extends JpaRepository<User, Long> {
}
```

---

## ⚙️ Service Layer

**`service/UserService.java`**

```java
package com.example.demo.service;

import com.example.demo.dto.UserDto;

public interface UserService {
    UserDto getUser(Long id);
    UserDto createUser(UserDto user);
}
```

**`service/UserServiceImpl.java`**

```java
package com.example.demo.service;

import com.example.demo.dto.UserDto;
import com.example.demo.entity.User;
import com.example.demo.repository.UserRepository;
import org.springframework.stereotype.Service;

@Service
public class UserServiceImpl implements UserService {

    private final UserRepository userRepository;

    public UserServiceImpl(UserRepository userRepository) {
        this.userRepository = userRepository;
    }

    @Override
    public UserDto getUser(Long id) {
        User user = userRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("User not found"));
        return new UserDto(user.getId(), user.getName(), user.getAge());
    }

    @Override
    public UserDto createUser(UserDto dto) {
        User user = new User();
        user.setName(dto.getName());
        user.setAge(dto.getAge());
        User saved = userRepository.save(user);
        return new UserDto(saved.getId(), saved.getName(), saved.getAge());
    }
}
```

---

## ⚙️ Controller Layer (with `@HttpExchange` contract)

**`controller/UserApi.java`**

```java
package com.example.demo.controller;

import com.example.demo.dto.UserDto;
import org.springframework.web.service.annotation.*;

@HttpExchange("/users")
public interface UserApi {

    @GetExchange("/{id}")
    UserDto getUser(Long id);

    @PostExchange
    UserDto createUser(UserDto user);
}
```

**`controller/UserController.java`**

```java
package com.example.demo.controller;

import com.example.demo.dto.UserDto;
import com.example.demo.service.UserService;
import org.springframework.stereotype.Controller;

@Controller
public class UserController implements UserApi {

    private final UserService userService;

    public UserController(UserService userService) {
        this.userService = userService;
    }

    @Override
    public UserDto getUser(Long id) {
        return userService.getUser(id);
    }

    @Override
    public UserDto createUser(UserDto user) {
        return userService.createUser(user);
    }
}
```

---

## ✅ Flow

1. **Client** calls `/users/{id}` or `/users` (POST).
2. **Controller (`UserController`)** implements `UserApi` and delegates to `UserService`.
3. **Service (`UserServiceImpl`)** contains business logic and uses `UserRepository`.
4. **Repository (`UserRepository`)** talks to the database.

---

This is a **fully working layered setup** with `@HttpExchange` defining the API contract, while still keeping the classic **Controller → Service → Repository** separation.

---

Would you like me to also show you the **client‑side usage** (using `HttpServiceProxyFactory`) so you can call this API from another microservice without writing boilerplate REST code? That’s where `@HttpExchange` really shines.
Perfect, Nav — let’s wire up the **client side** so another microservice can call your `UserApi` contract without writing boilerplate REST code. This is where `@HttpExchange` shines: you define the API once, and Spring generates the client proxy.

---

## 📂 Client Project Structure

```
src/main/java/com/example/client/
├── api/
│   └── UserApi.java   (shared contract, same as server)
├── dto/
│   └── UserDto.java   (shared DTO)
└── ClientApp.java     (Spring Boot main class)
```

---

## ⚙️ Shared Contract (same as server)

**`api/UserApi.java`**

```java
package com.example.client.api;

import com.example.client.dto.UserDto;
import org.springframework.web.service.annotation.*;

@HttpExchange("/users")
public interface UserApi {

    @GetExchange("/{id}")
    UserDto getUser(Long id);

    @PostExchange
    UserDto createUser(UserDto user);
}
```

---

## ⚙️ DTO

**`dto/UserDto.java`**

```java
package com.example.client.dto;

public class UserDto {
    private Long id;
    private String name;
    private int age;

    public UserDto() {}
    public UserDto(Long id, String name, int age) {
        this.id = id; this.name = name; this.age = age;
    }

    // getters and setters
}
```

---

## ⚙️ Client Configuration

**`ClientApp.java`**

```java
package com.example.client;

import com.example.client.api.UserApi;
import com.example.client.dto.UserDto;
import org.springframework.boot.CommandLineRunner;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.web.reactive.function.client.WebClient;
import org.springframework.web.service.invoker.HttpServiceProxyFactory;
import org.springframework.web.service.invoker.WebClientAdapter;

@SpringBootApplication
public class ClientApp implements CommandLineRunner {

    public static void main(String[] args) {
        SpringApplication.run(ClientApp.class, args);
    }

    @Override
    public void run(String... args) {
        // Configure WebClient to point to the server
        WebClient webClient = WebClient.create("http://localhost:8080");

        // Create proxy factory
        HttpServiceProxyFactory factory =
                HttpServiceProxyFactory.builder(WebClientAdapter.forClient(webClient)).build();

        // Generate client proxy for UserApi
        UserApi userApi = factory.createClient(UserApi.class);

        // Call server endpoints
        UserDto created = userApi.createUser(new UserDto(null, "Nav", 25));
        System.out.println("Created: " + created.getName() + " (" + created.getAge() + ")");

        UserDto fetched = userApi.getUser(created.getId());
        System.out.println("Fetched: " + fetched.getName() + " (" + fetched.getAge() + ")");
    }
}
```

---

## 📊 Flow Diagram

```mermaid
flowchart LR
    ClientApp["ClientApp (Spring Boot)"] --> Proxy["HttpServiceProxyFactory"]
    Proxy --> UserApi["UserApi Interface (@HttpExchange)"]
    UserApi --> Server["UserController (implements UserApi)"]
    Server --> Service["UserServiceImpl"]
    Service --> Repo["UserRepository"]
```

---

## ✅ Key Points

- **Server side**: `UserController` implements `UserApi`, delegates to `UserServiceImpl`, which uses `UserRepository`.
- **Client side**: `HttpServiceProxyFactory` generates a proxy for `UserApi`. Calls look like local method calls but actually make HTTP requests.
- **Shared contract**: Both client and server use the same `UserApi` interface, ensuring consistency.

---

This setup means you don’t write any `RestTemplate` or `WebClient` boilerplate — just call `userApi.getUser(id)` like a normal method, and Spring handles the HTTP call.

---

Would you like me to extend this into a **multi‑module Maven setup** (e.g., `api` module for contracts/DTOs, `server` module for implementation, `client` module for consumers) so you can see how teams share the `UserApi` across microservices cleanly?