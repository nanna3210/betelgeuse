---
notion_page_id: 3f5db6aa-17a8-81ce-9c95-cc7b5ae52ae8
---
### Why Do We Need **Mockito**?

Mockito is a **mocking framework** used in unit testing to **simulate dependencies** of a class, allowing us to test that class in isolation.

#### **Key Reasons We Use Mockito:**

1. **Avoid Real Dependencies**
    
    - If your class depends on a database, an API, or another service, you don’t want to call them in a unit test.
        
    - Mockito **creates fake (mock) objects** so you can test without needing the actual dependency.
        
2. **Improve Test Speed**
    
    - Calling a real database or an external API in a test is **slow**.
        
    - Mocks execute everything **in memory**, making tests run **faster**.
        
3. **Control Behavior**
    
    - You can define how the mocked object should behave using `when(...).thenReturn(...)`.
        
    - Example: If a service method is supposed to return `"Hello"`, you can mock it:
        
        ```java
        when(mockService.greet()).thenReturn("Hello");
        ```
        
4. **Verify Interactions**
    
    - Mockito allows you to check if certain methods were called, how many times, and with what parameters.
        
    - Example:
        
        ```java
        verify(mockService, times(1)).greet();
        ```
        
5. **Test Edge Cases Easily**
    
    - You can simulate different scenarios like exceptions, timeouts, or invalid responses.
        
    - Example: Simulating an exception
        
        ```java
        when(mockService.getUser()).thenThrow(new RuntimeException("Service down"));
        ```
        

---

### **Example Without Mockito (Real Dependency)**

```java
public class UserService {
    private final UserRepository repository;

    public UserService(UserRepository repository) {
        this.repository = repository;
    }

    public User getUserById(int id) {
        return repository.findById(id);
    }
}

// Unit test without mocking
@Test
void testGetUserById() {
    UserRepository repository = new UserRepository(); // Real DB call
    UserService service = new UserService(repository);

    User user = service.getUserById(1);  // This actually queries the database
}
```

🔴 **Problem**: This test depends on a real database, making it **slow** and **unreliable**.

---

### **Example With Mockito (Mocked Dependency)**

```java
@ExtendWith(MockitoExtension.class)  // Enables Mockito in JUnit 5
public class UserServiceTest {

    @Mock  // Create a mock object
    private UserRepository mockRepository;

    @InjectMocks  // Inject mock into the service
    private UserService userService;

    @Test
    void testGetUserById() {
        // Arrange: Define mock behavior
        User mockUser = new User(1, "John Doe");
        when(mockRepository.findById(1)).thenReturn(mockUser);

        // Act: Call the method
        User user = userService.getUserById(1);

        // Assert: Verify expected behavior
        assertEquals("John Doe", user.getName());
        verify(mockRepository, times(1)).findById(1);  // Ensure method was called
    }
}
```

✅ **Benefits of Using Mockito:**

- No real database call
    
- Test runs **fast**
    
- Can simulate different responses easily
    
- Can verify method calls
    

---

### **When Should You Use Mockito?**

Use Mockito when: ✔️ Your class depends on another class (e.g., services, repositories, APIs).  
✔️ You want to test in **isolation** without relying on real components.  
✔️ You need **fast** and **reliable** unit tests.

❌ **Do Not Use Mockito If**:

- You are doing an **integration test** (use real dependencies instead).
    
- You don’t have dependencies to mock (simple utility functions).
    

Would you like an example based on your project? 🚀

Yes! A good reason to use **Mockito** is to avoid real database calls, especially when you need to **simulate exceptions** in different scenarios.

### **Simple Answer:**

_"We use Mockito because using a real database object can lead to unpredictable failures, such as exceptions due to connection issues, missing data, or performance problems. Mocking ensures that our tests remain fast, reliable, and independent of real database failures."_

---

### **Example: Testing Exception Handling**

Imagine your `UserRepository` interacts with a real database. If the database is down or the query fails, it might throw an exception. Instead of actually triggering this failure, we use **Mockito** to simulate it.

```java
@Test
void testGetUserById_ThrowsException() {
    // Arrange: Simulate a database failure
    when(mockRepository.findById(1)).thenThrow(new RuntimeException("Database error"));

    // Act & Assert: Check if the service handles the exception
    assertThrows(RuntimeException.class, () -> userService.getUserById(1));

    // Verify method was called once
    verify(mockRepository, times(1)).findById(1);
}
```

✅ **Why mock the database layer?**

- Prevents real database failures from affecting tests
    
- Ensures exception handling logic is tested properly
    
- Runs much faster than a real database query
    

Would you like help integrating this into your project? 🚀