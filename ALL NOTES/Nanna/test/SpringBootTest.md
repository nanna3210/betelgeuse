---
notion_page_id: 3f5db6aa-17a8-8102-8017-f6dd8f78586f
---
Looks like you meant **`@SpringBootTest`** (common typo 🙂)

---

## 🌱 What is `@SpringBootTest`?

`@SpringBootTest` is a testing annotation in **Spring Boot** used to **load the full application context** when running tests.

In simple words 👉  
It starts your Spring Boot app (almost like production) so you can test **real components working together**.

---

## 🧠 When Do We Use It?

Use `@SpringBootTest` when you want to test:

✅ Controllers + Services + Repositories together  
✅ Database interaction  
✅ Full application flow  
❌ Not just a single unit (that’s for Mockito/unit tests)

---

## 🧪 Example

```java
@SpringBootTest
class UserServiceTest {

    @Autowired
    private UserService userService;

    @Test
    void testGetUserById() {
        User user = userService.getUserById(1L);
        assertNotNull(user);
    }
}
```

### What happens here?

- Spring Boot starts the **entire context**
    
- Beans are injected (`@Autowired`)
    
- Real DB, configs, etc. can be used
    

---

## ⚙️ Different Web Environments

You can control how the app starts:

```java
@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
```

|Option|Meaning|
|---|---|
|`MOCK` (default)|No real server, mock servlet environment|
|`RANDOM_PORT`|Starts server on random port|
|`DEFINED_PORT`|Uses real configured port|
|`NONE`|Loads context without web layer|

---

## 🆚 `@SpringBootTest` vs `@WebMvcTest`

|`@SpringBootTest`|`@WebMvcTest`|
|---|---|
|Loads full app|Loads only controller layer|
|Slower|Faster|
|Integration testing|Slice testing|

---

## 🚀 When Interviewer Asks

Say this:

> "`@SpringBootTest` is used for integration testing in Spring Boot. It loads the full application context so we can test multiple layers working together, unlike unit tests that mock dependencies."

---

If you want, I can next explain:

🔹 `@DataJpaTest`  
🔹 `@MockBean`  
🔹 `@AutoConfigureMockMvc`

These are **very common Spring Boot testing interview questions**.