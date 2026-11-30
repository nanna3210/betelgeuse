---
notion_page_id: 3f5db6aa-17a8-81d1-92e8-f093ac450372
---
# 📦 DTOs, Swagger Documentation, and Testing

---

## 1️⃣ DTOs (Data Transfer Objects)

### Why Use DTOs?

1. **Security** - Don't expose internal entity structure
2. **Flexibility** - Different views for different endpoints
3. **Performance** - Send only needed data
4. **Versioning** - Change API without changing entities
5. **Avoid Circular References** - No infinite JSON loops

---

### Create DTO Package Structure

```
src/main/java/com/example/demo/dto/
├── UserDTO.java
├── UserCreateDTO.java
├── UserUpdateDTO.java
├── PostDTO.java
├── PostCreateDTO.java
└── PostUpdateDTO.java
```

---

### User DTOs

```java
package com.example.demo.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.util.List;

/**
 * DTO for returning user data (includes posts)
 */
@Data
@AllArgsConstructor
@NoArgsConstructor
public class UserDTO {
    private Long id;
    private String name;
    private List<PostDTO> posts;  // Nested posts (without author to avoid circular reference)
    private int postCount;  // Derived field
}
```

```java
package com.example.demo.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

/**
 * DTO for creating a new user
 */
@Data
@AllArgsConstructor
@NoArgsConstructor
public class UserCreateDTO {
    
    @NotBlank(message = "Name is required")
    @Size(min = 2, max = 100, message = "Name must be between 2 and 100 characters")
    private String name;
}
```

```java
package com.example.demo.dto;

import jakarta.validation.constraints.Size;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

/**
 * DTO for updating user
 */
@Data
@AllArgsConstructor
@NoArgsConstructor
public class UserUpdateDTO {
    
    @Size(min = 2, max = 100, message = "Name must be between 2 and 100 characters")
    private String name;  // Optional - only update if provided
}
```

```java
package com.example.demo.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

/**
 * Simplified user DTO (without posts - used in PostDTO)
 */
@Data
@AllArgsConstructor
@NoArgsConstructor
public class UserSimpleDTO {
    private Long id;
    private String name;
}
```

---

### Post DTOs

```java
package com.example.demo.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

/**
 * DTO for returning post data (includes author)
 */
@Data
@AllArgsConstructor
@NoArgsConstructor
public class PostDTO {
    private Long id;
    private String title;
    private UserSimpleDTO author;  // Simplified author (no posts to avoid circular reference)
}
```

```java
package com.example.demo.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

/**
 * DTO for creating a new post
 */
@Data
@AllArgsConstructor
@NoArgsConstructor
public class PostCreateDTO {
    
    @NotBlank(message = "Title is required")
    @Size(min = 3, max = 200, message = "Title must be between 3 and 200 characters")
    private String title;
    
    @NotNull(message = "Author ID is required")
    private Long authorId;
}
```

```java
package com.example.demo.dto;

import jakarta.validation.constraints.Size;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

/**
 * DTO for updating post
 */
@Data
@AllArgsConstructor
@NoArgsConstructor
public class PostUpdateDTO {
    
    @Size(min = 3, max = 200, message = "Title must be between 3 and 200 characters")
    private String title;  // Optional
}
```

---

### Mapper Classes (Entity ↔ DTO Conversion)

```java
package com.example.demo.mapper;

import com.example.demo.dto.*;
import com.example.demo.entities.User;
import com.example.demo.entities.Post;
import org.springframework.stereotype.Component;

import java.util.List;
import java.util.stream.Collectors;

@Component
public class UserMapper {
    
    /**
     * Convert Entity to DTO
     */
    public UserDTO toDTO(User user) {
        if (user == null) return null;
        
        UserDTO dto = new UserDTO();
        dto.setId(user.getId());
        dto.setName(user.getName());
        
        // Convert posts (without author to avoid circular reference)
        if (user.getPosts() != null) {
            List<PostDTO> postDTOs = user.getPosts().stream()
                    .map(this::toPostDTOWithoutAuthor)
                    .collect(Collectors.toList());
            dto.setPosts(postDTOs);
            dto.setPostCount(postDTOs.size());
        } else {
            dto.setPostCount(0);
        }
        
        return dto;
    }
    
    /**
     * Convert Entity to Simple DTO (no posts)
     */
    public UserSimpleDTO toSimpleDTO(User user) {
        if (user == null) return null;
        
        return new UserSimpleDTO(
                user.getId(),
                user.getName()
        );
    }
    
    /**
     * Convert CreateDTO to Entity
     */
    public User toEntity(UserCreateDTO dto) {
        if (dto == null) return null;
        
        User user = new User();
        user.setName(dto.getName());
        return user;
    }
    
    /**
     * Update entity from UpdateDTO
     */
    public void updateEntityFromDTO(User user, UserUpdateDTO dto) {
        if (dto.getName() != null) {
            user.setName(dto.getName());
        }
    }
    
    /**
     * Helper: Convert Post to PostDTO without author
     */
    private PostDTO toPostDTOWithoutAuthor(Post post) {
        PostDTO dto = new PostDTO();
        dto.setId(post.getId());
        dto.setTitle(post.getTitle());
        dto.setAuthor(null);  // Don't include author to avoid circular reference
        return dto;
    }
    
    /**
     * Convert list of entities to DTOs
     */
    public List<UserDTO> toDTOList(List<User> users) {
        return users.stream()
                .map(this::toDTO)
                .collect(Collectors.toList());
    }
}
```

```java
package com.example.demo.mapper;

import com.example.demo.dto.*;
import com.example.demo.entities.Post;
import com.example.demo.entities.User;
import org.springframework.stereotype.Component;

import java.util.List;
import java.util.stream.Collectors;

@Component
public class PostMapper {
    
    private final UserMapper userMapper;
    
    public PostMapper(UserMapper userMapper) {
        this.userMapper = userMapper;
    }
    
    /**
     * Convert Entity to DTO
     */
    public PostDTO toDTO(Post post) {
        if (post == null) return null;
        
        PostDTO dto = new PostDTO();
        dto.setId(post.getId());
        dto.setTitle(post.getTitle());
        
        // Include simplified author
        if (post.getAuthor() != null) {
            dto.setAuthor(userMapper.toSimpleDTO(post.getAuthor()));
        }
        
        return dto;
    }
    
    /**
     * Convert CreateDTO to Entity
     */
    public Post toEntity(PostCreateDTO dto) {
        if (dto == null) return null;
        
        Post post = new Post();
        post.setTitle(dto.getTitle());
        return post;
    }
    
    /**
     * Update entity from UpdateDTO
     */
    public void updateEntityFromDTO(Post post, PostUpdateDTO dto) {
        if (dto.getTitle() != null) {
            post.setTitle(dto.getTitle());
        }
    }
    
    /**
     * Convert list of entities to DTOs
     */
    public List<PostDTO> toDTOList(List<Post> posts) {
        return posts.stream()
                .map(this::toDTO)
                .collect(Collectors.toList());
    }
}
```

