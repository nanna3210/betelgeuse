---
notion_page_id: 3f5db6aa-17a8-8132-ad45-c351b954d3ee
---
# 🛡️ Exception Handling, Validation, and Pagination

---

## 1️⃣ Exception Handling with @ControllerAdvice

### Create Custom Exceptions

```java
package com.example.demo.exceptions;

public class ResourceNotFoundException extends RuntimeException {
    public ResourceNotFoundException(String message) {
        super(message);
    }
}
```

```java
package com.example.demo.exceptions;

public class BadRequestException extends RuntimeException {
    public BadRequestException(String message) {
        super(message);
    }
}
```

```java
package com.example.demo.exceptions;

public class DuplicateResourceException extends RuntimeException {
    public DuplicateResourceException(String message) {
        super(message);
    }
}
```

---

### Create Error Response DTO

```java
package com.example.demo.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;
import java.util.List;

@Data
@AllArgsConstructor
@NoArgsConstructor
public class ErrorResponse {
    private LocalDateTime timestamp;
    private int status;
    private String error;
    private String message;
    private String path;
    private List<String> details;  // For validation errors
    
    // Constructor without details
    public ErrorResponse(LocalDateTime timestamp, int status, String error, String message, String path) {
        this.timestamp = timestamp;
        this.status = status;
        this.error = error;
        this.message = message;
        this.path = path;
    }
}
```

---

### Global Exception Handler

```java
package com.example.demo.exceptions;

import com.example.demo.dto.ErrorResponse;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.validation.FieldError;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.annotation.ControllerAdvice;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.context.request.WebRequest;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

@ControllerAdvice  // ← Global exception handler for all controllers
public class GlobalExceptionHandler {
    
    /**
     * Handle ResourceNotFoundException (404)
     */
    @ExceptionHandler(ResourceNotFoundException.class)
    public ResponseEntity<ErrorResponse> handleResourceNotFoundException(
            ResourceNotFoundException ex,
            WebRequest request) {
        
        ErrorResponse errorResponse = new ErrorResponse(
                LocalDateTime.now(),
                HttpStatus.NOT_FOUND.value(),
                "Not Found",
                ex.getMessage(),
                request.getDescription(false).replace("uri=", "")
        );
        
        return new ResponseEntity<>(errorResponse, HttpStatus.NOT_FOUND);
    }
    
    /**
     * Handle BadRequestException (400)
     */
    @ExceptionHandler(BadRequestException.class)
    public ResponseEntity<ErrorResponse> handleBadRequestException(
            BadRequestException ex,
            WebRequest request) {
        
        ErrorResponse errorResponse = new ErrorResponse(
                LocalDateTime.now(),
                HttpStatus.BAD_REQUEST.value(),
                "Bad Request",
                ex.getMessage(),
                request.getDescription(false).replace("uri=", "")
        );
        
        return new ResponseEntity<>(errorResponse, HttpStatus.BAD_REQUEST);
    }
    
    /**
     * Handle DuplicateResourceException (409 Conflict)
     */
    @ExceptionHandler(DuplicateResourceException.class)
    public ResponseEntity<ErrorResponse> handleDuplicateResourceException(
            DuplicateResourceException ex,
            WebRequest request) {
        
        ErrorResponse errorResponse = new ErrorResponse(
                LocalDateTime.now(),
                HttpStatus.CONFLICT.value(),
                "Conflict",
                ex.getMessage(),
                request.getDescription(false).replace("uri=", "")
        );
        
        return new ResponseEntity<>(errorResponse, HttpStatus.CONFLICT);
    }
    
    /**
     * Handle Validation Errors (400)
     * Triggered by @Valid annotation
     */
    @ExceptionHandler(MethodArgumentNotValidException.class)
    public ResponseEntity<ErrorResponse> handleValidationException(
            MethodArgumentNotValidException ex,
            WebRequest request) {
        
        List<String> details = new ArrayList<>();
        
        // Extract all field errors
        for (FieldError error : ex.getBindingResult().getFieldErrors()) {
            details.add(error.getField() + ": " + error.getDefaultMessage());
        }
        
        ErrorResponse errorResponse = new ErrorResponse(
                LocalDateTime.now(),
                HttpStatus.BAD_REQUEST.value(),
                "Validation Failed",
                "Invalid input data",
                request.getDescription(false).replace("uri=", ""),
                details
        );
        
        return new ResponseEntity<>(errorResponse, HttpStatus.BAD_REQUEST);
    }
    
    /**
     * Handle IllegalArgumentException (400)
     */
    @ExceptionHandler(IllegalArgumentException.class)
    public ResponseEntity<ErrorResponse> handleIllegalArgumentException(
            IllegalArgumentException ex,
            WebRequest request) {
        
        ErrorResponse errorResponse = new ErrorResponse(
                LocalDateTime.now(),
                HttpStatus.BAD_REQUEST.value(),
                "Bad Request",
                ex.getMessage(),
                request.getDescription(false).replace("uri=", "")
        );
        
        return new ResponseEntity<>(errorResponse, HttpStatus.BAD_REQUEST);
    }
    
    /**
     * Handle all other exceptions (500)
     */
    @ExceptionHandler(Exception.class)
    public ResponseEntity<ErrorResponse> handleGlobalException(
            Exception ex,
            WebRequest request) {
        
        ErrorResponse errorResponse = new ErrorResponse(
                LocalDateTime.now(),
                HttpStatus.INTERNAL_SERVER_ERROR.value(),
                "Internal Server Error",
                "An unexpected error occurred: " + ex.getMessage(),
                request.getDescription(false).replace("uri=", "")
        );
        
        return new ResponseEntity<>(errorResponse, HttpStatus.INTERNAL_SERVER_ERROR);
    }
}
```

