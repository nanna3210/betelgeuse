---
notion_page_id: 3f5db6aa-17a8-81c9-961d-e2399bc0a780
---
1. jetty server 
2. *Spring Boot auto-configuration*
	1. With auto-configuration, developers can focus on writing business logic rather than spending time on manual configuration
	2. For example, if you include the `spring-boot-starter-web` starter dependency, Spring Boot will automatically configure the necessary components for building a web application, such as an embedded servlet container, request mapping, view resolution, and more. Similarly, there are starter dependencies available for various functionalities like data access, security, messaging, testing, and more.
3. *Spring Boot starter POMs*.
	1. Starters follow a naming convention of `spring-boot-starter-*`, where `*` represents the specific technology or functionality they provide. For example, `spring-boot-starter-web` provides the necessary dependencies and configuration for building web applications using Spring MVC
	2.  `   spring-boot-starter-data-jpa`: This starter provides support for working with relational databases using the Java Persistence API (JPA). It includes dependencies for ORM frameworks like Hibernate, along with the necessary database drivers.
	3. `spring-boot-starter-security`: This starter adds security-related dependencies to your application, enabling features like authentication, authorization, and secure communication. It includes integration with Spring Security and offers various options for securing your application.
	4. spring-boot-starter-test, `spring-boot-starter-data-redis`:`spring-boot-starter-amqp`:
4. spring boot actuators
	1. By including the Actuator dependencies in your Spring Boot project, you gain access to a collection of HTTP or JMX endpoints that provide valuable insights into the internals of your application. These endpoints can be used for monitoring, health checks, auditing, metrics gathering, and more.
	2. /actuator/health, /actuator/info , These endpoints allow you to monitor various aspects of your application, such as CPU usage, memory consumption, request counts, and response times. You can access metrics data through endpoints like `/actuator/metrics` or `/actuator/prometheus`.
	3. Environment Endpoint: The `/actuator/env` endpoint provides information about the application's current environment, including properties, system variables, and configuration details.
	4. ogging Endpoint: The `/actuator/loggers` endpoint allows you to view and modify the logging configuration of your application at runtime. You can adjust log levels, enable or disable loggers, and dynamically control logging behavior without restarting the application.
	5. Thread Dump and Heap Dump Endpoints: These endpoints (`/actuator/threaddump` and `/actuator/heapdump`) provide access to thread dumps and heap dumps, which are useful for troubleshooting and diagnosing issues related to threads or memory usage
5. *Why Spring Boot over Spring?*
	1. - Starter POM.
	2. Version Management.
	3. Auto Configuration.
	4. Embedded server.
	5. Actuators
6. *@SpringBootApplication annotation*
	1. *@SpringBootApplication*, it serves as the entry point of your Spring Boot application
	2. including *@Configuration, @EnableAutoConfiguration, and @ComponentScan* simplifying the setup process.
	3. *@Configuration*: This annotation indicates that the class provides configuration settings for the application context. It is used to define beans, set up property sources, and perform other configuration-related tasks.
	4. *@EnableAutoConfiguration:* This annotation enables Spring Boot's auto-configuration feature, which automatically configures the application based on the dependencies present in the classpath. It scans for certain classes, properties, and conditions and configures the application accordingly.
	5. *@ComponentScan:* This annotation enables component scanning within the specified package(s) to find and register Spring components, such as controllers, services, repositories, and other beans. It ensures that Spring can discover and instantiate these components as needed.
7.  How to disable a specific auto-configuration class?

		You can use exclude attribute of @EnableAutoConfiguration if you want auto-configuration not to apply to any specific class.

```java
//use of exclude
@EnableAutoConfiguration(exclude={className})
```

8. *@RestController*
	1. @Controller and @ResponseBody
	2. @ResponseBody is an annotation in Spring MVC that is used to indicate that the return value of a method should be serialized directly into the HTTP response body.
	3. By default, Spring MVC uses the Jackson library to convert objects to JSON format. However, you can configure and customize the message converters to support other formats, such as XML or custom formats.
	4. It's important to note that with the introduction of Spring WebFlux, the @ResponseBody annotation is not mandatory. In Spring WebFlux, the default behavior is to serialize the return value to the response body automatically. However, @ResponseBody can still be used for explicit declaration and clarity.
9. *produces vs consumes*
	1. `produces` and `consumes` attributes are used to specify the media types (content types) that a handler method can produce or consume, respectively. These attributes are typically used in combination with the `@RequestMapping` annotation to define the supported request and response formats for a specific handler method.
```java
@GetMapping(value = "/data", produces = MediaType.APPLICATION_JSON_VALUE)
public ResponseEntity<MyData> getData() {
    // method implementation
}

```

	In this case, the `getData()` method is configured to produce JSON as the response. The `produces` attribute ensures that the method is only invoked when the client requests JSON (`application/json`) in the `Accept` header. If the client requests a different media type, the method will not be invoked.
```java 
@PostMapping(value = "/data", consumes = MediaType.APPLICATION_JSON_VALUE)
public ResponseEntity<Void> saveData(@RequestBody MyData data) {
    // Method implementation
}

```
In this case, the `saveData()` method is configured to consume JSON as the request payload. The `consumes` attribute ensures that the method is only invoked when the client sends JSON (`application/json`) as the `Content-Type` header. If the client sends a different media type, the method will not be invoked.
10. spring boot profiles 
	1. While developing the application we deal with multiple environments such as dev, QA, Prod, and each environment requires a different configuration  For eg., we might be using an embedded H2 database for dev but for prod, we might have proprietary Oracle or DB2. 
	2.  Dev, QA, Stage ,Production
1.  *actuator-provided endpoints*
	1. - Health, Info, Beans, Mappings, Configprops, Httptrace, Heapdump, Threaddump, Shutdown
2. *dependency Injection*
	1. - Setter Injection: The IOC container will inject the dependent bean object into the target bean object by calling the setter method.
	2. Constructor Injection: The IOC container will inject the dependent bean object into the target bean object by calling the target bean constructor.
	3. Field Injection: The IOC container will inject the dependent bean object into the target bean object by Reflection API

**spring rest API
	produces VS Consumes 

	