---

### Update Services to Use DTOs

```java
package com.example.demo.services;

import com.example.demo.dto.*;
import com.example.demo.entities.User;
import com.example.demo.exceptions.DuplicateResourceException;
import com.example.demo.exceptions.ResourceNotFoundException;
import com.example.demo.mapper.UserMapper;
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
    private final UserMapper userMapper;
    
    @Transactional
    public UserDTO createUser(UserCreateDTO dto) {
        - // Check duplicate
        if (userRepository.existsByName(dto.getName())) {
            throw new DuplicateResourceException("User with name '" + dto.getName() + "' already exists");
        }
        
        User user = userMapper.toEntity(dto);
        User savedUser = userRepository.save(user);
        return userMapper.toDTO(savedUser);
    }
    
    public UserDTO getUserById(Long id) {
        User user = userRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("User not found with id: " + id));
        return userMapper.toDTO(user);
    }
    
    public List<UserDTO> getAllUsers() {
        List<User> users = userRepository.findAll();
        return userMapper.toDTOList(users);
    }
    
    public Page<UserDTO> getAllUsersPaginated(Pageable pageable) {
        Page<User> users = userRepository.findAll(pageable);
        return users.map(userMapper::toDTO);
    }
    
    @Transactional
    public UserDTO updateUser(Long id, UserUpdateDTO dto) {
        User user = userRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("User not found with id: " + id));
        
        // Check duplicate name
        if (dto.getName() != null && !user.getName().equals(dto.getName())) {
            if (userRepository.existsByName(dto.getName())) {
                throw new DuplicateResourceException("User with name '" + dto.getName() + "' already exists");
            }
        }
        
        userMapper.updateEntityFromDTO(user, dto);
        User updatedUser = userRepository.save(user);
        return userMapper.toDTO(updatedUser);
    }
    
    @Transactional
    public void deleteUser(Long id) {
        if (!userRepository.existsById(id)) {
            throw new ResourceNotFoundException("User not found with id: " + id);
        }
        userRepository.deleteById(id);
    }
    
    public long countUsers() {
        return userRepository.count();
    }
}
```

```java
package com.example.demo.services;

import com.example.demo.dto.*;
import com.example.demo.entities.Post;
import com.example.demo.entities.User;
import com.example.demo.exceptions.ResourceNotFoundException;
import com.example.demo.mapper.PostMapper;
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
    private final PostMapper postMapper;
    
    @Transactional
    public PostDTO createPost(PostCreateDTO dto) {
        User author = userRepository.findById(dto.getAuthorId())
                .orElseThrow(() -> new ResourceNotFoundException("User not found with id: " + dto.getAuthorId()));
        
        Post post = postMapper.toEntity(dto);
        post.setAuthor(author);
        
        Post savedPost = postRepository.save(post);
        return postMapper.toDTO(savedPost);
    }
    
    public PostDTO getPostById(Long id) {
        Post post = postRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Post not found with id: " + id));
        return postMapper.toDTO(post);
    }
    
    public List<PostDTO> getAllPosts() {
        List<Post> posts = postRepository.findAll();
        return postMapper.toDTOList(posts);
    }
    
    public Page<PostDTO> getAllPostsPaginated(Pageable pageable) {
        Page<Post> posts = postRepository.findAll(pageable);
        return posts.map(postMapper::toDTO);
    }
    
    public List<PostDTO> getPostsByAuthor(Long authorId) {
        if (!userRepository.existsById(authorId)) {
            throw new ResourceNotFoundException("User not found with id: " + authorId);
        }
        List<Post> posts = postRepository.findByAuthorId(authorId);
        return postMapper.toDTOList(posts);
    }
    
    public Page<PostDTO> getPostsByAuthorPaginated(Long authorId, Pageable pageable) {
        if (!userRepository.existsById(authorId)) {
            throw new ResourceNotFoundException("User not found with id: " + authorId);
        }
        Page<Post> posts = postRepository.findByAuthorId(authorId, pageable);
        return posts.map(postMapper::toDTO);
    }
    
    @Transactional
    public PostDTO updatePost(Long id, PostUpdateDTO dto) {
        Post post = postRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Post not found with id: " + id));
        
        postMapper.updateEntityFromDTO(post, dto);
        Post updatedPost = postRepository.save(post);
        return postMapper.toDTO(updatedPost);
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

### Update Controllers to Use DTOs

```java
package com.example.demo.controllers;

import com.example.demo.dto.*;
import com.example.demo.services.UserService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.responses.ApiResponse;
import io.swagger.v3.oas.annotations.responses.ApiResponses;
import io.swagger.v3.oas.annotations.tags.Tag;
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
@Tag(name = "User Management", description = "APIs for managing users")
public class UserController {
    
    private final UserService userService;
    
    @Operation(summary = "Create a new user", description = "Creates a new user with the provided information")
    @ApiResponses(value = {
            @ApiResponse(responseCode = "201", description = "User created successfully"),
            @ApiResponse(responseCode = "400", description = "Invalid input"),
            @ApiResponse(responseCode = "409", description = "User already exists")
    })
    @PostMapping
    public ResponseEntity<UserDTO> createUser(@Valid @RequestBody UserCreateDTO dto) {
        UserDTO createdUser = userService.createUser(dto);
        return new ResponseEntity<>(createdUser, HttpStatus.CREATED);
    }
    
    @Operation(summary = "Get all users")
    @GetMapping
    public ResponseEntity<List<UserDTO>> getAllUsers() {
        List<UserDTO> users = userService.getAllUsers();
        return ResponseEntity.ok(users);
    }
    
    @Operation(summary = "Get users with pagination", description = "Returns paginated list of users")
    @GetMapping("/paginated")
    public ResponseEntity<Page<UserDTO>> getAllUsersPaginated(
            @Parameter(description = "Page number (0-indexed)") @RequestParam(defaultValue = "0") int page,
            @Parameter(description = "Number of items per page") @RequestParam(defaultValue = "10") int size,
            @Parameter(description = "Sort field and direction") @RequestParam(defaultValue = "id,asc") String[] sort) {
        
        String sortField = sort[0];
        String sortDirection = sort.length > 1 ? sort[1] : "asc";
        Sort.Direction direction = sortDirection.equalsIgnoreCase("desc") ? Sort.Direction.DESC : Sort.Direction.ASC;
        
        Pageable pageable = PageRequest.of(page, size, Sort.by(direction, sortField));
        Page<UserDTO> users = userService.getAllUsersPaginated(pageable);
        return ResponseEntity.ok(users);
    }
    