---

## 2️⃣ Input Validation with @Valid

### Add Validation Dependency (if not already present)

```xml
<!-- In pom.xml -->
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-validation</artifactId>
</dependency>
```

---

### Update Entities with Validation Annotations

```java
package com.example.demo.entities;

import jakarta.persistence.*;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import lombok.*;

import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "users")
@AllArgsConstructor
@NoArgsConstructor
@Getter
@Setter
@ToString(exclude = "posts")
public class User {
    
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @NotBlank(message = "Name is required")  // ← Validation
    @Size(min = 2, max = 100, message = "Name must be between 2 and 100 characters")
    @Column(nullable = false)
    private String name;
    
    @OneToMany(mappedBy = "author", fetch = FetchType.LAZY, cascade = CascadeType.ALL, orphanRemoval = true)
    private List<Post> posts = new ArrayList<>();
    
    // Helper method
    public void addPost(Post post) {
        posts.add(post);
        post.setAuthor(this);
    }
    
    public void removePost(Post post) {
        posts.remove(post);
        post.setAuthor(null);
    }
}
```

```java
package com.example.demo.entities;

import jakarta.persistence.*;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import lombok.*;

@Entity
@Table(name = "posts")
@AllArgsConstructor
@NoArgsConstructor
@Getter
@Setter
@ToString(exclude = "author")
public class Post {
    
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @NotBlank(message = "Title is required")  // ← Validation
    @Size(min = 3, max = 200, message = "Title must be between 3 and 200 characters")
    @Column(nullable = false)
    private String title;
    
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "author_id")
    private User author;
}
```

---

### Common Validation Annotations

```java
// String validations
@NotNull         // Cannot be null
@NotBlank        // Cannot be null, empty, or whitespace
@NotEmpty        // Cannot be null or empty
@Size(min = 2, max = 100)  // String length
@Email           // Must be valid email
@Pattern(regexp = "regex")  // Must match regex

// Number validations
@Min(1)          // Minimum value
@Max(100)        // Maximum value
@Positive        // Must be positive
@PositiveOrZero  // Must be >= 0
@Negative        // Must be negative

// Date validations
@Past            // Must be in the past
@Future          // Must be in the future
@PastOrPresent   // Past or current date
@FutureOrPresent // Future or current date

// Collections
@Size(min = 1, max = 10)  // Collection size
```

---

### Update Services to Use Custom Exceptions

