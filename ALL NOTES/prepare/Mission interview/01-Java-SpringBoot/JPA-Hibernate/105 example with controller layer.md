# 🎮 Controllers and Custom Queries

---

## 1️⃣ Custom Query in PostRepository

```java
package com.example.demo.repositories;

import com.example.demo.entities.Post;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface PostRepository extends JpaRepository<Post, Long> {
    
    // ========== METHOD 1: Derived Query Method (Spring Data JPA Magic) ==========
    // Spring automatically generates the SQL based on method name
    List<Post> findByAuthorId(Long authorId);
    
    // Same as above but more explicit
    List<Post> findAllByAuthorId(Long authorId);
    
    // Find posts by author name (navigating through relationship)
    List<Post> findByAuthorName(String authorName);
    
    // Find posts with title containing a keyword
    List<Post> findByTitleContaining(String keyword);
    
    // Find posts by author and title
    List<Post> findByAuthorIdAndTitleContaining(Long authorId, String keyword);
    
    
    // ========== METHOD 2: JPQL (Java Persistence Query Language) ==========
    // Write custom queries using entity names (not table names)
    
    @Query("SELECT p FROM Post p WHERE p.author.id = :authorId")
    List<Post> findPostsByAuthorId(@Param("authorId") Long authorId);
    
    // Get posts with author eagerly loaded (solving N+1 problem)
    @Query("SELECT p FROM Post p JOIN FETCH p.author WHERE p.author.id = :authorId")
    List<Post> findPostsByAuthorIdWithAuthor(@Param("authorId") Long authorId);
    
    // Get posts by author name
    @Query("SELECT p FROM Post p WHERE p.author.name = :authorName")
    List<Post> findPostsByAuthorName(@Param("authorName") String authorName);
    
    // Get posts ordered by title
    @Query("SELECT p FROM Post p WHERE p.author.id = :authorId ORDER BY p.title ASC")
    List<Post> findPostsByAuthorIdOrderedByTitle(@Param("authorId") Long authorId);
    
    
    // ========== METHOD 3: Native SQL Query ==========
    // Write actual SQL queries (use table and column names)
    
    @Query(value = "SELECT * FROM posts WHERE author_id = :authorId", nativeQuery = true)
    List<Post> findPostsByAuthorIdNative(@Param("authorId") Long authorId);
    
    // Complex native query with JOIN
    @Query(value = "SELECT p.* FROM posts p " +
                   "INNER JOIN users u ON p.author_id = u.id " +
                   "WHERE u.name = :authorName", 
           nativeQuery = true)
    List<Post> findPostsByAuthorNameNative(@Param("authorName") String authorName);
    
    
    // ========== ADDITIONAL USEFUL QUERIES ==========
    
    // Count posts by author
    Long countByAuthorId(Long authorId);
    
    // Check if author has any posts
    boolean existsByAuthorId(Long authorId);
    
    // Delete all posts by author
    void deleteByAuthorId(Long authorId);
    
    // Find posts with specific title
    List<Post> findByTitle(String title);
}
```

---

## 2️⃣ UserRepository with Custom Queries

```java
package com.example.demo.repositories;

import com.example.demo.entities.User;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface UserRepository extends JpaRepository<User, Long> {
    
    // ========== DERIVED QUERY METHODS ==========
    
    // Find user by name
    Optional<User> findByName(String name);
    
    // Find users with name containing keyword
    List<User> findByNameContaining(String keyword);
    
    // Check if user exists by name
    boolean existsByName(String name);
    
    
    // ========== JPQL QUERIES ==========
    
    // Get users who have written posts (have at least 1 post)
    @Query("SELECT DISTINCT u FROM User u JOIN u.posts p")
    List<User> findUsersWithPosts();
    
    // Get users with their posts eagerly loaded
    @Query("SELECT DISTINCT u FROM User u LEFT JOIN FETCH u.posts")
    List<User> findAllWithPosts();
    
    // Get user by ID with posts loaded
    @Query("SELECT u FROM User u LEFT JOIN FETCH u.posts WHERE u.id = :userId")
    Optional<User> findByIdWithPosts(@Param("userId") Long userId);
    
    // Get users who have more than X posts
    @Query("SELECT u FROM User u WHERE SIZE(u.posts) > :minPosts")
    List<User> findUsersWithMoreThanXPosts(@Param("minPosts") int minPosts);
    
    
    // ========== NATIVE QUERIES ==========
    
    // Get users with post count
    @Query(value = "SELECT u.*, COUNT(p.id) as post_count " +
                   "FROM users u " +
                   "LEFT JOIN posts p ON u.id = p.author_id " +
                   "GROUP BY u.id", 
           nativeQuery = true)
    List<Object[]> findUsersWithPostCount();
}
```