    @Operation(summary = "Get user by ID")
    @ApiResponses(value = {
            @ApiResponse(responseCode = "200", description = "User found"),
            @ApiResponse(responseCode = "404", description = "User not found")
    })
    @GetMapping("/{id}")
    public ResponseEntity<UserDTO> getUserById(@PathVariable Long id) {
        UserDTO user = userService.getUserById(id);
        return ResponseEntity.ok(user);
    }
    
    @Operation(summary = "Update user")
    @PutMapping("/{id}")
    public ResponseEntity<UserDTO> updateUser(
            @PathVariable Long id,
            @Valid @RequestBody UserUpdateDTO dto) {
        UserDTO updatedUser = userService.updateUser(id, dto);
        return ResponseEntity.ok(updatedUser);
    }
    
    @Operation(summary = "Delete user")
    @DeleteMapping("/{id}")
    public ResponseEntity<Void> deleteUser(@PathVariable Long id) {
        userService.deleteUser(id);
        return ResponseEntity.noContent().build();
    }
    
    @Operation(summary = "Count total users")
    @GetMapping("/count")
    public ResponseEntity<Long> countUsers() {
        return ResponseEntity.ok(userService.countUsers());
    }
}
```

```java
package com.example.demo.controllers;

import com.example.demo.dto.*;
import com.example.demo.services.PostService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.tags.Tag;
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
@Tag(name = "Post Management", description = "APIs for managing posts")
public class PostController {
    
    private final PostService postService;
    
    @Operation(summary = "Create a new post")
    @PostMapping
    public ResponseEntity<PostDTO> createPost(@Valid @RequestBody PostCreateDTO dto) {
        PostDTO createdPost = postService.createPost(dto);
        return new ResponseEntity<>(createdPost, HttpStatus.CREATED);
    }
    
    @Operation(summary = "Get all posts")
    @GetMapping
    public ResponseEntity<List<PostDTO>> getAllPosts() {
        List<PostDTO> posts = postService.getAllPosts();
        return ResponseEntity.ok(posts);
    }
    
    @Operation(summary = "Get posts with pagination")
    @GetMapping("/paginated")
    public ResponseEntity<Page<PostDTO>> getAllPostsPaginated(
            @Parameter(description = "Page number") @RequestParam(defaultValue = "0") int page,
            @Parameter(description = "Items per page") @RequestParam(defaultValue = "10") int size,
            @Parameter(description = "Sort field,direction") @RequestParam(defaultValue = "id,asc") String[] sort) {
        
        String sortField = sort[0];
        String sortDirection = sort.length > 1 ? sort[1] : "asc";
        Sort.Direction direction = sortDirection.equalsIgnoreCase("desc") ? Sort.Direction.DESC : Sort.Direction.ASC;
        
        Pageable pageable = PageRequest.of(page, size, Sort.by(direction, sortField));
        Page<PostDTO> posts = postService.getAllPostsPaginated(pageable);
        return ResponseEntity.ok(posts);
    }
    
    @Operation(summary = "Get post by ID")
    @GetMapping("/{id}")
    public ResponseEntity<PostDTO> getPostById(@PathVariable Long id) {
        PostDTO post = postService.getPostById(id);
        return ResponseEntity.ok(post);
    }
    
    @Operation(summary = "Get posts by author")
    @GetMapping("/author/{authorId}")
    public ResponseEntity<List<PostDTO>> getPostsByAuthor(@PathVariable Long authorId) {
        List<PostDTO> posts = postService.getPostsByAuthor(authorId);
        return ResponseEntity.ok(posts);
    }
    
    @Operation(summary = "Get posts by author with pagination")
    @GetMapping("/author/{authorId}/paginated")
    public ResponseEntity<Page<PostDTO>> getPostsByAuthorPaginated(
            @PathVariable Long authorId,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10") int size,
            @RequestParam(defaultValue = "id,asc") String[] sort) {
        
        String sortField = sort[0];
        String sortDirection = sort.length > 1 ? sort[1] : "asc";
        Sort.Direction direction = sortDirection.equalsIgnoreCase("desc") ? Sort.Direction.DESC : Sort.Direction.ASC;
        
        Pageable pageable = PageRequest.of(page, size, Sort.by(direction, sortField));
        Page<PostDTO> posts = postService.getPostsByAuthorPaginated(authorId, pageable);
        return ResponseEntity.ok(posts);
    }
    
    @Operation(summary = "Update post")
    @PutMapping("/{id}")
    public ResponseEntity<PostDTO> updatePost(
            @PathVariable Long id,
            @Valid @RequestBody PostUpdateDTO dto) {
        PostDTO updatedPost = postService.updatePost(id, dto);
        return ResponseEntity.ok(updatedPost);
    }
    
    @Operation(summary = "Delete post")
    @DeleteMapping("/{id}")
    public ResponseEntity<Void> deletePost(@PathVariable Long id) {
        postService.deletePost(id);
        return ResponseEntity.noContent().build();
    }
    
    @Operation(summary = "Count all posts")
    @GetMapping("/count")
    public ResponseEntity<Long> countPosts() {
        return ResponseEntity.ok(postService.countPosts());
    }
}
```

---

## 2️⃣ Swagger/OpenAPI Documentation

### Add Dependencies

```xml
<!-- In pom.xml -->
<dependency>
    <groupId>org.springdoc</groupId>
    <artifactId>springdoc-openapi-starter-webmvc-ui</artifactId>
    <version>2.3.0</version>
</dependency>
```

---

### Configure Swagger

```java
package com.example.demo.config;

import io.swagger.v3.oas.models.OpenAPI;
import io.swagger.v3.oas.models.info.Contact;
import io.swagger.v3.oas.models.info.Info;
import io.swagger.v3.oas.models.info.License;
import io.swagger.v3.oas.models.servers.Server;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

import java.util.List;

@Configuration
public class OpenAPIConfig {
    
