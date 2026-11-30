---
notion_page_id: 3f5db6aa-17a8-8152-93d9-f44f4fc494f4
---
# 08 Integration Tests Code Step 8

This step adds DB-backed integration testing with Testcontainers.

## 1) Dependencies added (`pom.xml`)

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-testcontainers</artifactId>
    <scope>test</scope>
</dependency>
<dependency>
    <groupId>org.testcontainers</groupId>
    <artifactId>junit-jupiter</artifactId>
    <scope>test</scope>
</dependency>
<dependency>
    <groupId>org.testcontainers</groupId>
    <artifactId>mysql</artifactId>
    <scope>test</scope>
</dependency>
```

## 2) New integration test class

### `src/test/java/com/sribank/authservice/integration/AuthFlowIntegrationTest.java`

What it validates end-to-end:
- Spring context + Flyway migrations against real MySQL container
- Register creates user and active refresh token
- Login issues token pair
- Refresh rotates token and revokes old one
- Logout revokes current refresh token
- Reusing revoked token throws `InvalidRefreshTokenException`

### Core configuration pattern used

```java
@SpringBootTest
@Testcontainers
class AuthFlowIntegrationTest {
  @Container
  static final MySQLContainer<?> MYSQL = new MySQLContainer<>("mysql:8.0.36")
      .withDatabaseName("sribank_auth_it")
      .withUsername("test")
      .withPassword("test");

  @DynamicPropertySource
  static void configureDatasource(DynamicPropertyRegistry registry) {
      registry.add("spring.datasource.url", MYSQL::getJdbcUrl);
      registry.add("spring.datasource.username", MYSQL::getUsername);
      registry.add("spring.datasource.password", MYSQL::getPassword);
      registry.add("spring.flyway.enabled", () -> true);
  }
}
```

## 3) Why this step matters

- Unit tests proved business logic in isolation.
- This step proves actual runtime wiring: Spring + Flyway + MySQL + repositories + use cases together.
