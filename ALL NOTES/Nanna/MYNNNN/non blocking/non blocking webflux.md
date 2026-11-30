---
notion_page_id: 3f5db6aa-17a8-816f-92c0-fccac09ad0be
---
`RouterFunction` is a key class in Spring WebFlux that provides a **functional programming approach** to define web routes instead of using traditional controller classes with annotations.

## What is RouterFunction?

`RouterFunction<T>` is a functional interface that represents a function which routes to a handler function. It's part of Spring's reactive web framework and provides an alternative to the annotation-based programming model.

## Key Concepts:## Handler Function (works with RouterFunction):## RouterFunction vs Controller Comparison:

**Traditional Controller Approach:**

```java
@RestController
@RequestMapping("/students")
public class StudentController {
    
    @GetMapping
    public Flux<Student> getAllStudents() { ... }
    
    @GetMapping("/{id}")
    public Mono<Student> getStudentById(@PathVariable Long id) { ... }
}
```

**RouterFunction Approach:**

```java
@Configuration
public class StudentRouter {
    @Bean
    public RouterFunction<ServerResponse> routes(StudentHandler handler) {
        return RouterFunctions.route()
            .GET("/students", handler::getAllStudents)
            .GET("/students/{id}", handler::getStudentById)
            .build();
    }
}
```



```java
import org.springframework.stereotype.Component;
import org.springframework.web.reactive.function.server.ServerRequest;
import org.springframework.web.reactive.function.server.ServerResponse;
import reactor.core.publisher.Mono;

@Component
public class StudentHandler {

    private final StudentService studentService;

    public StudentHandler(StudentService studentService) {
        this.studentService = studentService;
    }

    public Mono<ServerResponse> getAllStudents(ServerRequest request) {
        return ServerResponse.ok()
            .body(studentService.getAllStudents(), Student.class);
    }

    public Mono<ServerResponse> getStudentById(ServerRequest request) {
        Long id = Long.valueOf(request.pathVariable("id"));
        return studentService.getStudentById(id)
            .flatMap(student -> ServerResponse.ok().bodyValue(student))
            .switchIfEmpty(ServerResponse.notFound().build());
    }

    public Mono<ServerResponse> createStudent(ServerRequest request) {
        return request.bodyToMono(Student.class)
            .flatMap(studentService::createStudent)
            .flatMap(student -> ServerResponse.ok().bodyValue(student));
    }

    public Mono<ServerResponse> updateStudent(ServerRequest request) {
        Long id = Long.valueOf(request.pathVariable("id"));
        return request.bodyToMono(Student.class)
            .flatMap(student -> studentService.updateStudent(id, student))
            .flatMap(student -> ServerResponse.ok().bodyValue(student))
            .switchIfEmpty(ServerResponse.notFound().build());
    }

    public Mono<ServerResponse> deleteStudent(ServerRequest request) {
        Long id = Long.valueOf(request.pathVariable("id"));
        return studentService.deleteStudent(id)
            .then(ServerResponse.noContent().build());
    }
}
```
## Key Benefits of RouterFunction:

1. **Functional Programming**: More functional and composable approach
2. **Type Safety**: Better compile-time checking
3. **Immutable**: Routes are immutable by design
4. **Composable**: Easy to combine multiple RouterFunctions
5. **Testable**: Easier to unit test individual routes

## Main Components:

- **RouterFunction**: Defines the routes
- **HandlerFunction**: Handles the request and returns response
- **RequestPredicate**: Matches incoming requests
- **ServerRequest**: Represents the HTTP request
- **ServerResponse**: Represents the HTTP response

## When to Use RouterFunction:

- When you prefer functional programming style
- For reactive applications with WebFlux
- When you need fine-grained control over routing
- For better composition and modularity
- When building microservices with clean separation

RouterFunction is particularly popular in reactive Spring applications because it aligns well with the functional reactive programming paradigm.