    @Bean
    public OpenAPI customOpenAPI() {
        Server devServer = new Server();
        devServer.setUrl("http://localhost:8080");
        devServer.setDescription("Development Server");
        
        Contact contact = new Contact();
        contact.setEmail("your-email@example.com");
        contact.setName("Your Name");
        contact.setUrl("https://your-website.com");
        
        License license = new License()
                .name("MIT License")
                .url("https://choosealicense.com/licenses/mit/");
        
        Info info = new Info()
                .title("User-Post Management API")
                .version("1.0.0")
                .contact(contact)
                .description("REST API for managing users and their posts with pagination, validation, and error handling")
                .termsOfService("https://your-website.com/terms")
                .license(license);
        
        return new OpenAPI()
                .info(info)
                .servers(List.of(devServer));
    }
}
```

---

### Access Swagger UI

After starting your application, go to:

```
http://localhost:8080/swagger-ui/index.html
```

Or OpenAPI JSON:

```
http://localhost:8080/v3/api-docs
```

---

## 3️⃣ Unit and Integration Tests

### Add Test Dependencies

```xml
<!-- Already included in spring-boot-starter-test -->
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-test</artifactId>
    <scope>test</scope>
</dependency>

<!-- For testing REST endpoints -->
<dependency>
    <groupId>io.rest-assured</groupId>
    <artifactId>rest-assured</artifactId>
    <scope>test</scope>
</dependency>
```

---

### Unit Tests for Services

```java
package com.example.demo.services;

import com.example.demo.dto.UserCreateDTO;
import com.example.demo.dto.UserDTO;
import com.example.demo.entities.User;
import com.example.demo.exceptions.DuplicateResourceException;
import com.example.demo.exceptions.ResourceNotFoundException;
import com.example.demo.mapper.UserMapper;
import com.example.demo.repositories.UserRepository;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.Optional;

import static org.assertj.core.api.Assertions.*;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class UserServiceTest {
    
    @Mock
    private UserRepository userRepository;
    
    @Mock
    private UserMapper userMapper;
    
    @InjectMocks
    private UserService userService;
    
    private User user;
    private UserDTO userDTO;
    private UserCreateDTO userCreateDTO;
    
    @BeforeEach
    void setUp() {
        user = new User();
        user.setId(1L);
        user.setName("John Doe");
        
        userDTO = new UserDTO();
        userDTO.setId(1L);
        userDTO.setName("John Doe");
        
        userCreateDTO = new UserCreateDTO();
        userCreateDTO.setName("John Doe");
    }
    
    @Test
    @DisplayName("Should create user successfully")
    void testCreateUser_Success() {
        // Given
        when(userRepository.existsByName(userCreateDTO.getName())).thenReturn(false);
        when(userMapper.toEntity(userCreateDTO)).thenReturn(user);
        when(userRepository.save(user)).thenReturn(user);
        when(userMapper.toDTO(user)).thenReturn(userDTO);
        
        // When
        UserDTO result = userService.createUser(userCreateDTO);
        
        // Then
        assertThat(result).isNotNull();
        assertThat(result.getName()).isEqualTo("John Doe");
        
        verify(userRepository, times(1)).existsByName("John Doe");
        verify(userRepository, times(1)).save(user);
        verify(userMapper, times(1)).toDTO(user);
    }
    
    @Test
    @DisplayName("Should throw exception when creating duplicate user")
    void testCreateUser_DuplicateName() {
        // Given
        when(userRepository.existsByName(userCreateDTO.getName())).thenReturn(true);
        
        // When & Then
        assertThatThrownBy(() -> userService.createUser(userCreateDTO))
                .isInstanceOf(DuplicateResourceException.class)
                .hasMessageContaining("User with name 'John Doe' already exists");
        
        verify(userRepository, never()).save(any());
    }
    
    @Test
    @DisplayName("Should get user by ID successfully")
    void testGetUserById_Success() {
        // Given
        when(userRepository.findById(1L)).thenReturn(Optional.of(user));
        when(userMapper.toDTO(user)).thenReturn(userDTO);
        
        // When
        UserDTO result = userService.getUserById(1L);
        
        // Then
        assertThat(result).isNotNull();
        assertThat(result.getId()).isEqualTo(1L);
        assertThat(result.getName()).isEqualTo("John Doe");
    }
    
    @Test
    @DisplayName("Should throw exception when user not found")
    void testGetUserById_NotFound() {
        // Given
        when(userRepository.findById(999L)).thenReturn(Optional.empty());
        
        // When & Then
        assertThatThrownBy(() -> userService.getUserById(999L))
                .isInstanceOf(ResourceNotFoundException.class)
                .hasMessageContaining("User not found with id: 999");
    }
    
    @Test
    @DisplayName("Should delete user successfully")
    void testDeleteUser_Success() {
        // Given
        when(userRepository.existsById(1L)).thenReturn(true);
        doNothing().when(userRepository).deleteById(1L);
        
        // When
        userService.deleteUser(1L);
        
        // Then
        verify(userRepository, times(1)).deleteById(1L);
    }
    
    @Test
    @DisplayName("Should throw exception when deleting non-existent user")
    void testDeleteUser_NotFound() {
        // Given
        when(userRepository.existsById(999L)).thenReturn(false);
        
        // When & Then
        assertThatThrownBy(() -> userService.deleteUser(999L))
                .isInstanceOf(ResourceNotFoundException.class)
                .hasMessageContaining("User not found with id: 999");
        
        verify(userRepository, never()).deleteById(any());
    }
}
```

---

### Integration Tests for Controllers

```java
package com.example.demo.controllers;

import com.example.demo.dto.UserCreateDTO;
import com.example.demo.dto.UserDTO;
import com.example.demo.entities.User;
import com.example.demo.repositories.UserRepository;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.transaction.annotation.Transactional;

import static org.hamcrest.Matchers.*;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@SpringBootTest
@AutoConfigureMockMvc
@Transactional  // Rollback after each test
class UserControllerIntegrationTest {
    
    @Autowired
    private MockMvc mockMvc;
    
    @Autowired
    private UserRepository userRepository;
    
    @Autowired
    private ObjectMapper objectMapper;
    
    @BeforeEach
    void setUp() {
        userRepository.deleteAll();
    }
    