```java
package com.example.demo.services;

import com.example.demo.entities.User;
import com.example.demo.entities.Post;
import com.example.demo.exceptions.ResourceNotFoundException;
import com.example.demo.exceptions.BadRequestException;
import com.example.demo.exceptions.DuplicateResourceException;
import com.example.demo.repositories.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@RequiredArgsConstructor
public class UserService {
    
    private final UserRepository userRepository;
    
    @Transactional
    public User createUser(User user) {
        // Check for duplicate name
        if (userRepository.existsByName(user.getName())) {
            throw new DuplicateResourceException("User with name '" + user.getName() + "' already exists");
        }
        
        return userRepository.save(user);
    }
    
    public User getUserByIdOrThrow(Long id) {
        return userRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("User not found with id: " + id));
    }
    
    public List<User> getAllUsers() {
        return userRepository.findAll();
    }
    
    // With pagination
    public Page<User> getAllUsersPaginated(Pageable pageable) {
        return userRepository.findAll(pageable);
    }
    
    @Transactional(readOnly = true)
    public List<Post> getPostsByUser(Long userId) {
        User user = getUserByIdOrThrow(userId);
        List<Post> posts = user.getPosts();
        posts.size(); // Force initialization
        return posts;
    }
    
    @Transactional
    public User updateUser(Long id, User updatedUser) {
        User existingUser = getUserByIdOrThrow(id);
        
        if (updatedUser.getName() != null) {
            // Check if new name conflicts with another user
            if (!existingUser.getName().equals(updatedUser.getName()) 
                && userRepository.existsByName(updatedUser.getName())) {
                throw new DuplicateResourceException("User with name '" + updatedUser.getName() + "' already exists");
            }
            existingUser.setName(updatedUser.getName());
        }
        
        return userRepository.save(existingUser);
    }
    
    @Transactional
    public void deleteUser(Long id) {
        if (!userRepository.existsById(id)) {
            throw new ResourceNotFoundException("User not found with id: " + id);
        }
        userRepository.deleteById(id);
    }
    
    public boolean userExists(Long id) {
        return userRepository.existsById(id);
    }
    
    public long countUsers() {
        return userRepository.count();
    }
}
```

```java
package com.example.demo.services;

import com.example.demo.entities.Post;
import com.example.demo.entities.User;
import com.example.demo.exceptions.ResourceNotFoundException;
import com.example.demo.repositories.PostRepository;
import com.example.demo.repositories.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@RequiredArgsConstructor
public class PostService {
    
    private final PostRepository postRepository;
    private final UserRepository userRepository;
    
    @Transactional
    public Post createPost(Post post, Long authorId) {
        User author = userRepository.findById(authorId)
                .orElseThrow(() -> new ResourceNotFoundException("User not found with id: " + authorId));
        
        post.setAuthor(author);
        return postRepository.save(post);
    }
    
    public Post getPostByIdOrThrow(Long id) {
        return postRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Post not found with id: " + id));
    }
    
    public List<Post> getAllPosts() {
        return postRepository.findAll();
    }
    
    // With pagination
    public Page<Post> getAllPostsPaginated(Pageable pageable) {
        return postRepository.findAll(pageable);
    }
    
    public List<Post> getPostsByAuthor(Long authorId) {
        // Verify author exists
        if (!userRepository.existsById(authorId)) {
            throw new ResourceNotFoundException("User not found with id: " + authorId);
        }
        return postRepository.findByAuthorId(authorId);
    }
    
    // With pagination
	    public Page<Post> getPostsByAuthorPaginated(Long authorId, Pageable pageable) {
	        if (!userRepository.existsById(authorId)) {
	            throw new ResourceNotFoundException("User not found with id: " + authorId);
	        }
	        return postRepository.findByAuthorId(authorId, pageable);
	    }
    
    @Transactional
    public Post updatePost(Long id, Post updatedPost) {
        Post existingPost = getPostByIdOrThrow(id);
        
        if (updatedPost.getTitle() != null) {
            existingPost.setTitle(updatedPost.getTitle());
        }
        
        return postRepository.save(existingPost);
    }
    
    @Transactional
    public void deletePost(Long id) {
        if (!postRepository.existsById(id)) {
            throw new ResourceNotFoundException("Post not found with id: " + id);
        }
        postRepository.deleteById(id);
    }
    
    public long countPosts() {
        return postRepository.count();
    }
    
    public long countPostsByAuthor(Long authorId) {
        return postRepository.countByAuthorId(authorId);
    }
}
```