---

## 3️⃣ UserController - REST API for Users

```java
package com.example.demo.controllers;

import com.example.demo.entities.Post;
import com.example.demo.entities.User;
import com.example.demo.services.UserService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController  // ← Combines @Controller + @ResponseBody
@RequestMapping("/api/users")  // ← Base URL: /api/users
@RequiredArgsConstructor
public class UserController {
    
    private final UserService userService;
    
    
    // ========== CREATE ==========
    
    /**
     * Create a new user
     * POST /api/users
     * Body: { "name": "John Doe" }
     */
    @PostMapping
    public ResponseEntity<User> createUser(@RequestBody User user) {
        User createdUser = userService.createUser(user);
        return new ResponseEntity<>(createdUser, HttpStatus.CREATED);  // 201
    }
    
    /**
     * Create user with posts
     * POST /api/users/with-posts
     * Body: { "name": "John", "posts": [{"title": "First Post"}] }
     */
    @PostMapping("/with-posts")
    public ResponseEntity<User> createUserWithPosts(@RequestBody User user) {
        User createdUser = userService.createUserWithPosts(user);
        return new ResponseEntity<>(createdUser, HttpStatus.CREATED);
    }
    
    
    // ========== READ ==========
    
    /**
     * Get all users
     * GET /api/users
     */
    @GetMapping
    public ResponseEntity<List<User>> getAllUsers() {
        List<User> users = userService.getAllUsers();
        return ResponseEntity.ok(users);  // 200 OK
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
     * Get all posts by a user
     * GET /api/users/1/posts
     */
    @GetMapping("/{id}/posts")
    public ResponseEntity<List<Post>> getPostsByUser(@PathVariable Long id) {
        List<Post> posts = userService.getPostsByUser(id);
        return ResponseEntity.ok(posts);
    }
    
    /**
     * Count total users
     * GET /api/users/count
     */
    @GetMapping("/count")
    public ResponseEntity<Long> countUsers() {
        long count = userService.countUsers();
        return ResponseEntity.ok(count);
    }
    
    /**
     * Check if user exists
     * GET /api/users/1/exists
     */
    @GetMapping("/{id}/exists")
    public ResponseEntity<Boolean> userExists(@PathVariable Long id) {
        boolean exists = userService.userExists(id);
        return ResponseEntity.ok(exists);
    }
    
    
    // ========== UPDATE ==========
    
    /**
     * Update user
     * PUT /api/users/1
     * Body: { "name": "Updated Name" }
     */
    @PutMapping("/{id}")
    public ResponseEntity<User> updateUser(
            @PathVariable Long id,
            @RequestBody User user) {
        User updatedUser = userService.updateUser(id, user);
        return ResponseEntity.ok(updatedUser);
    }
    
    /**
     * Add post to user
     * POST /api/users/1/posts
     * Body: { "title": "New Post" }
     */
    @PostMapping("/{id}/posts")
    public ResponseEntity<User> addPostToUser(
            @PathVariable Long id,
            @RequestBody Post post) {
        User updatedUser = userService.addPostToUser(id, post);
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
        return ResponseEntity.noContent().build();  // 204 No Content
    }
}
```

---

