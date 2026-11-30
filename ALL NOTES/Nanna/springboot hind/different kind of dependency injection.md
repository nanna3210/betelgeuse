In Spring Boot (and the Spring Framework), **Dependency Injection (DI)** is a core part of the Inversion of Control (IoC) principle, where dependencies are provided to a class rather than the class creating them. Spring supports three main types of dependency injection: **Constructor Injection**, **Setter Injection**, and **Field Injection**. Below, I’ll explain each type concisely, including their use cases, advantages, disadvantages, and a simple example for each.

### 1. Constructor Injection
- **What It Is**: Dependencies are injected through the class’s constructor when the bean is created.
- **How It Works**: Spring passes required dependencies as constructor arguments.
- **Annotations**: Typically used with `@Autowired` (optional in modern Spring if there’s only one constructor).
- **Use Case**: Preferred for mandatory dependencies that a class needs to function.

- **Example**:
  ```java
  import org.springframework.beans.factory.annotation.Autowired;
  import org.springframework.stereotype.Component;

  @Component
  class UserService {
      private final DatabaseService databaseService;

      @Autowired // Optional in Spring 4.3+ for single constructor
      public UserService(DatabaseService databaseService) {
          this.databaseService = databaseService;
      }

      public String getUser() {
          return databaseService.fetchData();
      }
  }

  @Component
  class DatabaseService {
      public String fetchData() {
          return "User data from DB";
      }
  }
  ```

- **Advantages**:
  - **Immutability**: Dependencies are final, preventing changes after construction.
  - **Mandatory Dependencies**: Ensures all required dependencies are provided at creation.
  - **Testability**: Easy to test by passing mock dependencies in unit tests.
  - **Clear Contract**: Constructor explicitly shows what the class needs.
- **Disadvantages**:
  - Can be verbose if many dependencies exist.
  - Requires all dependencies to be available at creation time.

### 2. Setter Injection
- **What It Is**: Dependencies are injected through setter methods after the bean is instantiated.
- **How It Works**: Spring calls setter methods to inject dependencies.
- **Annotations**: Uses `@Autowired` on setter methods.
- **Use Case**: Suitable for optional dependencies or when dependencies might change during runtime.

- **Example**:
  ```java
  import org.springframework.beans.factory.annotation.Autowired;
  import org.springframework.stereotype.Component;

  @Component
  class UserService {
      private DatabaseService databaseService;

      @Autowired
      public void setDatabaseService(DatabaseService databaseService) {
          this.databaseService = databaseService;
      }

      public String getUser() {
          return databaseService.fetchData();
      }
  }

  @Component
  class DatabaseService {
      public String fetchData() {
          return "User data from DB";
      }
  }
  ```

- **Advantages**:
  - **Flexibility**: Allows changing dependencies after bean creation.
  - **Optional Dependencies**: Can leave dependencies unset if not needed.
  - **Less Boilerplate for Many Dependencies**: Avoids long constructor signatures.
- **Disadvantages**:
  - **Mutability**: Dependencies can be changed, risking inconsistent state.
  - **Null Risk**: Bean might be used before setters are called, leading to `NullPointerException`.
  - **Less Explicit**: Doesn’t clearly show mandatory dependencies.

### 3. Field Injection
- **What It Is**: Dependencies are injected directly into private fields using reflection.
- **How It Works**: Spring sets the field values without constructors or setters.
- **Annotations**: Uses `@Autowired` on fields.
- **Use Case**: Convenient for quick development or small apps, but not recommended for production.

- **Example**:
  ```java
  import org.springframework.beans.factory.annotation.Autowired;
  import org.springframework.stereotype.Component;

  @Component
  class UserService {
      @Autowired
      private DatabaseService databaseService;

      public String getUser() {
          return databaseService.fetchData();
      }
  }

  @Component
  class DatabaseService {
      public String fetchData() {
          return "User data from DB";
      }
  }
  ```

- **Advantages**:
  - **Concise**: Minimal boilerplate, no need for constructors or setters.
  - **Quick Setup**: Easy for prototyping or small applications.
- **Disadvantages**:
  - **Testability Issues**: Hard to test without Spring’s context, as fields can’t be set manually.
  - **Hidden Dependencies**: Doesn’t show what the class needs in its public API.
  - **Reflection Usage**: Relies on reflection, which can be slower and harder to debug.
  - **Null Risk**: Fields might be null if accessed before Spring’s injection.
  - **Not Immutable**: Fields can theoretically be modified.

### Comparison
| Type               | Annotations       | Immutability | Testability | Mandatory Dependencies | Use Case                     |
|--------------------|-------------------|--------------|-------------|------------------------|------------------------------|
| Constructor        | `@Autowired` (optional) | Yes          | High        | Yes                    | Preferred for mandatory deps |
| Setter             | `@Autowired`      | No           | Medium      | No                     | Optional or changeable deps  |
| Field              | `@Autowired`      | No           | Low         | No                     | Quick prototyping, avoid in prod |

### Best Practice
- **Use Constructor Injection**: It’s the recommended approach in Spring for:
  - Ensuring immutability.
  - Making dependencies explicit.
  - Simplifying unit testing.
  - Since Spring 4.3, `@Autowired` is optional for single-constructor classes.
- **Avoid Field Injection**: It’s convenient but leads to tight coupling with Spring and testing issues.
- **Use Setter Injection Sparingly**: Only for optional dependencies or when runtime changes are needed.

### Real-World Example
Imagine a REST API with a `UserController` that needs a `UserService`, which depends on a `DatabaseService`.

```java
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.stereotype.Component;
import org.springframework.stereotype.Service;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

@SpringBootApplication
public class Application {
    public static void main(String[] args) {
        SpringApplication.run(Application.class, args);
    }
}

@RestController
class UserController {
    private final UserService userService;

    public UserController(UserService userService) { // Constructor Injection
        this.userService = userService;
    }

    @GetMapping("/user")
    public String getUser() {
        return userService.getUser();
    }
}

@Service
class UserService {
    private DatabaseService databaseService;

    @Autowired
    public void setDatabaseService(DatabaseService databaseService) { // Setter Injection
        this.databaseService = databaseService;
    }

    public String getUser() {
        return databaseService.fetchData();
    }
}

@Component
class DatabaseService {
    @Autowired
    private DataSource dataSource; // Field Injection (not recommended)

    public String fetchData() {
        return "User data from " + dataSource.getName();
    }
}

@Component
class DataSource {
    public String getName() {
        return "MySQL";
    }
}
```

### Dependencies
```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-web</artifactId>
</dependency>
```

### Notes
- **Constructor Injection Preference**: Modern Spring Boot apps favor constructor injection for clarity and testability.
- **Circular Dependencies**: Constructor injection can cause circular dependency issues; setter injection may resolve them but indicates design flaws.
- **Testing**: Use constructor injection for easy mocking in unit tests (e.g., with Mockito).

If you want a deeper dive into any type or a specific use case, let me know! 😊