---

### Update PostRepository for Pagination

```java
package com.example.demo.repositories;

import com.example.demo.entities.Post;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface PostRepository extends JpaRepository<Post, Long> {
    
    // Returns List
    List<Post> findByAuthorId(Long authorId);
    
    // Returns Page (for pagination)
    Page<Post> findByAuthorId(Long authorId, Pageable pageable);
    
    Long countByAuthorId(Long authorId);
    
    boolean existsByAuthorId(Long authorId);
}
```

---

## 3️⃣ Update Controllers with Validation and Pagination

### UserController with Validation and Pagination

```java
package com.example.demo.controllers;

import com.example.demo.entities.Post;
import com.example.demo.entities.User;
import com.example.demo.services.UserService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/users")
@RequiredArgsConstructor
public class UserController {
    
    private final UserService userService;
    
    // ========== CREATE ==========
    
    /**
     * Create user with validation
     * POST /api/users
     * Body: { "name": "John Doe" }
     */
    @PostMapping
    public ResponseEntity<User> createUser(@Valid @RequestBody User user) {  // ← @Valid triggers validation
        User createdUser = userService.createUser(user);
        return new ResponseEntity<>(createdUser, HttpStatus.CREATED);
    }
    
    // ========== READ ==========
    
    /**
     * Get all users (no pagination)
     * GET /api/users
     */
    @GetMapping
    public ResponseEntity<List<User>> getAllUsers() {
        List<User> users = userService.getAllUsers();
        return ResponseEntity.ok(users);
    }
    
    /**
     * Get all users with pagination and sorting
     * GET /api/users/paginated?page=0&size=10&sort=name,asc
     * 
     * Parameters:
     * - page: Page number (starts at 0)
     * - size: Number of items per page
     * - sort: Sort field and direction (e.g., name,asc or id,desc)
     */
    @GetMapping("/paginated")
    public ResponseEntity<Page<User>> getAllUsersPaginated(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10") int size,
            @RequestParam(defaultValue = "id,asc") String[] sort) {
        
        // Parse sort parameter
        String sortField = sort[0];
        String sortDirection = sort.length > 1 ? sort[1] : "asc";
        
        Sort.Direction direction = sortDirection.equalsIgnoreCase("desc") 
                ? Sort.Direction.DESC 
                : Sort.Direction.ASC;
        
        Pageable pageable = PageRequest.of(page, size, Sort.by(direction, sortField));
        
        Page<User> users = userService.getAllUsersPaginated(pageable);
        return ResponseEntity.ok(users);
    }
    
    /**
     * Get user by ID
     * GET /api/users/1
     */
    @GetMapping("/{id}")
    public ResponseEntity<User> getUserById(@PathVariable Long id) {
        User user = userService.getUserByIdOrThrow(id);
        return ResponseEntity.ok(user);
    }
    
    /**
     * Get posts by user
     * GET /api/users/1/posts
     */
    @GetMapping("/{id}/posts")
    public ResponseEntity<List<Post>> getPostsByUser(@PathVariable Long id) {
        List<Post> posts = userService.getPostsByUser(id);
        return ResponseEntity.ok(posts);
    }
    
    // ========== UPDATE ==========
    
    /**
     * Update user with validation
     * PUT /api/users/1
     * Body: { "name": "Updated Name" }
     */
    @PutMapping("/{id}")
    public ResponseEntity<User> updateUser(
            @PathVariable Long id,
            @Valid @RequestBody User user) {  // ← @Valid
        User updatedUser = userService.updateUser(id, user);
        return ResponseEntity.ok(updatedUser);
    }
    
    // ========== DELETE ==========
    
    /**
     * Delete user
     * DELETE /api/users/1
     */
    @DeleteMapping("/{id}")
    public ResponseEntity<Void> deleteUser(@PathVariable Long id) {
        userService.deleteUser(id);
        return ResponseEntity.noContent().build();
    }
    
    // ========== UTILITY ==========
    
    @GetMapping("/count")
    public ResponseEntity<Long> countUsers() {
        return ResponseEntity.ok(userService.countUsers());
    }
    
    @GetMapping("/{id}/exists")
    public ResponseEntity<Boolean> userExists(@PathVariable Long id) {
        return ResponseEntity.ok(userService.userExists(id));
    }
}
```