## 4️⃣ PostController - REST API for Posts

```java
package com.example.demo.controllers;

import com.example.demo.entities.Post;
import com.example.demo.services.PostService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/posts")  // ← Base URL: /api/posts
@RequiredArgsConstructor
public class PostController {
    
    private final PostService postService;
    
    
    // ========== CREATE ==========
    
    /**
     * Create a new post for a user
     * POST /api/posts?authorId=1
     * Body: { "title": "My Post" }
     */
    @PostMapping
    public ResponseEntity<Post> createPost(
            @RequestBody Post post,
            @RequestParam Long authorId) {
        Post createdPost = postService.createPost(post, authorId);
        return new ResponseEntity<>(createdPost, HttpStatus.CREATED);
    }
    
    /**
     * Create multiple posts for a user
     * POST /api/posts/bulk?authorId=1
     * Body: [{ "title": "Post 1" }, { "title": "Post 2" }]
     */
    @PostMapping("/bulk")
    public ResponseEntity<List<Post>> createMultiplePosts(
            @RequestBody List<Post> posts,
            @RequestParam Long authorId) {
        List<Post> createdPosts = postService.createMultiplePosts(posts, authorId);
        return new ResponseEntity<>(createdPosts, HttpStatus.CREATED);
    }
    
    
    // ========== READ ==========
    
    /**
     * Get all posts
     * GET /api/posts
     */
    @GetMapping
    public ResponseEntity<List<Post>> getAllPosts() {
        List<Post> posts = postService.getAllPosts();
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
     * Get post with author details loaded
     * GET /api/posts/1/with-author
     */
    @GetMapping("/{id}/with-author")
    public ResponseEntity<Post> getPostWithAuthor(@PathVariable Long id) {
        Post post = postService.getPostWithAuthor(id);
        return ResponseEntity.ok(post);
    }
    
    /**
     * Get all posts by author
     * GET /api/posts/author/1
     */
    @GetMapping("/author/{authorId}")
    public ResponseEntity<List<Post>> getPostsByAuthor(@PathVariable Long authorId) {
        List<Post> posts = postService.getPostsByAuthor(authorId);
        return ResponseEntity.ok(posts);
    }
    
    /**
     * Count total posts
     * GET /api/posts/count
     */
    @GetMapping("/count")
    public ResponseEntity<Long> countPosts() {
        long count = postService.countPosts();
        return ResponseEntity.ok(count);
    }
    
    /**
     * Count posts by author
     * GET /api/posts/author/1/count
     */
    @GetMapping("/author/{authorId}/count")
    public ResponseEntity<Long> countPostsByAuthor(@PathVariable Long authorId) {
        long count = postService.countPostsByAuthor(authorId);
        return ResponseEntity.ok(count);
    }
    
    
    // ========== UPDATE ==========
    
    /**
     * Update post
     * PUT /api/posts/1
     * Body: { "title": "Updated Title" }
     */
    @PutMapping("/{id}")
    public ResponseEntity<Post> updatePost(
            @PathVariable Long id,
            @RequestBody Post post) {
        Post updatedPost = postService.updatePost(id, post);
        return ResponseEntity.ok(updatedPost);
    }
    
    /**
     * Change post author
     * PATCH /api/posts/1/author?newAuthorId=2
     */
    @PatchMapping("/{id}/author")
    public ResponseEntity<Post> changePostAuthor(
            @PathVariable Long id,
            @RequestParam Long newAuthorId) {
        Post updatedPost = postService.changePostAuthor(id, newAuthorId);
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
    
    /**
     * Delete all posts by author
     * DELETE /api/posts/author/1
     */
    @DeleteMapping("/author/{authorId}")
    public ResponseEntity<Void> deleteAllPostsByAuthor(@PathVariable Long authorId) {
        postService.deleteAllPostsByAuthor(authorId);
        return ResponseEntity.noContent().build();
    }
}
```

---

## 5️⃣ Testing the APIs (Using Postman, cURL, or your browser)

