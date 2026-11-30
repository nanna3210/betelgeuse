---
notion_page_id: 3f5db6aa-17a8-8192-8990-c61a184504cb
---
Nice 😎 let’s break these down — these are **very common Spring Boot testing annotations** interviewers love to ask about.

---

# 🧪 1️⃣ `@DataJpaTest`

Used to test **only the JPA layer** (repositories).

It’s part of **Spring Boot** test slice annotations.

### ✅ What it loads

✔ Entity classes  
✔ Spring Data JPA repositories  
✔ In-memory database (like H2 by default)  
❌ Does NOT load Controllers or Services

### Example

```java
@DataJpaTest
class UserRepositoryTest {

    @Autowired
    private UserRepository userRepository;

    @Test
    void testFindByEmail() {
        User user = userRepository.findByEmail("test@mail.com");
        assertNotNull(user);
    }
}
```

### 🧠 Interview Line

> "`@DataJpaTest` is used for repository layer testing. It loads only JPA-related components and configures an in-memory database for fast tests."

---

# 🎭 2️⃣ `@MockBean`

Used to **replace a real Spring bean with a Mockito mock** inside the application context.

Very useful with `@SpringBootTest` or `@WebMvcTest`.

### Example

```java
@SpringBootTest
class OrderServiceTest {

    @MockBean
    private PaymentService paymentService;  // Replaces real bean

    @Autowired
    private OrderService orderService;

    @Test
    void testOrderCreation() {
        when(paymentService.processPayment()).thenReturn(true);
        assertTrue(orderService.createOrder());
    }
}
```

### 🧠 What happens?

Spring:

- Removes the real `PaymentService` bean
    
- Injects a Mockito mock instead
    

### 🧠 Interview Line

> "`@MockBean` is used to mock dependencies inside the Spring context so we can test a bean in isolation while still using Spring’s dependency injection."

---

# 🌐 3️⃣ `@AutoConfigureMockMvc`

Used with `@SpringBootTest` to test **controllers without starting a real server**.

It auto-configures `MockMvc`.

### Example

```java
@SpringBootTest
@AutoConfigureMockMvc
class UserControllerTest {

    @Autowired
    private MockMvc mockMvc;

    @Test
    void testGetUser() throws Exception {
        mockMvc.perform(get("/users/1"))
               .andExpect(status().isOk());
    }
}
```

### 🧠 What it does

✔ Loads full Spring context  
✔ Provides MockMvc to simulate HTTP calls  
❌ No real Tomcat/Jetty server started

---

# ⚖️ Quick Comparison

|Annotation|Purpose|Loads What|Speed|
|---|---|---|---|
|`@SpringBootTest`|Full integration test|Whole app|Slowest|
|`@WebMvcTest`|Controller slice|Controllers only|Fast|
|`@DataJpaTest`|Repository slice|JPA layer only|Very fast|
|`@MockBean`|Mock a dependency|Replaces real bean|—|
|`@AutoConfigureMockMvc`|Test REST APIs|Adds MockMvc|—|

---

# 🎯 Interview Combo Example

A very strong answer:

> “For controller integration tests I use `@SpringBootTest` with `@AutoConfigureMockMvc`, mocking external dependencies using `@MockBean`. For repository tests, I prefer `@DataJpaTest` since it loads only JPA components and runs much faster.”

That sounds **senior-level and practical** 💪

---

Want next?

🔹 Difference between **Unit Test vs Integration Test**  
🔹 How to test **exception handling in controllers**  
🔹 Testing with **Testcontainers (real DB in tests)**