---

### PostController with Validation and Pagination

```java
package com.example.demo.controllers;

import com.example.demo.entities.Post;
import com.example.demo.services.PostService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/posts")
@RequiredArgsConstructor
public class PostController {
    
    private final PostService postService;
    
    // ========== CREATE ==========
    
    /**
     * Create post with validation
     * POST /api/posts?authorId=1
     * Body: { "title": "My Post" }
     */
    @PostMapping
    public ResponseEntity<Post> createPost(
            @Valid @RequestBody Post post,  // ← @Valid
            @RequestParam Long authorId) {
        Post createdPost = postService.createPost(post, authorId);
        return new ResponseEntity<>(createdPost, HttpStatus.CREATED);
    }
    
    // ========== READ ==========
    
    /**
     * Get all posts (no pagination)
     * GET /api/posts
     */
    @GetMapping
    public ResponseEntity<List<Post>> getAllPosts() {
        List<Post> posts = postService.getAllPosts();
        return ResponseEntity.ok(posts);
    }
    
    /**
     * Get all posts with pagination
     * GET /api/posts/paginated?page=0&size=5&sort=title,desc
     */
    @GetMapping("/paginated")
    public ResponseEntity<Page<Post>> getAllPostsPaginated(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10") int size,
            @RequestParam(defaultValue = "id,asc") String[] sort) {
        
        String sortField = sort[0];
        String sortDirection = sort.length > 1 ? sort[1] : "asc";
        
        Sort.Direction direction = sortDirection.equalsIgnoreCase("desc") 
                ? Sort.Direction.DESC 
                : Sort.Direction.ASC;
        
        Pageable pageable = PageRequest.of(page, size, Sort.by(direction, sortField));
        
        Page<Post> posts = postService.getAllPostsPaginated(pageable);
        return ResponseEntity.ok(posts);
    }
    
    /**
     * Get post by ID
     * GET /api/posts/1
     */
    @GetMapping("/{id}")
    public ResponseEntity<Post> getPostById(@PathVariable Long id) {
        Post post = postService.getPostByIdOrThrow(id);
        return ResponseEntity.ok(post);
    }
    
    /**
     * Get posts by author (no pagination)
     * GET /api/posts/author/1
     */
    @GetMapping("/author/{authorId}")
    public ResponseEntity<List<Post>> getPostsByAuthor(@PathVariable Long authorId) {
        List<Post> posts = postService.getPostsByAuthor(authorId);
        return ResponseEntity.ok(posts);
    }
    
    /**
     * Get posts by author with pagination
     * GET /api/posts/author/1/paginated?page=0&size=5
     */
    @GetMapping("/author/{authorId}/paginated")
    public ResponseEntity<Page<Post>> getPostsByAuthorPaginated(
            @PathVariable Long authorId,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10") int size,
            @RequestParam(defaultValue = "id,asc") String[] sort) {
        
        String sortField = sort[0];
        String sortDirection = sort.length > 1 ? sort[1] : "asc";
        
        Sort.Direction direction = sortDirection.equalsIgnoreCase("desc") 
                ? Sort.Direction.DESC 
                : Sort.Direction.ASC;
        
        Pageable pageable = PageRequest.of(page, size, Sort.by(direction, sortField));
        
        Page<Post> posts = postService.getPostsByAuthorPaginated(authorId, pageable);
        return ResponseEntity.ok(posts);
    }
    
    // ========== UPDATE ==========
    
    /**
     * Update post with validation
     * PUT /api/posts/1
     * Body: { "title": "Updated Title" }
     */
    @PutMapping("/{id}")
    public ResponseEntity<Post> updatePost(
            @PathVariable Long id,
            @Valid @RequestBody Post post) {  // ← @Valid
        Post updatedPost = postService.updatePost(id, post);
        return ResponseEntity.ok(updatedPost);
    }
    
    // ========== DELETE ==========
    
    /**
     * Delete post
     * DELETE /api/posts/1
     */
    @DeleteMapping("/{id}")
    public ResponseEntity<Void> deletePost(@PathVariable Long id) {
        postService.deletePost(id);
        return ResponseEntity.noContent().build();
    }
    
    // ========== UTILITY ==========
    
    @GetMapping("/count")
    public ResponseEntity<Long> countPosts() {
        return ResponseEntity.ok(postService.countPosts());
    }
    
    @GetMapping("/author/{authorId}/count")
    public ResponseEntity<Long> countPostsByAuthor(@PathVariable Long authorId) {
        return ResponseEntity.ok(postService.countPostsByAuthor(authorId));
    }
}
```