### **Create a User**

```http
POST http://localhost:8080/api/users
Content-Type: application/json

{
  "name": "John Doe"
}
```

**Response:**

```json
{
  "id": 1,
  "name": "John Doe",
  "posts": []
}
```

---

### **Create a Post for User**

```http
POST http://localhost:8080/api/posts?authorId=1
Content-Type: application/json

{
  "title": "My First Post"
}
```

**Response:**

```json
{
  "id": 1,
  "title": "My First Post",
  "author": {
    "id": 1,
    "name": "John Doe"
  }
}
```

---

### **Get All Posts by a User**

```http
GET http://localhost:8080/api/posts/author/1
```

**Response:**

```json
[
  {
    "id": 1,
    "title": "My First Post",
    "author": {
      "id": 1,
      "name": "John Doe"
    }
  }
]
```

---

### **Get User's Posts (Alternative)**

```http
GET http://localhost:8080/api/users/1/posts
```

---

### **Update a Post**

```http
PUT http://localhost:8080/api/posts/1
Content-Type: application/json

{
  "title": "Updated Post Title"
}
```

---

### **Delete a Post**

```http
DELETE http://localhost:8080/api/posts/1
```

---

## 6️⃣ Annotation Explanations

### `@RestController`

```java
@RestController
public class UserController {
```

- Combination of `@Controller` + `@ResponseBody`
- Returns JSON automatically (no need for views)

### `@RequestMapping`

```java
@RequestMapping("/api/users")
```

- Base URL for all endpoints in this controller
- All methods inherit this path

### `@GetMapping`, `@PostMapping`, `@PutMapping`, `@DeleteMapping`

```java
@GetMapping("/{id}")  // GET /api/users/1
@PostMapping          // POST /api/users
@PutMapping("/{id}")  // PUT /api/users/1
@DeleteMapping("/{id}") // DELETE /api/users/1
```

- Shortcut for `@RequestMapping(method = RequestMethod.GET)`

### `@PathVariable`

```java
@GetMapping("/{id}")
public User getUser(@PathVariable Long id) {
```

- Extracts value from URL path
- `/api/users/123` → `id = 123`

### `@RequestParam`

```java
@PostMapping
public Post create(@RequestParam Long authorId) {
```

- Extracts query parameter
- `/api/posts?authorId=1` → `authorId = 1`

### `@RequestBody`

```java
@PostMapping
public User create(@RequestBody User user) {
```

- Converts JSON in request body to Java object

### `ResponseEntity<T>`

```java
return new ResponseEntity<>(user, HttpStatus.CREATED);  // 201
return ResponseEntity.ok(user);  // 200
return ResponseEntity.noContent().build();  // 204
```

- Wraps response with HTTP status code
- More control than returning object directly

---

## 📊 HTTP Status Codes Used

|Code|Meaning|When to Use|
|---|---|---|
|**200** OK|Success|GET, PUT requests|
|**201** Created|Resource created|POST requests|
|**204** No Content|Success, no response body|DELETE requests|
|**400** Bad Request|Invalid input|Validation errors|
|**404** Not Found|Resource not found|ID doesn't exist|
|**500** Internal Server Error|Server error|Unexpected errors|

---

## 🎯 Summary

### **Query Methods:**

1. **Derived Queries** - `findByAuthorId()` - Spring generates SQL automatically
2. **JPQL** - `@Query("SELECT p FROM Post p...")` - Custom queries using entity names
3. **Native SQL** - `@Query(value = "SELECT * FROM posts...", nativeQuery = true)` - Raw SQL

### **Controllers:**

- `UserController` - Manages user CRUD operations
- `PostController` - Manages post CRUD operations
- Both use services for business logic

### **HTTP Methods:**

- **GET** - Read data
- **POST** - Create data
- **PUT** - Update entire resource
- **PATCH** - Update partial resource
- **DELETE** - Delete resource

---

Now you can test all these endpoints using Postman or any HTTP client! 🚀

Want me to add:

