---
notion_page_id: 3f5db6aa-17a8-81ee-8f89-f2acefd66841
---
# Project Setup

Goal: create a Spring Boot 3.5+ project with web, validation, JPA, and H2.

Files:
- `C:\Users\Sai\Desktop\WORK\nanna studying\coding\user-management-springboot\pom.xml`
- `C:\Users\Sai\Desktop\WORK\nanna studying\coding\user-management-springboot\src\main\java\com\nanna\usermanagement\UserManagementApplication.java`

pom.xml explanation:
- `spring-boot-starter-parent` sets Spring Boot version and dependency management.
- `spring-boot-starter-web` gives us REST, JSON, and embedded server.
- `spring-boot-starter-validation` enables `@Valid` and constraint annotations.
- `spring-boot-starter-data-jpa` gives JPA + Hibernate for database access.
- `h2` provides an in-memory database for local development.
- `spring-boot-starter-test` includes JUnit and Spring test utilities.
- `spring-boot-maven-plugin` adds `mvn spring-boot:run` support.

UserManagementApplication.java explanation:
- `@SpringBootApplication` enables component scanning and auto-configuration.
- `SpringApplication.run(...)` boots the app.