---

## 4️⃣ Testing the Features

### Test Validation (400 Bad Request)

**Request:**

```http
POST http://localhost:8080/api/users
Content-Type: application/json

{
  "name": ""
}
```

**Response:**

```json
{
  "timestamp": "2026-02-13T18:30:00",
  "status": 400,
  "error": "Validation Failed",
  "message": "Invalid input data",
  "path": "/api/users",
  "details": [
    "name: Name is required"
  ]
}
```

---

### Test Not Found (404)

**Request:**

```http
GET http://localhost:8080/api/users/999
```

**Response:**

```json
{
  "timestamp": "2026-02-13T18:30:00",
  "status": 404,
  "error": "Not Found",
  "message": "User not found with id: 999",
  "path": "/api/users/999"
}
```

---

### Test Duplicate (409 Conflict)

**Request:**

```http
POST http://localhost:8080/api/users
Content-Type: application/json

{
  "name": "John Doe"
}
```

If "John Doe" already exists:

**Response:**

```json
{
  "timestamp": "2026-02-13T18:30:00",
  "status": 409,
  "error": "Conflict",
  "message": "User with name 'John Doe' already exists",
  "path": "/api/users"
}
```

---

### Test Pagination

**Request:**

```http
GET http://localhost:8080/api/posts/paginated?page=0&size=5&sort=title,asc
```

**Response:**

```json
{
  "content": [
    {
      "id": 1,
      "title": "First Post",
      "author": { "id": 1, "name": "John" }
    },
    {
      "id": 2,
      "title": "Second Post",
      "author": { "id": 1, "name": "John" }
    }
  ],
  "pageable": {
    "pageNumber": 0,
    "pageSize": 5,
    "sort": {
      "sorted": true,
      "unsorted": false
    }
  },
  "totalPages": 3,
  "totalElements": 15,
  "last": false,
  "first": true,
  "numberOfElements": 5,
  "size": 5,
  "number": 0
}
```

---

## 5️⃣ Pagination Response Explained

```json
{
  "content": [...],           // ← Actual data
  "totalPages": 3,            // ← Total number of pages
  "totalElements": 15,        // ← Total number of items
  "size": 5,                  // ← Items per page
  "number": 0,                // ← Current page (0-indexed)
  "first": true,              // ← Is this the first page?
  "last": false,              // ← Is this the last page?
  "numberOfElements": 5       // ← Items in current page
}
```

---

## 6️⃣ Pagination URL Examples

```http
# First page, 10 items
GET /api/posts/paginated?page=0&size=10

# Second page, 5 items
GET /api/posts/paginated?page=1&size=5

# Sort by title ascending
GET /api/posts/paginated?page=0&size=10&sort=title,asc

# Sort by id descending
GET /api/posts/paginated?page=0&size=10&sort=id,desc

# Posts by author with pagination
GET /api/posts/author/1/paginated?page=0&size=5&sort=title,asc
```

---

## 📊 Summary

### ✅ Exception Handling

- **`@ControllerAdvice`** - Global exception handler
- **Custom Exceptions** - `ResourceNotFoundException`, `BadRequestException`, `DuplicateResourceException`
- **Structured Error Response** - Consistent JSON error format
- **HTTP Status Codes** - 400, 404, 409, 500

### ✅ Validation

- **`@Valid`** - Triggers validation in controller
- **Validation Annotations** - `@NotBlank`, `@Size`, `@Email`, etc.
- **Automatic Error Messages** - Field-level validation errors
- **Custom Messages** - Defined in annotations

### ✅ Pagination