1. Exception handling with `@ControllerAdvice`?
2. Input validation with `@Valid`?
3. Pagination and sorting for large datasets?
4. Let’s break down how a Spring Data JPA repository method like  

```java
List<Post> findByAuthorId(Long authorId);
```  

actually works, piece by piece:

---

### 1. Method signature
- **`List<Post>`** → The return type. Spring Data JPA will return a list of `Post` entities.  
- **`findByAuthorId`** → The method name follows Spring Data’s **query derivation convention**.  
  - `findBy...` tells Spring Data: *“Generate a query based on the property after `By`.”*  
  - `AuthorId` means: look at the `author` property of `Post`, then drill down to its `id` field.  
- **`Long authorId`** → The parameter that will be bound to the query.

---

### 2. Entity mapping context
```java
@Entity
public class Post {
    @ManyToOne(fetch = FetchType.LAZY)
    private User author;
}
```

- `Post` has a field `author` which is a `User`.  
- `User` has an `id` field (primary key).  
- So `findByAuthorId` means: *“Find all posts where `post.author.id = :authorId`.”*

---

### 3. Query generation
Spring Data JPA parses the method name and generates the JPQL query:

```sql
SELECT p
FROM Post p
WHERE p.author.id = :authorId
```

Hibernate then translates this JPQL into SQL:

```sql
SELECT *
FROM post
WHERE author_id = ?
```

---

### 4. Execution flow
- You call:
  ```java
  List<Post> posts = postRepository.findByAuthorId(42L);
  ```
- Spring Data JPA:
  1. Parses the method name.  
  2. Builds the JPQL query.  
  3. Binds `authorId = 42`.  
  4. Executes the SQL against the database.  
  5. Maps the result rows into `Post` entities.  
  6. Returns them as a `List<Post>`.

---

### 5. Why this works
- Spring Data JPA supports **property traversal** in method names.  
- `findByAuthorId` → traverse `Post.author.id`.  
- You don’t need to write the query manually — Spring generates it automatically.

---

### Key takeaway
- `findByAuthorId(Long authorId)` is shorthand for: *“Give me all posts whose author’s id matches the given value.”*  
- Under the hood, it becomes `SELECT * FROM post WHERE author_id = ?`.  
- This works because Spring Data JPA understands entity relationships and can navigate nested properties in method names.

---

Would you like me to also show you **variations of this method** (like `findByAuthorName`, `findByAuthor_Id`, `findByAuthor_IdOrderByTitleAsc`) and the exact queries they generate? That way you’ll see how flexible Spring Data’s naming convention is.

Let’s break down how  

```java
List<Post> findAllByAuthorId(Long authorId);
```  

works in a Spring Data JPA repository:

---

### 1. Method name parsing
- **`findAllBy...`** → Spring Data recognizes this as a query derivation method.  
- **`AuthorId`** → It navigates the `Post` entity’s `author` property, then drills down to the `id` field of `User`.  

So the method means: *“Find all `Post` entities where `post.author.id` equals the given parameter.”*

---

### 2. Entity context
```java
@Entity
public class Post {
    @ManyToOne(fetch = FetchType.LAZY)
    private User author;
}
```
- `Post` has a `User author`.  
- `User` has an `id` field (primary key).  
- Spring Data can traverse nested properties (`author.id`) directly from the method name.

---

### 3. Query generation
Spring Data JPA builds the JPQL query automatically:

```jpql
SELECT p
FROM Post p
WHERE p.author.id = :authorId
```

Hibernate translates this JPQL into SQL:

```sql
SELECT *
FROM post
WHERE author_id = ?
```

---

### 4. Execution flow
When you call:
```java
List<Post> posts = postRepository.findAllByAuthorId(42L);
```
Spring Data JPA:
1. Parses the method name.  
2. Generates the JPQL query.  
3. Binds `authorId = 42`.  
4. Executes the SQL against the database.  
5. Maps the result rows into `Post` entities.  
6. Returns them as a `List<Post>`.

