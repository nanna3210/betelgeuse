To migrate from JUnit 4 to JUnit 5, there are some key differences to address in terms of annotations, assertions, and setup. Here's a step-by-step guide to help you with the migration:

### 1. Update Dependencies
Make sure your `pom.xml` or `build.gradle` contains the correct dependencies for JUnit 5.

For Maven:
```xml
<dependency>
    <groupId>org.junit.jupiter</groupId>
    <artifactId>junit-jupiter-api</artifactId>
    <version>5.x.x</version>
    <scope>test</scope>
</dependency>
<dependency>
    <groupId>org.junit.jupiter</groupId>
    <artifactId>junit-jupiter-engine</artifactId>
    <version>5.x.x</version>
    <scope>test</scope>
</dependency>
```

For Gradle:
```gradle
testImplementation 'org.junit.jupiter:junit-jupiter-api:5.x.x'
testRuntimeOnly 'org.junit.jupiter:junit-jupiter-engine:5.x.x'
```

### 2. Annotations Migration

Some annotations have been renamed or changed:

- **`@Test`** remains the same in JUnit 5 but comes from `org.junit.jupiter.api.Test`.
- **`@Before`, `@After`, `@BeforeClass`, `@AfterClass`** in JUnit 4 are replaced by:
  - `@BeforeEach` (for `@Before`)
  - `@AfterEach` (for `@After`)
  - `@BeforeAll` (for `@BeforeClass`)
  - `@AfterAll` (for `@AfterClass`)
  
  Example:
  ```java
  @BeforeEach
  public void setup() {
      // Setup code here
  }
  
  @BeforeAll
  public static void init() {
      // Global setup code for all tests
  }
  ```

- **`@Ignore`** is replaced by `@Disabled` in JUnit 5.

  Example:
  ```java
  @Disabled("This test is disabled until further notice")
  @Test
  public void someTest() {
      // Test code here
  }
  ```

### 3. Assertions Migration

Assertions in JUnit 5 are mostly similar, but `Assertions` now comes from `org.junit.jupiter.api.Assertions`.

For example:
```java
import static org.junit.jupiter.api.Assertions.*;

@Test
public void test() {
    assertEquals(5, 2 + 3);
    assertTrue(condition);
    assertThrows(IllegalArgumentException.class, () -> someMethod());
}
```

### 4. Exception Handling

In JUnit 4, we used `@Test(expected = SomeException.class)` to expect exceptions. In JUnit 5, use `assertThrows()`.

JUnit 4:
```java
@Test(expected = IllegalArgumentException.class)
public void testMethod() {
    methodThatThrowsException();
}
```

JUnit 5:
```java
@Test
public void testMethod() {
    assertThrows(IllegalArgumentException.class, () -> methodThatThrowsException());
}
```

### 5. Test Suites

JUnit 4 had `@RunWith(Suite.class)` for test suites. In JUnit 5, you use `@SelectPackages` or `@SelectClasses` with the `@Suite` annotation.

Example:
```java
import org.junit.platform.suite.api.*;

@Suite
@SelectPackages("com.example")
public class AllTestsSuite {}
```

### 6. `@RunWith` Migration

In JUnit 4, custom test runners used the `@RunWith` annotation. JUnit 5 replaces this with `@ExtendWith` for extensions.

JUnit 4:
```java
@RunWith(MockitoJUnitRunner.class)
public class MyTest {
    // test cases
}
```

JUnit 5:
```java
@ExtendWith(MockitoExtension.class)
public class MyTest {
    // test cases
}
```

### 7. Assumptions

Assumptions allow tests to be skipped under certain conditions. In JUnit 5, you can use `org.junit.jupiter.api.Assumptions`.

Example:
```java
import static org.junit.jupiter.api.Assumptions.*;

@Test
public void testOnlyOnDev() {
    assumeTrue("DEV".equals(System.getenv("ENV")));
    // Test will proceed only if the assumption is true
}
```

### 8. Parameterized Tests

JUnit 4 used `@RunWith(Parameterized.class)` for parameterized tests. In JUnit 5, it's more flexible with `@ParameterizedTest`.

JUnit 4:
```java
@RunWith(Parameterized.class)
public class MyTest {
    @Parameter(0)
    public int input;

    @Parameter(1)
    public int expected;

    @Test
    public void test() {
        assertEquals(expected, someMethod(input));
    }
}
```

JUnit 5:
```java
@ParameterizedTest
@ValueSource(ints = {1, 2, 3})
public void test(int input) {
    assertTrue(input > 0);
}
```

### Final Example (JUnit 4 to JUnit 5)

**JUnit 4 Example**:
```java
import org.junit.Before;
import org.junit.After;
import org.junit.Test;
import static org.junit.Assert.*;

public class MyTest {

    @Before
    public void setUp() {
        // Setup code
    }

    @Test
    public void testMethod() {
        assertEquals(5, 2 + 3);
    }

    @After
    public void tearDown() {
        // Teardown code
    }
}
```

**Migrated to JUnit 5**:
```java
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.*;

public class MyTest {

    @BeforeEach
    public void setUp() {
        // Setup code
    }

    @Test
    public void testMethod() {
        assertEquals(5, 2 + 3);
    }

    @AfterEach
    public void tearDown() {
        // Teardown code
    }
}
```

Migrating from JUnit 4 to JUnit 5 involves mainly updating annotations and using new assertions and exception-handling mechanisms. Would you like help with a specific part of your migration?