- **`Pageable`** - Interface for pagination
- **`PageRequest`** - Creates pageable object
- **`Page<T>`** - Response with metadata
- **Sorting** - Multi-field sorting support
- **Default Values** - `@RequestParam(defaultValue = "0")`

---

Now your API is production-ready with proper error handling, validation, and pagination! 🚀

Want me to add:

1. **DTOs (Data Transfer Objects)** to separate API contracts from entities?
2. **API Documentation with Swagger/OpenAPI**?
3. **Unit and Integration Tests**?
4. # Parent vs Child - Simple Answer

---

## In Your Case:

**Parent** = **User** (the "one" side)  
**Child** = **Post** (the "many" side)

---

## Why?

```
One User → Many Posts
   ↓           ↓
 Parent      Children
```

- One **parent** (User) has many **children** (Posts)
- Posts belong to a User (like kids belong to a parent)

---

## Database Proof:

```sql
posts table
┌────┬───────┬───────────┐
│ id │ title │ author_id │ ← Foreign key points to parent!
└────┴───────┴───────────┘
```

**The table with the foreign key is the CHILD.**

---

## Simple Rule:

- **@OneToMany** side = **Parent** (User)
- **@ManyToOne** side = **Child** (Post)
- # Parent/Child vs Owning/Non-Owning - Clear Rules

---

## 🎯 Two DIFFERENT Concepts!

### 1. Parent/Child = **Business Logic** (what makes sense in real world)

### 2. Owning/Non-Owning = **Technical** (who has the foreign key)

---

## 📊 Parent vs Child

### Rule: **Who can exist without the other?**

✅ **Parent** = Can exist alone  
❌ **Child** = Cannot exist without parent

### Example:

```
User (Parent) → Can exist without posts
Post (Child) → Cannot exist without user (who wrote it?)
```

### Another Example:

```
Order (Parent) → Can exist without items? No, actually...
OrderItem (Child) → Cannot exist without order

Department (Parent) → Can exist without employees
Employee (Child) → Can exist without department? Yes, actually...
```

**Parent/Child is about MEANING, not strict rules!**

---

## 🔑 Owning vs Non-Owning Side

### Rule: **Who has the foreign key in database?**

✅ **Owning Side** = Has `@JoinColumn` = Has foreign key column  
❌ **Non-Owning Side** = Has `mappedBy` = Does NOT have foreign key

### Clear Rule:

```java
// HAS @JoinColumn → OWNING SIDE
@ManyToOne
@JoinColumn(name = "author_id")  // ← OWNING SIDE!
private User author;

// HAS mappedBy → NON-OWNING SIDE
@OneToMany(mappedBy = "author")  // ← NON-OWNING SIDE!
private List<Post> posts;
```

---

## 📋 Comparison Table

|Concept|User|Post|
|---|---|---|
|**Parent/Child**|Parent|Child|
|**Owning/Non-Owning**|Non-Owning|Owning|
|**Database**|No foreign key|Has foreign key (`author_id`)|
|**Annotation**|`@OneToMany(mappedBy=...)`|`@ManyToOne + @JoinColumn`|

---

## 🎓 Simple Rules

### Parent/Child (Business Logic):

> **"Which one depends on the other to exist?"**
> 
> - User = Parent (exists independently)
> - Post = Child (needs a user)

### Owning/Non-Owning (Technical):

> **"Which entity has `@JoinColumn`?"**
> 
> - Post = Owning (has `@JoinColumn`)
> - User = Non-Owning (has `mappedBy`)

---

## 🔍 Key Insight

**They're OPPOSITE in One-to-Many relationships!**

```
User ←→ Post

Parent ≠ Owning Side
  ↓         ↓
User      Post

User is Parent BUT NOT owning side
Post is Child BUT IS owning side
```

---

## Why This Matters

### Parent/Child determines:

- ✅ Cascade operations (parent → child)
- ✅ orphanRemoval (remove from parent → delete child)

### Owning Side determines:

- ✅ Which entity you MUST save first
- ✅ Which side controls the relationship in database

---

## 💡 Remember:

**In @OneToMany/@ManyToOne:**

- **Many side** (Post) = Owning side = Child
- **One side** (User) = Non-owning side = Parent