---

### 5. Difference between `findByAuthorId` and `findAllByAuthorId`
- Functionally, they are the same.  
- `findByAuthorId` already returns a list, so `findAllByAuthorId` is just a more explicit naming style.  
- Some teams prefer `findAllBy...` to emphasize that multiple results are expected.

---

### Key takeaway
`findAllByAuthorId(Long authorId)` is shorthand for:  
**“Give me all posts whose author’s id matches the given value.”**  
Spring Data JPA automatically generates the query by parsing the method name and traversing the entity relationship.

---

Would you like me to show you **variations of this method** (like `findAllByAuthorName`, `findAllByAuthor_IdOrderByTitleAsc`) and the exact JPQL/SQL they generate, so you can see how flexible the naming convention is?



If you write your repository method like:

```java
List<Post> findAllByAuthorId(Long author_id);
```

let’s break down what happens:

---

### 1. Method name parsing
- **`findAllBy...`** → Spring Data JPA recognizes this as a derived query method.  
- **`AuthorId`** → It navigates the `Post` entity’s `author` property, then drills down to the `id` field of the `User` entity.  
- So the method means: *“Find all posts where `post.author.id = :authorId`.”*

---

### 2. Parameter naming
- The parameter name (`author_id`) doesn’t matter to Spring Data JPA.  
- Spring binds parameters by **position**, not by variable name.  
- So whether you call it `authorId`, `author_id`, or `foo`, it will still be bound to the `:authorId` placeholder in the generated query.

Example:
```java
List<Post> posts = postRepository.findAllByAuthorId(42L);
```
Spring Data JPA will bind `42` to the query.

---

### 3. Query generation
Spring Data JPA builds the JPQL query:

```jpql
SELECT p
FROM Post p
WHERE p.author.id = :authorId
```

Hibernate translates this into SQL:

```sql
SELECT *
FROM post
WHERE author_id = ?
```

---

### 4. Execution flow
1. You call the method with a `Long` value.  
2. Spring Data JPA parses the method name.  
3. It generates the JPQL query.  
4. Binds the parameter value (regardless of your variable name).  
5. Executes the SQL.  
6. Maps the rows into `Post` entities.  
7. Returns them as a `List<Post>`.

---

### Key takeaway
- The **method name** (`findAllByAuthorId`) drives query generation.  
- The **parameter name** (`author_id`) is irrelevant — only its type and position matter.  
- So your method will still work fine, but for readability and convention, developers usually prefer camelCase (`authorId`) instead of snake_case (`author_id`) in Java code.

---

Would you like me to show you a **few variations** like `findAllByAuthor_Id`, `findAllByAuthorName`, and `findAllByAuthor_IdOrderByTitleAsc`, along with the exact JPQL/SQL they generate? That way you’ll see how flexible Spring Data’s naming convention really is.
controller 
# Short Answer

You're **NOT** getting posts from the database here.

---

## The Confusion

```java
public User createUserWithPosts(User user)
```

The `user` parameter is a **brand new object** created in your code, NOT loaded from database.

---

## Example - What Actually Happens

```java
// In your controller or somewhere:
User user = new User();  // ← NEW object (not from DB!)
user.setName("John");

Post post = new Post();  // ← NEW object (not from DB!)
post.setTitle("My Post");

user.getPosts().add(post);  // ← Added to user's list
// BUT post.setAuthor(user) was NEVER called!

// Now call the method:
userService.createUserWithPosts(user);
```

**At this point:**
- `user.getPosts()` contains the post ✅
- `post.getAuthor()` is **NULL** ❌ (nobody set it!)

That's why the method fixes it:
```java
for (Post post : user.getPosts()) {
    if (post.getAuthor() == null) {  // TRUE!
        post.setAuthor(user);  // FIX IT
    }
}
```

---

## Key Point

**This method is for CREATING new users**, not loading existing ones.

New objects in Java don't automatically have both sides of relationships set - you have to do it manually (or let this method do it for you).