    @Test
    @DisplayName("POST /api/users - Should create user successfully")
    void testCreateUser_Success() throws Exception {
        UserCreateDTO dto = new UserCreateDTO();
        dto.setName("John Doe");
        
        mockMvc.perform(post("/api/users")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(dto)))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.id").exists())
                .andExpect(jsonPath("$.name").value("John Doe"));
    }
    
    @Test
    @DisplayName("POST /api/users - Should return 400 for invalid input")
    void testCreateUser_InvalidInput() throws Exception {
        UserCreateDTO dto = new UserCreateDTO();
        dto.setName("");  // Invalid - empty name
        
        mockMvc.perform(post("/api/users")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(dto)))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.error").value("Validation Failed"));
    }
    
    @Test
    @DisplayName("POST /api/users - Should return 409 for duplicate name")
    void testCreateUser_DuplicateName() throws Exception {
        // Create first user
        User user = new User();
        user.setName("John Doe");
        userRepository.save(user);
        
        // Try to create duplicate
        UserCreateDTO dto = new UserCreateDTO();
        dto.setName("John Doe");
        
        mockMvc.perform(post("/api/users")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(dto)))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.error").value("Conflict"));
    }
    
    @Test
    @DisplayName("GET /api/users/{id} - Should return user")
    void testGetUserById_Success() throws Exception {
        User user = new User();
        user.setName("John Doe");
        user = userRepository.save(user);
        
        mockMvc.perform(get("/api/users/" + user.getId()))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.id").value(user.getId()))
                .andExpect(jsonPath("$.name").value("John Doe"));
    }
    
    @Test
    @DisplayName("GET /api/users/{id} - Should return 404 for non-existent user")
    void testGetUserById_NotFound() throws Exception {
        mockMvc.perform(get("/api/users/999"))
                .andExpect(status().isNotFound())
                .andExpect(jsonPath("$.error").value("Not Found"));
    }
    
    @Test
    @DisplayName("GET /api/users - Should return all users")
    void testGetAllUsers() throws Exception {
        // Create test data
        User user1 = new User();
        user1.setName("John");
        userRepository.save(user1);
        
        User user2 = new User();
        user2.setName("Jane");
        userRepository.save(user2);
        
        mockMvc.perform(get("/api/users"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$", hasSize(2)))
                .andExpect(jsonPath("$[0].name").value("John"))
                .andExpect(jsonPath("$[1].name").value("Jane"));
    }
    
    @Test
    @DisplayName("GET /api/users/paginated - Should return paginated users")
    void testGetUsersPaginated() throws Exception {
        // Create 15 users
        for (int i = 1; i <= 15; i++) {
            User user = new User();
            user.setName("User " + i);
            userRepository.save(user);
        }
        
        mockMvc.perform(get("/api/users/paginated")
                        .param("page", "0")
                        .param("size", "5")
                        .param("sort", "name,asc"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.content", hasSize(5)))
                .andExpect(jsonPath("$.totalElements").value(15))
                .andExpect(jsonPath("$.totalPages").value(3))
                .andExpect(jsonPath("$.number").value(0))
                .andExpect(jsonPath("$.size").value(5));
    }
    
    @Test
    @DisplayName("DELETE /api/users/{id} - Should delete user")
    void testDeleteUser_Success() throws Exception {
        User user = new User();
        user.setName("John Doe");
        user = userRepository.save(user);
        
        mockMvc.perform(delete("/api/users/" + user.getId()))
                .andExpect(status().isNoContent());
        
        // Verify deletion
        mockMvc.perform(get("/api/users/" + user.getId()))
                .andExpect(status().isNotFound());
    }
}
```

---

### Repository Tests

```java
package com.example.demo.repositories;

import com.example.demo.entities.User;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.orm.jpa.DataJpaTest;

import java.util.Optional;

import static org.assertj.core.api.Assertions.*;

@DataJpaTest  // Sets up in-memory database for testing
class UserRepositoryTest {
    
    @Autowired
    private UserRepository userRepository;
    
    @Test
    @DisplayName("Should save and find user by ID")
    void testSaveAndFindById() {
        // Given
        User user = new User();
        user.setName("John Doe");
        
        // When
        User savedUser = userRepository.save(user);
        Optional<User> foundUser = userRepository.findById(savedUser.getId());
        
        // Then
        assertThat(foundUser).isPresent();
        assertThat(foundUser.get().getName()).isEqualTo("John Doe");
    }
    
    @Test
    @DisplayName("Should find user by name")
    void testFindByName() {
        // Given
        User user = new User();
        user.setName("Jane Doe");
        userRepository.save(user);
        
        // When
        Optional<User> foundUser = userRepository.findByName("Jane Doe");
        
        // Then
        assertThat(foundUser).isPresent();
        assertThat(foundUser.get().getName()).isEqualTo("Jane Doe");
    }
    
    @Test
    @DisplayName("Should check if user exists by name")
    void testExistsByName() {
        // Given
        User user = new User();
        user.setName("Test User");
        userRepository.save(user);
        
        // When
        boolean exists = userRepository.existsByName("Test User");
        boolean notExists = userRepository.existsByName("Non Existent");
        
        // Then
        assertThat(exists).isTrue();
        assertThat(notExists).isFalse();
    }
    
    @Test
    @DisplayName("Should delete user")
    void testDeleteUser() {
        // Given
        User user = new User();
        user.setName("To Delete");
        user = userRepository.save(user);
        Long userId = user.getId();
        
        // When
        userRepository.deleteById(userId);
        
        // Then
        Optional<User> foundUser = userRepository.findById(userId);
        assertThat(foundUser).isEmpty();
    }
}
```

---

### Test Configuration (Optional)

```yaml
# src/test/resources/application-test.yml
spring:
  datasource:
    url: jdbc:h2:mem:testdb
    driver-class-name: org.h2.Driver
    username: sa
    password:
  
  jpa:
    hibernate:
      ddl-auto: create-drop
    show-sql: true
    properties:
      hibernate:
        format_sql: true
  
  h2:
    console:
      enabled: true

logging:
  level:
    org.hibernate.SQL: DEBUG
    org.hibernate.type.descriptor.sql.BasicBinder: TRACE
```

---

## 4️⃣ Running Tests

### Run All Tests

```bash
mvn test
```

### Run Specific Test Class

```bash
mvn test -Dtest=UserServiceTest
```

### Run Tests with Coverage

```bash
mvn clean test jacoco:report
```

### View Coverage Report

```
target/site/jacoco/index.html
```

---

## 📊 Summary

### ✅ DTOs

- **Separation of Concerns** - API contracts independent from entities
- **Security** - Don't expose internal structure
- **Flexibility** - Different DTOs for create/update/response
- **Mappers** - Convert between entities and DTOs
- **No Circular References** - Cleaner JSON responses

### ✅ Swagger/OpenAPI

- **Auto-generated Documentation** - UI at `/swagger-ui/index.html`
- **Interactive Testing** - Test APIs directly from browser
- **Annotations** - `@Operation`, `@Parameter`, `@Tag`
- **Customization** - Configure title, description, servers

### ✅ Testing

- **Unit Tests** - Test services in isolation with Mockito
- **Integration Tests** - Test full request-response cycle
- **Repository Tests** - Test database queries with `@DataJpaTest`
- **Assertions** - Use AssertJ for readable assertions
- **Coverage** - Measure with JaCoCo

---

## 🎯 Final Project Structure

```
src/
├── main/
│   ├── java/com/example/demo/
│   │   ├── controllers/
│   │   │   ├── UserController.java
│   │   │   └── PostController.java
│   │   ├── services/
│   │   │   ├── UserService.java
│   │   │   └── PostService.java
│   │   ├── repositories/
│   │   │   ├── UserRepository.java
│   │   │   └── PostRepository.java
│   │   ├── entities/
│   │   │   ├── User.java
│   │   │   └── Post.java
│   │   ├── dto/
│   │   │   ├── UserDTO.java
│   │   │   ├── UserCreateDTO.java
│   │   │   ├── UserUpdateDTO.java
│   │   │   ├── UserSimpleDTO.java
│   │   │   ├── PostDTO.java
│   │   │   ├── PostCreateDTO.java
│   │   │   ├── PostUpdateDTO.java
│   │   │   └── ErrorResponse.java
│   │   ├── mapper/
│   │   │   ├── UserMapper.java
│   │   │   └── PostMapper.java
│   │   ├── exceptions/
│   │   │   ├── ResourceNotFoundException.java
│   │   │   ├── BadRequestException.java
│   │   │   ├── DuplicateResourceException.java
│   │   │   └── GlobalExceptionHandler.java
│   │   ├── config/
│   │   │   └── OpenAPIConfig.java
│   │   └── DemoApplication.java
│   └── resources/
│       └── application.yml
└── test/
    ├── java/com/example/demo/
    │   ├── controllers/
    │   │   └── UserControllerIntegrationTest.java
    │   ├── services/
    │   │   └── UserServiceTest.java
    │   └── repositories/
    │       └── UserRepositoryTest.java
    └── resources/
        └── application-test.yml
```

---

Congratulations! 🎉 You now have a **production-ready Spring Boot REST API** with:

- ✅ DTOs for clean API contracts
- ✅ Comprehensive error handling
- ✅ Input validation
- ✅ Pagination and sorting
- ✅ Auto-generated API documentation
- ✅ Complete test coverage

Is there anything specific you'd like me to explain further? 😊

# 🎯 Why We Mock Everything - Simple Explanation

---

## 🤔 The Problem

```java
@InjectMocks
private UserService userService;  // We're testing THIS

@Mock
private UserRepository userRepository;  // This is FAKE
@Mock
private UserMapper userMapper;  // This is FAKE
```

**The issue:** When we test `userService.createUser()`, it calls methods on **fake objects** that do nothing by default!

---

## 📖 What Happens Without Mocking

```java
// This is what createUser() does:
public UserDTO createUser(UserCreateDTO dto) {
    if (userRepository.existsByName(dto.getName())) {  // ❌ Returns null! Not false!
        throw new Exception("Duplicate");
    }
    
    User user = userMapper.toEntity(dto);  // ❌ Returns null!
    User saved = userRepository.save(user);  // ❌ Returns null!
    return userMapper.toDTO(saved);  // ❌ Returns null!
}
```

**Without mocking, everything returns `null`** → Your test crashes! 💥

---

## ✅ Why We Need Each `when()`

### Line 1: Mock Duplicate Check

```java
when(userRepository.existsByName(userCreateDTO.getName())).thenReturn(false);
```

**Translation:**

> "When `userRepository.existsByName("John Doe")` is called, return `false`"

**Why?**

- We want to test the **success case** (no duplicate)
- Without this, it returns `null` → test fails

**What it controls:**

```java
if (userRepository.existsByName(dto.getName())) {  // Returns false
    // This block is skipped! ✅
}
// Continues to create user ✅
```

---

### Line 2: Mock DTO → Entity Conversion

```java
when(userMapper.toEntity(userCreateDTO)).thenReturn(user);
```

**Translation:**

> "When `userMapper.toEntity(userCreateDTO)` is called, return this `user` object"

**Why?**

- The real mapper is fake, doesn't do anything
- We need to provide the `User` entity manually

**What it controls:**

```java
User user = userMapper.toEntity(dto);  // Returns our test User object ✅
```

---

### Line 3: Mock Save Operation

```java
when(userRepository.save(user)).thenReturn(user);
```

**Translation:**

> "When `userRepository.save(user)` is called, return that same `user`"

**Why?**

- The fake repository doesn't save to a real database
- Real repository would return the saved user with generated ID
- We simulate that behavior

**What it controls:**

```java
User savedUser = userRepository.save(user);  // Returns our user ✅
```

---

### Line 4: Mock Entity → DTO Conversion

```java
when(userMapper.toDTO(user)).thenReturn(userDTO);
```

**Translation:**

> "When `userMapper.toDTO(user)` is called, return this `userDTO`"

**Why?**

- The fake mapper doesn't do real conversion
- We need to provide the DTO manually

**What it controls:**

```java
return userMapper.toDTO(savedUser);  // Returns our test UserDTO ✅
```

---

## 🎭 Complete Flow

### What the Service Does:

```java
public UserDTO createUser(UserCreateDTO dto) {
    // Step 1: Check duplicate
    if (userRepository.existsByName(dto.getName())) {
        throw new DuplicateException();
    }
    
    // Step 2: Convert DTO to Entity
    User user = userMapper.toEntity(dto);
    
    // Step 3: Save to database
    User savedUser = userRepository.save(user);
    
    // Step 4: Convert Entity to DTO
    return userMapper.toDTO(savedUser);
}
```

### What We Mock (Control Each Step):

```java
// Control Step 1: Make duplicate check return false
when(userRepository.existsByName(...)).thenReturn(false);

// Control Step 2: Provide the entity
when(userMapper.toEntity(...)).thenReturn(user);

// Control Step 3: Simulate database save
when(userRepository.save(...)).thenReturn(user);

// Control Step 4: Provide the DTO
when(userMapper.toDTO(...)).thenReturn(userDTO);
```

---

## 💡 Think of It Like a Movie Script

```
Director (You): "When the actor says line X, respond with Y"

when(actor.saysLine("Hello")).thenReturn("Hi there!");
```

You're **scripting** what each fake object should do!

---

## 🎯 Why Not Use Real Objects?

```java
// If we used real objects:
@Autowired  // REAL repository
private UserRepository userRepository;

@Test
void test() {
    userService.createUser(dto);
    // ❌ Actually saves to database!
    // ❌ Test is slow
    // ❌ Needs database running
    // ❌ Data persists between tests
}
```

**With mocks:**

- ✅ No database needed
- ✅ Tests run fast
- ✅ Complete control
- ✅ Isolated testing

---

## 📝 Summary

**Each `when()` tells the fake object what to return:**

1. `existsByName()` → Return `false` (no duplicate)
2. `toEntity()` → Return our test `User`
3. `save()` → Return our test `User` (simulates DB save)
4. `toDTO()` → Return our test `UserDTO`

**Without these, everything returns `null` and test fails!**

**You're basically saying:**

> "In this test scenario, when X is called, pretend it returned Y"

Clear now? 😊

# 🎯 Why Unit Tests for Service & Integration Tests for Controller?

---

## 📚 The Testing Philosophy

Different layers need different types of tests!

---

## 🔵 Service Layer → Unit Tests

### What Are We Testing?

**Business logic in isolation**

```java
@ExtendWith(MockitoExtension.class)  // ← Unit test
class UserServiceTest {
    @Mock
    private UserRepository userRepository;  // Fake
    @Mock
    private UserMapper userMapper;          // Fake
    
    @InjectMocks
    private UserService userService;        // Real (with fakes)
}
```

### Why Unit Tests?

✅ **Fast** - No database, no Spring context  
✅ **Isolated** - Test only service logic  
✅ **Focused** - One method at a time  
✅ **Easy to debug** - Clear what failed

### What We're Checking:

- ✅ Business rules work correctly
- ✅ Exceptions thrown properly
- ✅ Methods called in right order
- ✅ Edge cases handled

---

## 🟢 Controller Layer → Integration Tests

### What Are We Testing?

**The whole HTTP request → response flow**

```java
@SpringBootTest              // ← Starts Spring
@AutoConfigureMockMvc        // ← Adds MockMvc
class UserControllerIntegrationTest {
    @Autowired
    private MockMvc mockMvc;  // Simulates HTTP requests
    
    @Autowired
    private UserRepository userRepository;  // REAL repo
}
```

### Why Integration Tests?

✅ **Real Spring context** - Beans, autowiring, config  
✅ **Real database** - Actual queries run  
✅ **End-to-end** - Full request → response  
✅ **Catches integration issues** - Things unit tests miss

### What We're Checking:

- ✅ URL mappings work
- ✅ JSON serialization/deserialization
- ✅ Validation annotations work
- ✅ Exception handlers catch errors
- ✅ HTTP status codes correct
- ✅ Database transactions work

---

## 🎭 Visual Comparison

### Unit Test (Service)

```
Test
  ↓
Service (REAL)
  ↓
Repository (FAKE) ← Mocked
  ↓
Database (NOT TOUCHED)
```

**Fast! Simple! Isolated!**

---

### Integration Test (Controller)

```
Test
  ↓
HTTP Request (via MockMvc)
  ↓
Controller (REAL)
  ↓
Service (REAL)
  ↓
Repository (REAL)
  ↓
Database (REAL - in-memory H2)
```

**Slower, but tests everything together!**

---

## 🤔 Why Not Integration Tests for Service Too?

**You could, but:**

❌ **Slower** - Starts Spring, database for every test  
❌ **Harder to debug** - More moving parts  
❌ **Redundant** - Controller integration tests already hit service

**Better approach:**

- Service → Unit tests (fast, many tests)
- Controller → Integration tests (slower, fewer tests)

---

## 📊 Test Pyramid

```
        /\
       /  \  E2E Tests (Few, slow, expensive)
      /____\
     /      \
    / Integ. \ Integration Tests (Some, medium)
   /__________\
  /            \
 /  Unit Tests  \ Unit Tests (Many, fast, cheap)
/________________\
```

**Most tests = Unit (cheap, fast)**  
**Some tests = Integration (more expensive)**  
**Few tests = E2E (most expensive)**

---

## 💡 When to Use Which?

### Use Unit Tests When:

✅ Testing **business logic**  
✅ Testing **calculations, validations, rules**  
✅ Testing **many scenarios quickly**  
✅ Testing **error handling**

**Example:** Service layer, Utility classes, Mappers

---

### Use Integration Tests When:

✅ Testing **API endpoints**  
✅ Testing **database interactions**  
✅ Testing **full request-response flow**  
✅ Testing **Spring configuration**

**Example:** Controllers, Repositories

---

## 🎯 Your Code Structure (Perfect!)

```java
// Service - Unit Test ✅
@ExtendWith(MockitoExtension.class)
class UserServiceTest {
    // Fast, isolated, many test cases
}

// Controller - Integration Test ✅
@SpringBootTest
@AutoConfigureMockMvc
class UserControllerIntegrationTest {
    // Slower, complete flow, fewer test cases
}
```

---

## 📝 Real World Example

### Service Unit Test (Fast - 50ms)

```java
@Test
void createUser_WithDuplicateName_ThrowsException() {
    when(userRepository.existsByName("John")).thenReturn(true);
    
    assertThatThrownBy(() -> userService.createUser(dto))
        .isInstanceOf(DuplicateResourceException.class);
}
```

**Tests business rule quickly!**

---

### Controller Integration Test (Slower - 500ms)

```java
@Test
void createUser_WithDuplicateName_Returns409() throws Exception {
    // Create first user in real DB
    userRepository.save(existingUser);
    
    // Try to create duplicate via HTTP
    mockMvc.perform(post("/api/users")
            .content(json))
        .andExpect(status().isConflict());
}
```

**Tests entire flow including DB, JSON, HTTP!**

---

## 🎓 Summary

|Aspect|Service (Unit)|Controller (Integration)|
|---|---|---|
|**Speed**|Fast ⚡|Slower 🐌|
|**Scope**|One class|Multiple layers|
|**Dependencies**|Mocked|Real|
|**Database**|No DB|Real DB|
|**Spring Context**|No|Yes|
|**Quantity**|Many tests|Fewer tests|
|**Purpose**|Logic correctness|Integration correctness|

**Why this approach?**

- ✅ Fast feedback (unit tests)
- ✅ Confidence everything works together (integration tests)
- ✅ Best of both worlds!

This is **industry standard** and **best practice**! 😊

# 🏭 Industry Testing Standards - Real Talk

---

## 🎯 Quick Answers

### Q1: Is it always Service=Unit, Controller=Integration?

**NO! It varies by company/team.**

### Q2: Do they do unit tests for controllers?

**YES! Many teams do both.**

### Q3: What about database manipulation in integration tests?

**Tests use strategies to keep DB clean!**

---

## 📊 Industry Approaches (Real World)

### Approach 1: Mixed (Most Common)

```java
// Service - Unit Tests
@ExtendWith(MockitoExtension.class)
class UserServiceTest { ... }

// Controller - BOTH Unit AND Integration
@WebMvcTest(UserController.class)  // Unit (mocks service)
class UserControllerUnitTest { ... }

@SpringBootTest  // Integration (real service)
class UserControllerIntegrationTest { ... }
```

**Who does this:** Medium to large companies (Google, Amazon style)

---

### Approach 2: Only Integration Tests

```java
// NO unit tests for controllers
// NO unit tests for services
// ONLY integration tests

@SpringBootTest
@AutoConfigureMockMvc
class UserApiTest { ... }  // Tests everything end-to-end
```

**Who does this:** Startups, small teams (move fast)

---

### Approach 3: Heavy Unit Testing

```java
// Everything is unit tested with mocks
@ExtendWith(MockitoExtension.class)
class UserControllerUnitTest {
    @Mock private UserService userService;
    @InjectMocks private UserController userController;
}
```

**Who does this:** Old-school enterprise, legacy codebases

---

## 🎭 Controller Unit Tests (Yes, They Exist!)

### Using `@WebMvcTest`

```java
@WebMvcTest(UserController.class)  // ← Loads ONLY controller layer
class UserControllerUnitTest {
    
    @Autowired
    private MockMvc mockMvc;
    
    @MockBean  // ← Mock the service (not real!)
    private UserService userService;
    
    @Test
    void testGetUser() throws Exception {
        UserDTO userDTO = new UserDTO(1L, "John");
        when(userService.getUserById(1L)).thenReturn(userDTO);  // Mock
        
        mockMvc.perform(get("/api/users/1"))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.name").value("John"));
    }
}
```

**What this tests:**

- ✅ URL mapping
- ✅ JSON serialization
- ✅ Status codes
- ✅ Validation annotations
- ❌ NOT service logic (mocked)
- ❌ NOT database (mocked)

**Fast! No database needed!**

---

## 🗄️ Database Manipulation Problem & Solutions

### Problem:

```java
@Test
void testCreateUser() {
    // Creates user in DB
}

@Test
void testCreateAnotherUser() {
    // Creates another user in DB
    // DB now has 2 users! 😱
}

@Test
void testDeleteUser() {
    // Tries to delete user that might not exist! 💥
}
```

**Tests affect each other! Not isolated!**

---

## ✅ Solution 1: `@Transactional` (Rollback After Each Test)

```java
@SpringBootTest
@AutoConfigureMockMvc
@Transactional  // ← Magic! Rolls back after EACH test
class UserControllerIntegrationTest {
    
    @Test
    void testCreateUser() {
        // Create user
        userRepository.save(user);
        // After test ends → ROLLBACK! User deleted!
    }
    
    @Test
    void testCreateAnotherUser() {
        // Fresh database! Previous test rolled back! ✅
    }
}
```

**Each test starts with clean database!**

---

## ✅ Solution 2: `@BeforeEach` Cleanup

```java
@SpringBootTest
@AutoConfigureMockMvc
class UserControllerIntegrationTest {
    
    @BeforeEach
    void cleanDatabase() {
        userRepository.deleteAll();  // Clean before each test
    }
    
    @Test
    void testCreateUser() {
        // Always starts with empty DB ✅
    }
}
```

---

## ✅ Solution 3: Test Containers (Real Isolated DB)

```java
@SpringBootTest
@Testcontainers  // ← Spins up real PostgreSQL in Docker!
class UserControllerIntegrationTest {
    
    @Container
    static PostgreSQLContainer<?> postgres = new PostgreSQLContainer<>("postgres:15");
    
    @Test
    void testCreateUser() {
        // Uses real PostgreSQL!
        // Container destroyed after tests!
    }
}
```

**Each test run gets fresh Docker database!**

---

## ✅ Solution 4: In-Memory Database (H2)

```yaml
# application-test.yml
spring:
  datasource:
    url: jdbc:h2:mem:testdb  # ← In-memory, wiped after tests
  jpa:
    hibernate:
      ddl-auto: create-drop  # ← Recreates schema each time
```

```java
@SpringBootTest
@ActiveProfiles("test")  // ← Uses test config
class UserControllerIntegrationTest {
    // Uses H2 in-memory DB
    // Fresh database every test run! ✅
}
```

---

## 📊 Industry Practice by Company Size

### Startups / Small Teams

```
✅ Integration tests (fast to write)
✅ H2 in-memory database
❌ Few unit tests (time pressure)
```

### Medium Companies

```
✅ Unit tests for services
✅ Integration tests for controllers
✅ @Transactional rollback
✅ Mix of H2 and Testcontainers
```

### Large Companies (FAANG)

```
✅ Unit tests everywhere (controller, service, mapper)
✅ Integration tests
✅ E2E tests
✅ Testcontainers (real databases)
✅ Separate test databases
✅ CI/CD with isolated test environments
```

---

## 🎯 Recommended Approach (Balanced)

```java
// 1. Service - Unit Tests (Many, Fast)
@ExtendWith(MockitoExtension.class)
class UserServiceTest {
    @Mock UserRepository repo;
    @InjectMocks UserService service;
    // 20+ test methods testing business logic
}

// 2. Controller - Unit Tests (Some, Fast)
@WebMvcTest(UserController.class)
class UserControllerUnitTest {
    @MockBean UserService service;
    // 10 test methods testing HTTP layer only
}

// 3. Controller - Integration Tests (Few, Slow)
@SpringBootTest
@AutoConfigureMockMvc
@Transactional  // ← Rollback after each test!
class UserControllerIntegrationTest {
    @Autowired MockMvc mockMvc;
    @Autowired UserRepository repo;
    // 5 test methods testing full flow
}
```

**Result:**

- 35 total tests
- Most are fast (unit)
- Few are slow (integration)
- Database stays clean (transactional rollback)

---

## 💡 Pro Tips from Industry

### Tip 1: Test Isolation

```java
@BeforeEach
void setup() {
    postRepository.deleteAll();
    userRepository.deleteAll();  // ← Clean in right order!
}
```

### Tip 2: Test Data Builders

```java
class TestDataBuilder {
    static User createUser(String name) {
        User user = new User();
        user.setName(name);
        return user;
    }
}

@Test
void test() {
    User user = TestDataBuilder.createUser("John");  // ✅ Reusable!
}
```

### Tip 3: Separate Test Profiles

```yaml
# application-test.yml
spring:
  datasource:
    url: jdbc:h2:mem:testdb  # Test DB
  jpa:
    show-sql: false  # Quiet logs in tests
```

---

## 📝 Summary

### Q: Is Service=Unit, Controller=Integration standard?

**A: It's common, but not universal. Many teams do BOTH for controllers.**

### Q: Do they unit test controllers?

**A: Yes! Using `@WebMvcTest` to mock services.**

### Q: What about DB manipulation?

**A: Use `@Transactional` (rollback), `@BeforeEach` cleanup, H2 in-memory, or Testcontainers.**

---

## 🎓 Your Learning Path

**Start with:**

1. ✅ Service unit tests (what I showed you)
2. ✅ Controller integration tests with `@Transactional`

**Add later:** 3. Controller unit tests with `@WebMvcTest` 4. Testcontainers for real DB testing

**You're on the right track!** 😊