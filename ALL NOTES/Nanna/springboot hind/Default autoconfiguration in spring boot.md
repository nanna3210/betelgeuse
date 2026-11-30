---
notion_page_id: 3f5db6aa-17a8-8142-8ccf-ecd39bc0f7fe
---
## **2. Major Categories of Auto-Configuration**

### **🔹 A) Core Web Auto-Configurations**

(activated if `spring-boot-starter-web` or `spring-webmvc` is in classpath)

|Auto-Configuration Class|What It Does|
|---|---|
|**`WebMvcAutoConfiguration`**|Sets up Spring MVC (`DispatcherServlet`, `ViewResolvers`, message converters, etc.).|
|**`DispatcherServletAutoConfiguration`**|Registers `DispatcherServlet` at `/`.|
|**`ServletWebServerFactoryAutoConfiguration`**|Configures embedded Tomcat, Jetty, or Undertow.|
|**`ErrorMvcAutoConfiguration`**|Provides `/error` endpoint & default error handling.|
|**`HttpMessageConvertersAutoConfiguration`**|Registers Jackson (JSON) or JAXB (XML) converters.|
|**`JacksonAutoConfiguration`**|Configures Jackson `ObjectMapper`.|

---

### **🔹 B) Data Access Auto-Configurations**

(activated if JDBC/JPA libs are on classpath)

|Auto-Configuration Class|What It Does|
|---|---|
|**`DataSourceAutoConfiguration`**|Auto-creates `DataSource` (HikariCP by default).|
|**`DataSourceTransactionManagerAutoConfiguration`**|Transaction management for JDBC.|
|**`JdbcTemplateAutoConfiguration`**|Configures `JdbcTemplate` bean.|
|**`HibernateJpaAutoConfiguration`**|Configures Hibernate’s `EntityManagerFactory`.|
|**`JpaRepositoriesAutoConfiguration`**|Enables Spring Data JPA Repositories.|
|**`FlywayAutoConfiguration` / `LiquibaseAutoConfiguration`**|Auto-runs DB migrations if present.|

---

### **🔹 C) Security Auto-Configurations**

(activated if `spring-boot-starter-security` is on classpath)

|Auto-Configuration Class|What It Does|
|---|---|
|**`SecurityAutoConfiguration`**|Basic authentication with default login form.|
|**`UserDetailsServiceAutoConfiguration`**|Creates default `user` with random password.|
|**`OAuth2AutoConfiguration`**|Configures OAuth2 client/resource server if present.|

---

### **🔹 D) Actuator Auto-Configurations**

(activated if `spring-boot-starter-actuator` is on classpath)

|Auto-Configuration Class|What It Does|
|---|---|
|**`HealthIndicatorAutoConfiguration`**|Health checks (DB, disk, etc.).|
|**`MetricsAutoConfiguration`**|Micrometer metrics collection.|
|**`EndpointAutoConfiguration`**|Exposes `/actuator` endpoints.|

---

### **🔹 E) Template Engines**

|Auto-Configuration Class|Trigger|
|---|---|
|**`ThymeleafAutoConfiguration`**|If Thymeleaf is present.|
|**`FreeMarkerAutoConfiguration`**|If FreeMarker is present.|
|**`MustacheAutoConfiguration`**|If Mustache is present.|

---

### **🔹 F) Miscellaneous**

|Auto-Configuration Class|What It Does|
|---|---|
|**`CacheAutoConfiguration`**|Configures caching (`@EnableCaching`).|
|**`MailSenderAutoConfiguration`**|Configures JavaMailSender.|
|**`QuartzAutoConfiguration`**|Sets up Quartz Scheduler.|
|**`TaskExecutionAutoConfiguration`**|Configures async task executors.|