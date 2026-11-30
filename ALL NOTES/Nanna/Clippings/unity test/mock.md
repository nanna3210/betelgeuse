---
notion_page_id: 3f5db6aa-17a8-813b-a49c-cc1abebbce9c
---
In **Spring Boot tests**, `@MockBean`, `@Mock`, and `@InjectMocks` are used for mocking dependencies in unit tests, but they work differently. Here’s a breakdown:

---

## 1️⃣ `@MockBean` (Spring Boot specific)

✅ **Used in: Spring Boot integration tests**  
✅ **Managed by Spring’s ApplicationContext**  
✅ **Replaces the actual bean in the Spring container with a mock**

### **Example: Mocking a Service in a Test**

```java
@SpringBootTest
class MyServiceTest {

    @MockBean
    private UserRepository userRepository; // Replaces the real bean with a mock

    @Autowired
    private MyService myService; // Uses the mocked userRepository

    @Test
    void testGetUser() {
        when(userRepository.findById(1L)).thenReturn(Optional.of(new User("John")));

        User user = myService.getUser(1L);

        assertEquals("John", user.getName());
    }
}
```

📌 **Best for:**

- Replacing real Spring beans in **integration tests**.
    
- Ensuring that only **the class under test is real**, while dependencies are mocked.
    

---

## 2️⃣ `@Mock` (Mockito specific)

✅ **Used in: Pure unit tests** (doesn't require Spring)  
✅ **Creates a mock instance of a class but doesn’t inject it anywhere**

### **Example: Mocking a Repository**

```java
@ExtendWith(MockitoExtension.class)
class MyServiceTest {

    @Mock
    private UserRepository userRepository; // Just a mock, not injected automatically

    @Test
    void testGetUser() {
        when(userRepository.findById(1L)).thenReturn(Optional.of(new User("John")));

        User user = userRepository.findById(1L).orElse(null);

        assertNotNull(user);
        assertEquals("John", user.getName());
    }
}
```

📌 **Best for:**

- Simple unit tests where **you manually pass mocks** to the tested class.
    
- Not dependent on Spring.
    

---

## 3️⃣ `@InjectMocks` (Mockito specific)

✅ **Used to inject mocks into the class under test**  
✅ **Works with `@Mock`** to automatically inject dependencies

### **Example: Injecting Mocks**

```java
@ExtendWith(MockitoExtension.class)
class MyServiceTest {

    @Mock
    private UserRepository userRepository;

    @InjectMocks
    private MyService myService; // Injects @Mock dependencies into this class

    @Test
    void testGetUser() {
        when(userRepository.findById(1L)).thenReturn(Optional.of(new User("John")));

        User user = myService.getUser(1L);

        assertNotNull(user);
        assertEquals("John", user.getName());
    }
}
```

📌 **Best for:**

- **Unit tests** where you want to test a class with mocked dependencies.
    
- Automatically injects `@Mock` dependencies, reducing manual setup.
    

---

## **🔥 Summary Table**

|Annotation|Type|Managed by Spring?|Used for|When to Use?|
|---|---|---|---|---|
|`@MockBean`|Spring|✅ Yes|**Integration Tests**|Replaces real Spring beans|
|`@Mock`|Mockito|❌ No|**Unit Tests**|Mocks a dependency but does not inject it|
|`@InjectMocks`|Mockito|❌ No|**Unit Tests**|Injects mocks into the class under test|

---

### **🚀 TL;DR**

- Use `@MockBean` in **Spring Boot integration tests**.
    
- Use `@Mock` and `@InjectMocks` in **pure unit tests with Mockito**.
    
- If using **Spring Boot + Mockito**, prefer `@MockBean` for dependencies.
    

Would you like an example in your specific project? 😊