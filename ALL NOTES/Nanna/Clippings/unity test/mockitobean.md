---
notion_page_id: 3f5db6aa-17a8-819e-8e72-eaf22a8e6fdc
---
The `@MockitoBean` annotation is a powerful tool in Spring Boot testing that automatically creates and configures mock objects as Spring beans. As a full-stack developer working with Spring Boot and Angular, you're probably familiar with dependency injection in both frameworks. Let's explore how `@MockitoBean` works in the context of Spring Boot's dependency injection system.

Basic @MockitoBean Usage```java
@RunWith(SpringRunner.class)
@SpringBootTest
public class UserServiceTest {
    @MockitoBean
    private UserRepository userRepository;
    
    @Autowired
    private UserService userService;
    
    @Test
    public void testUserCreation() {
        // Given
        User user = new User("John Doe");
        when(userRepository.save(any(User.class))).thenReturn(user);
        
        // When
        User savedUser = userService.createUser(user);
        
        // Then
        verify(userRepository).save(any(User.class));
        assertEquals(user, savedUser);
    }
}
```

- Automatic mock creation and injection
- Clean and concise syntax
- Integrates with Spring's dependency injection
- Reduces boilerplate code
- Requires Spring Boot Test dependency
- Must be used with @SpringBootTest
- Can hide complex dependencies
This approach mirrors Spring Boot's dependency injection pattern, where mocks are automatically created and injected into your test context. It's similar to how Angular's dependency injection system works, but specifically designed for Spring Boot's testing environment.Traditional Mockito Approach```java
@RunWith(MockitoJUnitRunner.class)
public class UserServiceTest {
    @Mock
    private UserRepository userRepository;
    
    @InjectMocks
    private UserService userService;
    
    @Before
    public void setup() {
        MockitoAnnotations.initMocks(this);
    }
    
    @Test
    public void testUserCreation() {
        // Given
        User user = new User("John Doe");
        when(userRepository.save(any(User.class))).thenReturn(user);
        
        // When
        User savedUser = userService.createUser(user);
        
        // Then
        verify(userRepository).save(any(User.class));
        assertEquals(user, savedUser);
    }
}
```

- More explicit control over mocks
- Works without Spring Boot
- Familiar Mockito syntax
- More verbose setup
- Manual mock initialization
- No Spring integration
This traditional approach uses Mockito's standard annotations without Spring Boot integration. While more verbose, it provides explicit control over the mocking process and works in any testing environment.Let's visualize how `@MockitoBean` integrates with Spring Boot's dependency injection system:

```mermaid
flowchart TD
    CMD["Command Input"] --> VAR["Variable Resolution"]
    VAR --> EXP["Environment Expansion"]
    EXP --> PATH["Path Construction"]
    PATH --> CHECK{"Directory Exists?"}
    CHECK -->|"Yes"| CD["Change Directory"]
    CHECK -->|"No"| ERR["Error Message"]

    style CMD fill:#f9f,stroke:#333,color:#000
    style VAR fill:#bbf,stroke:#333,color:#000
    style EXP fill:#ddf,stroke:#333,color:#000
    style PATH fill:#dfd,stroke:#333,color:#000
    style CHECK fill:#ffd,stroke:#333,color:#000
    style CD fill:#bfb,stroke:#333,color:#000
    style ERR fill:#fdd,stroke:#333,color:#000
```

Just as Spring Boot resolves properties through multiple layers (application.properties → environment variables → command line arguments), Yazi processes your configuration through these steps:

- Pink: Initial configuration loading (like @Value annotation parsing)
- Blue: Variable resolution (similar to Spring's ${variable} syntax)
- Green: Successful configuration application (equivalent to successful bean creation)
- Red: Error state (similar to BeanCreationException)

Once you've written your configuration to the recommended location (`%LOCALAPPDATA%\yazi\config`), restart Yazi to apply the changes. The configuration will be loaded automatically, similar to how Spring Boot loads its application.properties file.

Need help with specific configuration options or troubleshooting? Just let me know!